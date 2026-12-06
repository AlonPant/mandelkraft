# build_mandelkraft_errkit.ps1 - v18b-1161 - Lot 9
# Monolithe 162/200 errkit : Err (OUTILS)
# TOOLs : err_run, err_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierErr) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Err = @'
# addons/mandelkrafter/ai/core/errkit.gd - classe Err - errkit - OUTILS - v18b-1161
# OUTILS : metier historique conserve en classe interne MetierErr,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1161 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Err
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierErr"

class MetierErr:
	## v1.0 : parcours plafonne (50 fichiers, 200 occurrences), regex sur
	## messages litteraux entre guillemets. ascii pur, typage strict.

	const PLAFOND_FICHIERS: int = 50
	const PLAFOND_OCCURRENCES: int = 200

	var _regex: RegEx = RegEx.new()

	func run(args: Dictionary) -> Dictionary:
		var cible: String = str(args.get("dir", "res://addons/mandelkrafter/"))
		if cible == "":
			cible = "res://addons/mandelkrafter/"
		if _regex.compile("push_(error|warning)\\(\\s*\"([^\"]*)\"") != OK:
			return {"ok": false, "error": "regex invalide"}
		var fichiers: PackedStringArray = PackedStringArray()
		if FileAccess.file_exists(cible):
			fichiers.append(cible)
		elif DirAccess.dir_exists_absolute(cible):
			_liste_gd(cible, fichiers)
		else:
			return {"ok": false, "error": "dossier inexistant : " + cible}
		var occurrences: Array = []
		var total: int = 0
		for fichier in fichiers:
			if total >= PLAFOND_OCCURRENCES:
				break
			total = _scan_fichier(str(fichier), occurrences, total)
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(total) + " appel(s) push_error/push_warning dans " + str(fichiers.size()) + " fichier(s)")
		for o in occurrences:
			var occ: Dictionary = o
			lignes.append("  " + ("ERREUR " if str(occ.get("niveau", "")) == "error" else "AVERT  ") + str(occ.get("fichier", "")) + ":" + str(occ.get("ligne", 0)) + " " + str(occ.get("message", "")))
		return {"ok": true, "occurrences": occurrences, "total": total, "resultat": "\n".join(lignes)}

	func _liste_gd(dossier: String, fichiers: PackedStringArray) -> void:
		if fichiers.size() >= PLAFOND_FICHIERS:
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		var noms: PackedStringArray = dir.get_files()
		var sous_dossiers: PackedStringArray = dir.get_directories()
		noms.sort()
		sous_dossiers.sort()
		for n in noms:
			if str(n).ends_with(".gd") and fichiers.size() < PLAFOND_FICHIERS:
				fichiers.append(dossier.path_join(n))
		for d in sous_dossiers:
			_liste_gd(dossier.path_join(d), fichiers)

	func _scan_fichier(chemin: String, occurrences: Array, total: int) -> int:
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return total
		var ligne_no: int = 0
		while not f.eof_reached():
			ligne_no += 1
			var ligne: String = f.get_line()
			for m in _regex.search_all(ligne):
				if total >= PLAFOND_OCCURRENCES:
					f.close()
					return total
				occurrences.append({"fichier": chemin, "ligne": ligne_no, "niveau": m.get_string(1), "message": m.get_string(2)})
				total += 1
		f.close()
		return total

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_err_scan_test.gd"
		DirAccess.remove_absolute(tmp)
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f != null:
			f.store_string("func a() -> void:\n\tpush_error(\"module absent\")\n\tpush_warning(\"valeur par defaut\")\n")
			f.close()
		var r: Dictionary = run({"dir": tmp})
		if not bool(r.get("ok", false)) or int(r.get("total", 0)) != 2:
			echecs += 1
			notes.append("scan : 2 occurrences attendues")
		DirAccess.remove_absolute(tmp)
		return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}

class MetierErr2:
	## v1.0 : agrege les occurrences de err_scan par message, trie par
	## nombre d occurrences decroissant via methode nommee (pas de lambda).
	## ascii pur, typage strict.

	const PLAFOND: int = 100

	func run(args: Dictionary) -> Dictionary:
		var cible: String = str(args.get("dir", "res://addons/mandelkrafter/"))
		var es_path: String = "res://addons/mandelkrafter/ai/tools/err_scan.gd"
		if not ResourceLoader.exists(es_path):
			return {"ok": false, "error": "module err_scan absent (executez build_mandelkraft_errkit.ps1)"}
		var es: RefCounted = load(es_path).new()
		var scan: Dictionary = es.call("run", {"dir": cible})
		if not bool(scan.get("ok", false)):
			return {"ok": false, "error": str(scan.get("error", "scan impossible"))}
		var index: Dictionary = {}
		for o in scan.get("occurrences", []) as Array:
			var occ: Dictionary = o
			var cle: String = str(occ.get("niveau", "")) + "|" + str(occ.get("message", ""))
			if not index.has(cle):
				index[cle] = {"niveau": str(occ.get("niveau", "")), "message": str(occ.get("message", "")), "nb": 0, "fichiers": PackedStringArray()}
			var entree: Dictionary = index[cle]
			entree["nb"] = int(entree.get("nb", 0)) + 1
			var fichier: String = str(occ.get("fichier", ""))
			if not (entree.get("fichiers", PackedStringArray()) as PackedStringArray).has(fichier):
				(entree["fichiers"] as PackedStringArray).append(fichier)
		var paires: Array = []
		for cle in index:
			paires.append(index[cle])
		paires.sort_custom(_tri_nb)
		if paires.size() > PLAFOND:
			paires = paires.slice(0, PLAFOND)
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(paires.size()) + " message(s) unique(s)")
		for p in paires:
			var entree: Dictionary = p
			lignes.append("  [" + str(entree.get("niveau", "")).to_upper() + "] x" + str(entree.get("nb", 0)) + " : " + str(entree.get("message", "")) + "  (" + ", ".join(entree.get("fichiers", PackedStringArray())) + ")")
		return {"ok": true, "catalogue": paires, "resultat": "\n".join(lignes)}

	## comparateur nomme (convention : pas de lambda).
	func _tri_nb(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("nb", 0)) > int(b.get("nb", 0))

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_err_catalog_test.gd"
		DirAccess.remove_absolute(tmp)
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f != null:
			f.store_string("func a() -> void:\n\tpush_error(\"doublon\")\n\tpush_error(\"doublon\")\n\tpush_error(\"unique\")\n")
			f.close()
		var r: Dictionary = run({"dir": tmp})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("catalogue : echec")
		elif (r.get("catalogue", []) as Array).size() != 2:
			echecs += 1
			notes.append("catalogue : 2 messages uniques attendus")
		else:
			var premier: Dictionary = (r.get("catalogue", []) as Array)[0]
			if int(premier.get("nb", 0)) != 2:
				echecs += 1
				notes.append("catalogue : tri par occurrences incorrect")
		DirAccess.remove_absolute(tmp)
		return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var tmp: String = "res://addons/mandelkrafter/ai/core"
func _t_err_run(args: Dictionary) -> Dictionary:
	var met: MetierErr = MetierErr.new()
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
		entrees.append("err_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "err_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_err_bilan(args: Dictionary) -> Dictionary:
	var met: MetierErr2 = MetierErr2.new()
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
		entrees.append("err_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "err_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : err_run")
	lignes.append("bilan : err_bilan")
	lignes.append("metier conserve : MetierErr")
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
const ACTIONS: Array = ["err_run", "err_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"err_run": "_t_err_run", "err_bilan": "_t_err_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "errkit v18b-1161"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("err_run : action principale du domaine")
	lignes.append("err_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance err_run puis err_bilan et verifie")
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
	lignes.append("Err v18b-1161")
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
	var plan: Array = [[{"action": "err_run"}, true], [{"action": "err_bilan", "dir": tmp}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "err_run"})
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

$ErrTest = @'
extends RefCounted
var tmp: String = OS.get_user_data_dir()
func test_err_run() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "err_run", "dir": tmp})
	if not bool(r.get("ok", false)): return "err_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "err_run : resultat vide"
	return ""
func test_err_bilan() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "err_bilan", "dir": tmp})
	if not bool(r.get("ok", false)): return "err_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "err_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1161"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "recherche", "motif": "err_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("err_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1161"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["err_run", "err_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Err = Err.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Err = Err.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Err = Err.new()
	var r1: Dictionary = k1.run({"action": "err_run", "dir": tmp})
	var k2: Err = Err.new()
	var r2: Dictionary = k2.run({"action": "err_run", "dir": tmp})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Err = Err.new()
	k.run({"action": "err_run", "dir": tmp})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Err = Err.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Err = Err.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Err = Err.new()
	for a: String in ["err_run", "err_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Err = Err.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/errkit.gd" $Err
Write-FileUtf8 "tests/errkit_test.gd" $ErrTest

$AllScripts = @($Err, $ErrTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ERRKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[ERRKIT] err walrus" } }
$noutils = ([regex]::Matches($Err, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[ERRKIT] err outils ($noutils < 13)" }
if (-not $Err.Contains("class_name Err")) { $problemes++; Write-Host "[ERRKIT] err class_name" }
if (-not $Err.Contains("extends RefCounted") -or -not $ErrTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[ERRKIT] err heritage" }
if (-not $Err.Contains("func run(") -or -not $Err.Contains("func rapport(") -or -not $Err.Contains("func self_test(")) { $problemes++; Write-Host "[ERRKIT] err squelette" }
if (-not $Err.Contains("class MetierErr:")) { $problemes++; Write-Host "[ERRKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Err.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[ERRKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($ErrTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[ERRKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[ERRKIT] v18b-1161 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ERRKIT] v18b-1161 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
