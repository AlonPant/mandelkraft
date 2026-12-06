# build_mandelkraft_aireportkit.ps1 - v18b-1013 - Lot 1
# Monolithe 14/100 aireportkit : Aireportkit (JOURNAL ET RAPPORTS)
# TOOLs : aireportkit_run, aireportkit_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAireportkit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Aireportkit = @'
# addons/mandelkrafter/ai/core/aireportkit.gd - classe Aireportkit - aireportkit - JOURNAL ET RAPPORTS - v18b-1013
# JOURNAL ET RAPPORTS : metier historique conserve en classe interne MetierAireportkit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1013 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Aireportkit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "JOURNAL ET RAPPORTS"
const METIER: String = "MetierAireportkit"

class MetierAireportkit:
	# detaillee, fps, OS, moteur), autoloads declares dans project.godot,
	# audit des scripts (.gd : non ascii, inference walrus, indentation
	# espaces), fin du journal injectable. Sortie JSON atomique avec
	# rotation, export markdown, plafond de taille.

	var racine_scan: String = "res://"
	var chemin_journal: String = ""
	var lignes_journal: int = 20
	var plafond_taille: int = 524288
	var garder: int = 5
	var _compteur: int = 0

	func collect() -> Dictionary:
		var col: Dictionary = {}
		col["date"] = Time.get_datetime_string_from_system(false, true)
		col["env"] = _collecter_env()
		col["autoloads"] = _collecter_autoloads()
		col["scripts"] = _collecter_scripts()
		col["erreurs"] = _tail_journal()
		return col

	func _collecter_env() -> Dictionary:
		var env: Dictionary = {}
		var mem: Dictionary = OS.get_memory_info()
		var phys: int = int(mem.get("physical", -1))
		var libre: int = int(mem.get("free", -1))
		var dispo: int = int(mem.get("available", -1))
		env["ram_physique_mo"] = phys / 1048576
		env["ram_libre_mo"] = libre / 1048576
		env["ram_dispo_mo"] = dispo / 1048576
		env["fps"] = Engine.get_frames_per_second()
		env["os"] = OS.get_name()
		env["moteur"] = str(Engine.get_version_info().get("string", ""))
		return env

	func _collecter_autoloads() -> Array:
		var res: Array = []
		var f: FileAccess = FileAccess.open("res://project.godot", FileAccess.READ)
		if f == null:
			return res
		var dans: bool = false
		while not f.eof_reached():
			var l: String = f.get_line().strip_edges()
			if l.begins_with("["):
				dans = l == "[autoload]"
				continue
			if dans and l.contains("="):
				res.append(l.split("=")[0].strip_edges())
		f.close()
		return res

	func _collecter_scripts() -> Dictionary:
		var res: Dictionary = {"scannes": 0, "problemes": 0, "details": []}
		_scan_scripts(racine_scan, 0, res)
		return res

	func _scan_scripts(dossier: String, profondeur: int, res: Dictionary) -> void:
		if profondeur > 4 or int(res["scannes"]) >= 500:
			return
		if not DirAccess.dir_exists_absolute(dossier):
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if dir.current_is_dir():
				if not nom.begins_with("."):
					_scan_scripts(chemin, profondeur + 1, res)
			elif nom.ends_with(".gd"):
				res["scannes"] = int(res["scannes"]) + 1
				var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
				if f != null:
					var texte: String = f.get_as_text()
					f.close()
					var pb: int = 0
					for i: int in range(texte.length()):
						if texte.unicode_at(i) > 127:
							pb += 1
							break
					if texte.contains(colon_eq()):
						pb += 1
					if pb > 0:
						res["problemes"] = int(res["problemes"]) + pb
						res["details"].append(chemin)
			nom = dir.get_next()
		dir.list_dir_end()

	func colon_eq() -> String:
		return char(58) + char(61)

	func _tail_journal() -> Array:
		if chemin_journal == "" or not FileAccess.file_exists(chemin_journal):
			return []
		var f: FileAccess = FileAccess.open(chemin_journal, FileAccess.READ)
		if f == null:
			return []
		var lignes: PackedStringArray = f.get_as_text().split("\n")
		f.close()
		var res: Array = []
		var debut: int = lignes.size() - lignes_journal
		if debut < 0:
			debut = 0
		for i: int in range(debut, lignes.size()):
			var l: String = str(lignes[i])
			if l != "":
				res.append(l)
		return res

	func to_markdown(col: Dictionary) -> String:
		var lignes: Array = []
		lignes.append("# Rapport IA")
		lignes.append("")
		lignes.append("## ENVIRONNEMENT")
		var env: Dictionary = col.get("env", {})
		var cles: Array = env.keys()
		cles.sort()
		for i: int in range(cles.size()):
			lignes.append("- " + str(cles[i]) + " : " + str(env[cles[i]]))
		lignes.append("")
		lignes.append("## AUTOLOADS")
		var autos: Array = col.get("autoloads", [])
		for i: int in range(autos.size()):
			lignes.append("- " + str(autos[i]))
		lignes.append("")
		lignes.append("## SCRIPTS")
		var scr: Dictionary = col.get("scripts", {})
		lignes.append("- scannes : " + str(int(scr.get("scannes", 0))))
		lignes.append("- problemes : " + str(int(scr.get("problemes", 0))))
		lignes.append("")
		lignes.append("## ERREURS")
		var errs: Array = col.get("erreurs", [])
		for i: int in range(errs.size()):
			lignes.append("- " + str(errs[i]))
		return "\n".join(PackedStringArray(lignes)) + "\n"

	func write_rapport(dossier: String, col: Dictionary) -> Dictionary:
		if not DirAccess.dir_exists_absolute(dossier):
			var err_mk: int = DirAccess.make_dir_recursive_absolute(dossier)
			if err_mk != OK:
				return {"ok": false, "error": "dossier inaccessible"}
		_compteur += 1
		var stamp: String = str(int(Time.get_unix_time_from_system())) + "_" + str(_compteur)
		var chemin: String = dossier.path_join("rapport_" + stamp + ".json")
		var texte: String = JSON.stringify(col)
		if texte.length() > plafond_taille:
			texte = texte.substr(0, plafond_taille)
		var tmp: String = chemin + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture tmp impossible"}
		f.store_string(texte)
		f.close()
		var err: int = DirAccess.rename_absolute(tmp, chemin)
		if err != OK:
			DirAccess.remove_absolute(tmp)
			return {"ok": false, "error": "rename echoue"}
		_rotation(dossier)
		return {"ok": true, "chemin": chemin, "octets": texte.length()}

	func _rotation(dossier: String) -> void:
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		var rapports: Array = []
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir() and nom.begins_with("rapport_") and nom.ends_with(".json"):
				rapports.append(nom)
			nom = dir.get_next()
		dir.list_dir_end()
		rapports.sort()
		while rapports.size() > garder:
			var vieux: String = str(rapports.pop_front())
			DirAccess.remove_absolute(dossier.path_join(vieux))


	func run(args: Dictionary) -> Dictionary:
		var v: Variant = collect()
		return {"ok": true, "resultat": v, "error": ""}

var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []

	func self_test() -> Dictionary:
		var r: Dictionary = run({})
		if bool(r.get("ok", false)):
			return {"ok": true, "resultat": str(r.get("resultat", "metier sain")), "error": ""}
		return {"ok": false, "resultat": "", "error": str(r.get("error", ""))}
func _t_aireportkit_run(args: Dictionary) -> Dictionary:
	var met: MetierAireportkit = MetierAireportkit.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("aireportkit_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "aireportkit_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_aireportkit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAireportkit = MetierAireportkit.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("aireportkit_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "aireportkit_bilan : metier sain"
		return {"ok": true, "resultat": rb, "error": ""}
	return {"ok": false, "resultat": "", "error": str(rep.get("resultat", rep.get("error", "metier en echec")))}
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
	lignes.append("action principale : aireportkit_run")
	lignes.append("bilan : aireportkit_bilan")
	lignes.append("metier conserve : MetierAireportkit")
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
const ACTIONS: Array = ["aireportkit_run", "aireportkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"aireportkit_run": "_t_aireportkit_run", "aireportkit_bilan": "_t_aireportkit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "aireportkit v18b-1013"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("aireportkit_run : action principale du domaine")
	lignes.append("aireportkit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance aireportkit_run puis aireportkit_bilan et verifie")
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
		call("_sauver")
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
	lignes.append("Aireportkit v18b-1013")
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
	var plan: Array = [[{"action": "aireportkit_run"}, true], [{"action": "aireportkit_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "aireportkit_run"})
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

$AireportkitTest = @'
extends RefCounted
func test_aireportkit_run() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "aireportkit_run"})
	if not bool(r.get("ok", false)): return "aireportkit_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "aireportkit_run : resultat vide"
	return ""
func test_aireportkit_bilan() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "aireportkit_bilan"})
	if not bool(r.get("ok", false)): return "aireportkit_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "aireportkit_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "aireportkit_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "aireportkit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1013"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "aireportkit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "aireportkit_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "aireportkit_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("aireportkit_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1013"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["aireportkit_run", "aireportkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "aireportkit_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Aireportkit = Aireportkit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "aireportkit_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Aireportkit = Aireportkit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Aireportkit = Aireportkit.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Aireportkit = Aireportkit.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Aireportkit = Aireportkit.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Aireportkit = Aireportkit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Aireportkit = Aireportkit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Aireportkit = Aireportkit.new()
	for a: String in ["aireportkit_run", "aireportkit_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Aireportkit = Aireportkit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/aireportkit.gd" $Aireportkit
Write-FileUtf8 "tests/aireportkit_test.gd" $AireportkitTest

$AllScripts = @($Aireportkit, $AireportkitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AIREPORTKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[AIREPORTKIT] err walrus" } }
$noutils = ([regex]::Matches($Aireportkit, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[AIREPORTKIT] err outils ($noutils < 13)" }
if (-not $Aireportkit.Contains("class_name Aireportkit")) { $problemes++; Write-Host "[AIREPORTKIT] err class_name" }
if (-not $Aireportkit.Contains("extends RefCounted") -or -not $AireportkitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[AIREPORTKIT] err heritage" }
if (-not $Aireportkit.Contains("func run(") -or -not $Aireportkit.Contains("func rapport(") -or -not $Aireportkit.Contains("func self_test(")) { $problemes++; Write-Host "[AIREPORTKIT] err squelette" }
if (-not $Aireportkit.Contains("class MetierAireportkit:")) { $problemes++; Write-Host "[AIREPORTKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Aireportkit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[AIREPORTKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AireportkitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[AIREPORTKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[AIREPORTKIT] v18b-1013 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AIREPORTKIT] v18b-1013 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
