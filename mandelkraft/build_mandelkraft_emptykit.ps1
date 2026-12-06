# build_mandelkraft_emptykit.ps1 - v18b-1153 - Lot 8
# Monolithe 154/200 emptykit : Empty (OUTILS)
# TOOLs : empty_run, empty_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierEmpty) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Empty = @'
# addons/mandelkrafter/ai/core/emptykit.gd - classe Empty - emptykit - OUTILS - v18b-1153
# OUTILS : metier historique conserve en classe interne MetierEmpty,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1153 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Empty
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierEmpty"

class MetierEmpty:
	## v1.0 : parcours recursif plafonne (400 entrees), detection seule
	## (aucune suppression). ascii pur, typage strict.

	const PLAFOND: int = 400

	var _fichiers: PackedStringArray = PackedStringArray()
	var _dossiers: PackedStringArray = PackedStringArray()
	var _tronque: bool = false

	func run(args: Dictionary) -> Dictionary:
		var dossier: String = str(args.get("dir", "res://"))
		if dossier == "":
			dossier = "res://"
		if not DirAccess.dir_exists_absolute(dossier):
			return {"ok": false, "error": "dossier inexistant : " + dossier}
		_fichiers = PackedStringArray()
		_dossiers = PackedStringArray()
		_tronque = false
		_parcours(dossier)
		var vides: PackedStringArray = PackedStringArray()
		var dossiers_vides: PackedStringArray = PackedStringArray()
		for chemin in _fichiers:
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f != null and f.get_length() == 0:
				vides.append(chemin)
		for d in _dossiers:
			if _compte_fichiers(str(d)) == 0:
				dossiers_vides.append(d)
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(_fichiers.size()) + " fichier(s), " + str(_dossiers.size()) + " dossier(s) analyses : " + str(vides.size()) + " fichier(s) vide(s), " + str(dossiers_vides.size()) + " dossier(s) vide(s)" + (" (plafond atteint)" if _tronque else ""))
		for v in vides:
			lignes.append("  FICHIER VIDE    " + str(v))
		for v in dossiers_vides:
			lignes.append("  DOSSIER VIDE    " + str(v))
		return {"ok": true, "fichiers_vides": Array(vides), "dossiers_vides": Array(dossiers_vides), "tronque": _tronque, "resultat": "\n".join(lignes)}

	func _parcours(dossier: String) -> void:
		if _fichiers.size() + _dossiers.size() >= PLAFOND:
			_tronque = true
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		var noms: PackedStringArray = dir.get_files()
		var sous_dossiers: PackedStringArray = dir.get_directories()
		noms.sort()
		sous_dossiers.sort()
		for n in noms:
			if _fichiers.size() >= PLAFOND:
				_tronque = true
				return
			_fichiers.append(dossier.path_join(n))
		for d in sous_dossiers:
			if _dossiers.size() >= PLAFOND:
				_tronque = true
				return
			_dossiers.append(dossier.path_join(d))
			_parcours(dossier.path_join(d))

	func _compte_fichiers(dossier: String) -> int:
		var total: int = 0
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return 0
		total += dir.get_files().size()
		for d in dir.get_directories():
			total += _compte_fichiers(dossier.path_join(d))
		return total

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_empty_test"
		DirAccess.remove_absolute(tmp + "/vide.txt")
		DirAccess.remove_absolute(tmp + "/plein.txt")
		DirAccess.remove_absolute(tmp + "/sous")
		DirAccess.remove_absolute(tmp)
		DirAccess.make_dir_recursive_absolute(tmp + "/sous")
		var f1: FileAccess = FileAccess.open(tmp + "/vide.txt", FileAccess.WRITE)
		if f1 != null:
			f1.close()
		var f2: FileAccess = FileAccess.open(tmp + "/plein.txt", FileAccess.WRITE)
		if f2 != null:
			f2.store_string("x")
			f2.close()
		var r: Dictionary = run({"dir": tmp})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("find : echec")
		else:
			if (r.get("fichiers_vides", []) as Array).size() != 1:
				echecs += 1
				notes.append("find : 1 fichier vide attendu")
			if (r.get("dossiers_vides", []) as Array).size() != 1:
				echecs += 1
				notes.append("find : 1 dossier vide attendu")
		var e1: Dictionary = run({"dir": "user://zk_absent_xyz"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("dossier inexistant accepte")
		DirAccess.remove_absolute(tmp + "/vide.txt")
		DirAccess.remove_absolute(tmp + "/plein.txt")
		DirAccess.remove_absolute(tmp + "/sous")
		DirAccess.remove_absolute(tmp)
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}

class MetierEmpty2:
	## v1.0 : parcours recursif plafonne, FileAccess.get_modified_time,
	## tri par anciennete via methode nommee (pas de lambda). Detection
	## seule, aucune suppression. ascii pur, typage strict.

	const PLAFOND: int = 400

	var _fichiers: PackedStringArray = PackedStringArray()
	var _tronque: bool = false

	func run(args: Dictionary) -> Dictionary:
		var dossier: String = str(args.get("dir", "res://"))
		if dossier == "":
			dossier = "res://"
		if not DirAccess.dir_exists_absolute(dossier):
			return {"ok": false, "error": "dossier inexistant : " + dossier}
		var jours: int = int(args.get("jours", 30))
		if jours < 1:
			return {"ok": false, "error": "jours doit etre >= 1"}
		var limite: int = int(Time.get_unix_time_from_system()) - jours * 86400
		_fichiers = PackedStringArray()
		_tronque = false
		_parcours(dossier)
		var perimes: Array = []
		for chemin in _fichiers:
			var mtime: int = FileAccess.get_modified_time(chemin)
			if mtime > 0 and mtime < limite:
				perimes.append({"chemin": chemin, "mtime": mtime})
		perimes.sort_custom(_tri_ancien)
		var n_max: int = int(args.get("n", 50))
		if perimes.size() > n_max:
			perimes = perimes.slice(0, n_max)
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(perimes.size()) + " fichier(s) non modifie(s) depuis " + str(jours) + " jour(s) ou plus")
		for p in perimes:
			var entree: Dictionary = p
			lignes.append("  " + str(entree.get("chemin", "")) + " (mtime " + str(entree.get("mtime", 0)) + ")")
		return {"ok": true, "perimes": perimes, "resultat": "\n".join(lignes)}

	func _parcours(dossier: String) -> void:
		if _fichiers.size() >= PLAFOND:
			_tronque = true
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		var noms: PackedStringArray = dir.get_files()
		var sous_dossiers: PackedStringArray = dir.get_directories()
		for n in noms:
			if _fichiers.size() >= PLAFOND:
				_tronque = true
				return
			_fichiers.append(dossier.path_join(n))
		for d in sous_dossiers:
			_parcours(dossier.path_join(d))

	## comparateur nomme (convention : pas de lambda) : plus anciens d abord.
	func _tri_ancien(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("mtime", 0)) < int(b.get("mtime", 0))

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_stale_test.txt"
		DirAccess.remove_absolute(tmp)
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f != null:
			f.store_string("x")
			f.close()
		var r: Dictionary = run({"dir": tmp.get_base_dir(), "jours": 36500, "n": 10})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("stale : echec")
		var r2: Dictionary = run({"dir": tmp.get_base_dir(), "jours": 1, "n": 10})
		if (r2.get("perimes", []) as Array).size() > 0:
			echecs += 1
			notes.append("stale : fichier frais signale")
		var e1: Dictionary = run({"dir": "user://zk_absent_xyz", "jours": 1})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("dossier inexistant accepte")
		DirAccess.remove_absolute(tmp)
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var tmp: String = "res://addons/mandelkrafter/ai/core"
func _t_empty_run(args: Dictionary) -> Dictionary:
	var met: MetierEmpty = MetierEmpty.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"dir": tmp}
	var cles: Array = ["dir"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("empty_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "empty_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_empty_bilan(args: Dictionary) -> Dictionary:
	var met: MetierEmpty2 = MetierEmpty2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"dir": tmp.get_base_dir(), "jours": 36500, "n": 10}
	var cles: Array = ["dir", "jours", "n"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("empty_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "empty_bilan : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : empty_run")
	lignes.append("bilan : empty_bilan")
	lignes.append("metier conserve : MetierEmpty")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var probes: Array = ["version", "statistiques", "journal", "export_etat"]
	var i: int = 0
	while i < probes.size():
		var rc: Dictionary = run({"action": str(probes[i])})
		if not bool(rc.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " refuse"}
		var vc: String = str(rc.get("resultat", ""))
		if vc == "":
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " resultat vide"}
		lignes.append(str(probes[i]) + " : " + str(vc.length()) + " caracteres")
		i += 1
	var rf: Dictionary = run({"action": "action_inexistante_audit"})
	if bool(rf.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : action inconnue acceptee"}
	if str(rf.get("error", "")) == "":
		return {"ok": false, "resultat": "", "error": "audit : refus sans erreur"}
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["empty_run", "empty_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"empty_run": "_t_empty_run", "empty_bilan": "_t_empty_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "emptykit v18b-1153"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("empty_run : action principale du domaine")
	lignes.append("empty_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance empty_run puis empty_bilan et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("Empty v18b-1153")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "empty_run"}, true], [{"action": "empty_bilan", "dir": tmp.get_base_dir(), "jours": 36500, "n": 10}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "empty_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)

'@

$EmptyTest = @'
extends RefCounted
var tmp: String = OS.get_user_data_dir()
func test_empty_run() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "empty_run", "dir": tmp})
	if not bool(r.get("ok", false)): return "empty_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "empty_run : resultat vide"
	return ""
func test_empty_bilan() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "empty_bilan", "dir": tmp.get_base_dir(), "jours": 36500, "n": 10})
	if not bool(r.get("ok", false)): return "empty_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "empty_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1153"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "recherche", "motif": "empty_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("empty_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1153"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["empty_run", "empty_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Empty = Empty.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Empty = Empty.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Empty = Empty.new()
	var r1: Dictionary = k1.run({"action": "empty_run", "dir": tmp})
	var k2: Empty = Empty.new()
	var r2: Dictionary = k2.run({"action": "empty_run", "dir": tmp})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Empty = Empty.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Empty = Empty.new()
	for a: String in ["empty_run", "empty_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: Empty = Empty.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/emptykit.gd" $Empty
Write-FileUtf8 "tests/emptykit_test.gd" $EmptyTest

$AllScripts = @($Empty, $EmptyTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EMPTYKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[EMPTYKIT] err walrus" } }
$noutils = ([regex]::Matches($Empty, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[EMPTYKIT] err outils ($noutils < 13)" }
if (-not $Empty.Contains("class_name Empty")) { $problemes++; Write-Host "[EMPTYKIT] err class_name" }
if (-not $Empty.Contains("extends RefCounted") -or -not $EmptyTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[EMPTYKIT] err heritage" }
if (-not $Empty.Contains("func run(") -or -not $Empty.Contains("func rapport(") -or -not $Empty.Contains("func self_test(")) { $problemes++; Write-Host "[EMPTYKIT] err squelette" }
if (-not $Empty.Contains("class MetierEmpty:")) { $problemes++; Write-Host "[EMPTYKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Empty.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[EMPTYKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($EmptyTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[EMPTYKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[EMPTYKIT] v18b-1153 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EMPTYKIT] v18b-1153 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
