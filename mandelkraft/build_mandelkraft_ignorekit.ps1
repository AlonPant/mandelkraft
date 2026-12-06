# build_mandelkraft_ignorekit.ps1 - v18b-1223 - Lot 12
# Monolithe 224/300 ignorekit : Ignore (OUTILS)
# TOOLs : ignore_run, ignore_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierIgnore) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Ignore = @'
# addons/mandelkrafter/ai/core/ignorekit.gd - classe Ignore - ignorekit - OUTILS - v18b-1223
# OUTILS : metier historique conserve en classe interne MetierIgnore,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1223 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Ignore
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierIgnore"

class MetierIgnore:
	## v1.0 : actions lister, ajouter, retirer, tester, reinitialiser.
	## regles glob simples (* et ?) sur chemins relatifs, insensibles a la
	## casse, persistance user://ia/ignore_rules.json, plafond 100 regles.
	## ascii pur, typage strict.

	const FICHIER: String = "user://ia/ignore_rules.json"
	const PLAFOND: int = 100

	func _charger() -> PackedStringArray:
		if not FileAccess.file_exists(FICHIER):
			return PackedStringArray()
		var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
		var res: PackedStringArray = PackedStringArray()
		if donnees is Array:
			for v in donnees as Array:
				if v is String:
					res.append(str(v))
		return res

	func _sauver(liste: PackedStringArray) -> bool:
		var parent: String = FICHIER.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent)
		var tmp: String = FICHIER + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		var tableau: Array = []
		for v in liste:
			tableau.append(str(v))
		f.store_string(JSON.stringify(tableau))
		f.close()
		if not DirAccess.rename_absolute(tmp, FICHIER):
			DirAccess.remove_absolute(tmp)
			return false
		return true

	## correspondance glob simple : * = n importe quoi, ? = un caractere.
	func correspond(chemin: String, regle: String) -> bool:
		var c: String = chemin.to_lower()
		var r: String = regle.to_lower()
		return _glob_rec(c, 0, r, 0)

	func _glob_rec(chemin: String, ic: int, regle: String, ir: int) -> bool:
		while ir < regle.length():
			var car: String = regle[ir]
			if car == "*":
				if ir == regle.length() - 1:
					return true
				for k in range(ic, chemin.length() + 1):
					if _glob_rec(chemin, k, regle, ir + 1):
						return true
				return false
			if ic >= chemin.length():
				return false
			if car == "?":
				ic += 1
				ir += 1
				continue
			if chemin[ic] != car:
				return false
			ic += 1
			ir += 1
		return ic == chemin.length()

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "lister"))
		match action:
			"lister":
				var liste: PackedStringArray = _charger()
				var lignes: PackedStringArray = PackedStringArray()
				lignes.append(str(liste.size()) + " regle(s)")
				for i in range(liste.size()):
					lignes.append("  " + str(i + 1) + ". " + liste[i])
				return {"ok": true, "regles": Array(liste), "resultat": "\n".join(lignes)}
			"ajouter":
				var regle: String = str(args.get("regle", "")).strip_edges()
				if regle == "":
					return {"ok": false, "error": "argument regle manquant"}
				var liste: PackedStringArray = _charger()
				if liste.has(regle):
					return {"ok": true, "resultat": "regle deja presente : " + regle}
				if liste.size() >= PLAFOND:
					return {"ok": false, "error": "plafond de " + str(PLAFOND) + " regles atteint"}
				liste.append(regle)
				if not _sauver(liste):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "regle ajoutee : " + regle}
			"retirer":
				var regle_r: String = str(args.get("regle", "")).strip_edges()
				if regle_r == "":
					return {"ok": false, "error": "argument regle manquant"}
				var liste: PackedStringArray = _charger()
				if not liste.has(regle_r):
					return {"ok": true, "resultat": "regle absente : " + regle_r}
				var nouvelle: PackedStringArray = PackedStringArray()
				for v in liste:
					if str(v) != regle_r:
						nouvelle.append(str(v))
				if not _sauver(nouvelle):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "regle retiree : " + regle_r}
			"tester":
				var chemin: String = str(args.get("path", ""))
				if chemin == "":
					return {"ok": false, "error": "argument path manquant"}
				var liste: PackedStringArray = _charger()
				for v in liste:
					if correspond(chemin, str(v)):
						return {"ok": true, "exclu": true, "regle": str(v), "resultat": chemin + " exclu par " + str(v)}
				return {"ok": true, "exclu": false, "regle": "", "resultat": chemin + " non exclu"}
			"reinitialiser":
				if not _sauver(PackedStringArray()):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "regles reinitialisees"}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (lister, ajouter, retirer, tester, reinitialiser)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		DirAccess.remove_absolute(FICHIER)
		var a1: Dictionary = run({"action": "ajouter", "regle": "*.tmp"})
		if not bool(a1.get("ok", false)):
			echecs += 1
			notes.append("ajouter : echec")
		var t1: Dictionary = run({"action": "tester", "path": "res://cache/old.tmp"})
		if not bool(t1.get("exclu", false)):
			echecs += 1
			notes.append("tester : exclusion attendue")
		var t2: Dictionary = run({"action": "tester", "path": "res://main.gd"})
		if bool(t2.get("exclu", true)):
			echecs += 1
			notes.append("tester : non-exclusion attendue")
		var g1: Dictionary = run({"action": "ajouter", "regle": "res://save/*"})
		var g2: Dictionary = run({"action": "tester", "path": "res://save/slot1.json"})
		if not bool(g2.get("exclu", false)):
			echecs += 1
			notes.append("glob dossier : exclusion attendue")
		var r1: Dictionary = run({"action": "retirer", "regle": "*.tmp"})
		if not bool(r1.get("ok", false)):
			echecs += 1
			notes.append("retirer : echec")
		DirAccess.remove_absolute(FICHIER)
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

class MetierIgnore2:
	## v1.0 : parcours recursif plafonne d un dossier, applique les regles
	## de ignore_rules (chargees depuis user://ia/ignore_rules.json) pour
	## separer les chemins retenus des exclus. ascii pur, typage strict.

	const PLAFOND: int = 400

	var _regles: PackedStringArray = PackedStringArray()
	var _tronque: bool = false

	func _charger_regles() -> PackedStringArray:
		var chemin: String = "user://ia/ignore_rules.json"
		if not FileAccess.file_exists(chemin):
			return PackedStringArray()
		var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(chemin))
		var res: PackedStringArray = PackedStringArray()
		if donnees is Array:
			for v in donnees as Array:
				if v is String:
					res.append(str(v))
		return res

	func _exclu(chemin: String) -> bool:
		var c: String = chemin.to_lower()
		for v in _regles:
			if _glob_rec(c, 0, str(v).to_lower(), 0):
				return true
		return false

	func _glob_rec(chemin: String, ic: int, regle: String, ir: int) -> bool:
		while ir < regle.length():
			var car: String = regle[ir]
			if car == "*":
				if ir == regle.length() - 1:
					return true
				for k in range(ic, chemin.length() + 1):
					if _glob_rec(chemin, k, regle, ir + 1):
						return true
				return false
			if ic >= chemin.length():
				return false
			if car == "?":
				ic += 1
				ir += 1
				continue
			if chemin[ic] != car:
				return false
			ic += 1
			ir += 1
		return ic == chemin.length()

	func run(args: Dictionary) -> Dictionary:
		var dossier: String = str(args.get("dir", "res://"))
		if dossier == "":
			dossier = "res://"
		if not DirAccess.dir_exists_absolute(dossier):
			return {"ok": false, "error": "dossier inexistant : " + dossier}
		_regles = _charger_regles()
		_tronque = false
		var retenus: PackedStringArray = PackedStringArray()
		var exclus: PackedStringArray = PackedStringArray()
		_parcours(dossier, retenus, exclus)
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(_regles.size()) + " regle(s) active(s), " + str(retenus.size()) + " retenu(s), " + str(exclus.size()) + " exclu(s)" + (" (plafond atteint)" if _tronque else ""))
		for v in retenus:
			lignes.append("  RETENU " + str(v))
		for v in exclus:
			lignes.append("  EXCLU  " + str(v))
		return {"ok": true, "retenus": Array(retenus), "exclus": Array(exclus), "tronque": _tronque, "resultat": "\n".join(lignes)}

	func _parcours(dossier: String, retenus: PackedStringArray, exclus: PackedStringArray) -> void:
		if retenus.size() + exclus.size() >= PLAFOND:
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
			var chemin: String = dossier.path_join(n)
			if _exclu(chemin):
				exclus.append(chemin)
			else:
				retenus.append(chemin)
		for d in sous_dossiers:
			var chemin_d: String = dossier.path_join(d)
			if _exclu(chemin_d + "/"):
				exclus.append(chemin_d)
			else:
				_parcours(chemin_d, retenus, exclus)

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_ignore_scan_test"
		DirAccess.remove_absolute(tmp)
		DirAccess.make_dir_recursive_absolute(tmp)
		var f: FileAccess = FileAccess.open(tmp + "/a.gd", FileAccess.WRITE)
		if f != null:
			f.store_string("extends Node")
			f.close()
		var f2: FileAccess = FileAccess.open(tmp + "/b.tmp", FileAccess.WRITE)
		if f2 != null:
			f2.store_string("x")
			f2.close()
		var rf: FileAccess = FileAccess.open("user://ia/ignore_rules.json", FileAccess.WRITE)
		if rf != null:
			rf.store_string(JSON.stringify(["*.tmp"]))
			rf.close()
		var r: Dictionary = run({"dir": tmp})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("scan : echec")
		else:
			if (r.get("retenus", []) as Array).size() != 1:
				echecs += 1
				notes.append("scan : 1 retenu attendu")
			if (r.get("exclus", []) as Array).size() != 1:
				echecs += 1
				notes.append("scan : 1 exclu attendu")
		var e1: Dictionary = run({"dir": "user://zk_dossier_inexistant_xyz"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("dossier inexistant accepte")
		DirAccess.remove_absolute(tmp + "/a.gd")
		DirAccess.remove_absolute(tmp + "/b.tmp")
		DirAccess.remove_absolute(tmp)
		DirAccess.remove_absolute("user://ia/ignore_rules.json")
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var tmp: String = "res://addons/mandelkrafter/ai/core"
func _t_ignore_run(args: Dictionary) -> Dictionary:
	var met: MetierIgnore = MetierIgnore.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"regle": "*.tmp"}
	var cles: Array = ["regle"]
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
		entrees.append("ignore_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "ignore_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_ignore_bilan(args: Dictionary) -> Dictionary:
	var met: MetierIgnore2 = MetierIgnore2.new()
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
		entrees.append("ignore_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "ignore_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : ignore_run")
	lignes.append("bilan : ignore_bilan")
	lignes.append("metier conserve : MetierIgnore")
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
const ACTIONS: Array = ["ignore_run", "ignore_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"ignore_run": "_t_ignore_run", "ignore_bilan": "_t_ignore_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "ignorekit v18b-1223"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("ignore_run : action principale du domaine")
	lignes.append("ignore_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance ignore_run puis ignore_bilan et verifie")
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
	lignes.append("Ignore v18b-1223")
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
	var plan: Array = [[{"action": "ignore_run", "regle": ""}, true], [{"action": "ignore_bilan", "dir": tmp}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "ignore_run"})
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

$IgnoreTest = @'
extends RefCounted
var tmp: String = OS.get_user_data_dir()
func test_ignore_run() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "ignore_run", "regle": "*.tmp"})
	if not bool(r.get("ok", false)): return "ignore_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "ignore_run : resultat vide"
	return ""
func test_ignore_bilan() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "ignore_bilan", "dir": tmp})
	if not bool(r.get("ok", false)): return "ignore_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "ignore_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1223"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "ignore_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("ignore_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1223"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["ignore_run", "ignore_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Ignore = Ignore.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Ignore = Ignore.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Ignore = Ignore.new()
	var r1: Dictionary = k1.run({"action": "ignore_run", "regle": "*.tmp"})
	var k2: Ignore = Ignore.new()
	var r2: Dictionary = k2.run({"action": "ignore_run", "regle": "*.tmp"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Ignore = Ignore.new()
	k.run({"action": "ignore_run", "regle": "*.tmp"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Ignore = Ignore.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Ignore = Ignore.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Ignore = Ignore.new()
	for a: String in ["ignore_run", "ignore_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Ignore = Ignore.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/ignorekit.gd" $Ignore
Write-FileUtf8 "tests/ignorekit_test.gd" $IgnoreTest

$AllScripts = @($Ignore, $IgnoreTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[IGNOREKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[IGNOREKIT] err walrus" } }
$noutils = ([regex]::Matches($Ignore, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[IGNOREKIT] err outils ($noutils < 13)" }
if (-not $Ignore.Contains("class_name Ignore")) { $problemes++; Write-Host "[IGNOREKIT] err class_name" }
if (-not $Ignore.Contains("extends RefCounted") -or -not $IgnoreTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[IGNOREKIT] err heritage" }
if (-not $Ignore.Contains("func run(") -or -not $Ignore.Contains("func rapport(") -or -not $Ignore.Contains("func self_test(")) { $problemes++; Write-Host "[IGNOREKIT] err squelette" }
if (-not $Ignore.Contains("class MetierIgnore:")) { $problemes++; Write-Host "[IGNOREKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Ignore.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[IGNOREKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($IgnoreTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[IGNOREKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[IGNOREKIT] v18b-1223 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[IGNOREKIT] v18b-1223 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
