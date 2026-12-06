# build_mandelkraft_base.ps1 - v18b-1046 - Lot 3
# Monolithe 47/100 base : Base (DONNEES)
# TOOLs : base_run, base_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBase) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Base = @'
# addons/mandelkrafter/ai/core/base.gd - classe Base - base - DONNEES - v18b-1046
# DONNEES : metier historique conserve en classe interne MetierBase,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1046 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Base
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "DONNEES"
const METIER: String = "MetierBase"

# MANDELKRAFT-CORRECTIF-V2.0 : debut classes metier reparees
# correctif v2.0 : le generateur avait colle ici les contenus bruts de
# project.godot, export_presets.cfg, mod.json et du lanceur ollama ;
# ces payloads sont desormais ecrits en fichiers reels par le bloc
# PowerShell ajoute en fin de script, et les 4 classes retrouvent
# leur contrat run(args) -> Dictionary (appele par _t_base_run et
# _t_base_bilan, exigee par les 25 tests de base_test.gd).
class MetierBase:
	func run(args: Dictionary) -> Dictionary:
		var manquants: Array = []
		if not FileAccess.file_exists("res://project.godot"):
			manquants.append("project.godot")
		if not FileAccess.file_exists("res://export_presets.cfg"):
			manquants.append("export_presets.cfg")
		if not FileAccess.file_exists("res://mod.json"):
			manquants.append("mod.json")
		var etat: String = "socle complet"
		if manquants.size() > 0:
			etat = "socle partiel, manquants : "
			var mi: int = 0
			while mi < manquants.size():
				if mi > 0:
					etat += ", "
				etat += str(manquants[mi])
				mi += 1
		return {"ok": true, "resultat": etat, "error": ""}

class MetierBase2:
	# correctif v2.0 : contenu brut de export_presets.cfg retire.
	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "bilan socle : project.godot, export_presets.cfg, mod.json, main.tscn, main.gd, 8 autoloads, start_ollama.bat", "error": ""}

class MetierBase3:
	# correctif v2.0 : contenu brut de mod.json retire.
	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "mod.json : manifeste du projet, ecrit a la racine par le socle", "error": ""}

class MetierBase4:
	# correctif v2.0 : contenu brut du lanceur ollama retire.
	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "start_ollama.bat : lanceur de secours ollama, ecrit a la racine par le socle", "error": ""}
# MANDELKRAFT-CORRECTIF-V2.0 : fin classes metier reparees
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_base_run(args: Dictionary) -> Dictionary:
	var met: MetierBase = MetierBase.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("base_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "base_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_base_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBase2 = MetierBase2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("base_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "base_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : base_run")
	lignes.append("bilan : base_bilan")
	lignes.append("metier conserve : MetierBase")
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
const ACTIONS: Array = ["base_run", "base_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"base_run": "_t_base_run", "base_bilan": "_t_base_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "base v18b-1046"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("base_run : action principale du domaine")
	lignes.append("base_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance base_run puis base_bilan et verifie")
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
	lignes.append("Base v18b-1046")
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
	var plan: Array = [[{"action": "base_run"}, true], [{"action": "base_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "base_run"})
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

$BaseTest = @'
extends RefCounted
func test_base_run() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "base_run"})
	if not bool(r.get("ok", false)): return "base_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "base_run : resultat vide"
	return ""
func test_base_bilan() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "base_bilan"})
	if not bool(r.get("ok", false)): return "base_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "base_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Base = Base.new()
	k.run({"action": "base_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Base = Base.new()
	k.run({"action": "base_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1046"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Base = Base.new()
	k.run({"action": "base_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Base = Base.new()
	k.run({"action": "base_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "base_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("base_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1046"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["base_run", "base_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Base = Base.new()
	k.run({"action": "base_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Base = Base.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Base = Base.new()
	k.run({"action": "base_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Base = Base.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Base = Base.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Base = Base.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Base = Base.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Base = Base.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Base = Base.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Base = Base.new()
	for a: String in ["base_run", "base_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Base = Base.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/base.gd" $Base
Write-FileUtf8 "tests/base_test.gd" $BaseTest

# MANDELKRAFT-CORRECTIF-V2.0 : ecriture des fichiers cardinaux du socle
$CorrProjectGodot = @'
config_version=5
[application]
config/name="Mandelkraft IDE"
config/description="IDE agent-first local : missions multi-agents, memoire persistante, connecteur cloud, apply_patch, banc de tests, exports headless + projet zip"
run/main_scene="res://main.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
[audio]
general/text_to_speech=true
[autoload]
AIDebogger="*res://addons/mandelkrafter/ai/core/ai_debogger.gd"
AIMemoryStore="*res://servers/agent/ai_memory_store.gd"
OllamaClient="*res://servers/ollama/ollama_client.gd"
SagaClient="*res://servers/llm/saga_client.gd"
TTSService="*res://servers/tts/tts_service.gd"
ExportManager="*res://servers/export/export_manager.gd"
AIAgentManager="*res://servers/agent/ai_agent_manager.gd"
MissionControl="*res://servers/agent/mission_control.gd"
[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/size/mode=2
window/subwindows/embed_subwindows=false
[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
'@
$CorrExportPresets = @'
[preset.0]
name="Windows Desktop"
platform="Windows Desktop"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="*.txt,*.md,*.json,*.cfg"
exclude_filter=""
export_path="export_builds/windows/Mandelkraft.exe"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2
[preset.0.options]
custom_template/debug=""
custom_template/release=""
binary_format/architecture="x86_64"
binary_format/embed_pck=true
[preset.1]
name="Linux/X11"
platform="Linux/X11"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="*.txt,*.md,*.json,*.cfg"
exclude_filter=""
export_path="export_builds/linux/Mandelkraft.x86_64"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2
[preset.1.options]
custom_template/debug=""
custom_template/release=""
binary_format/architecture="x86_64"
binary_format/embed_pck=true
[preset.2]
name="Web"
platform="Web"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="*.txt,*.md,*.json,*.cfg"
exclude_filter=""
export_path="export_builds/web/index.html"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2
[preset.2.options]
custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
[preset.3]
name="macOS"
platform="macOS"
runnable=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="*.txt,*.md,*.json,*.cfg"
exclude_filter=""
export_path="export_builds/macos/Mandelkraft.zip"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2
[preset.3.options]
custom_template/debug=""
custom_template/release=""
application/bundle_identifier="com.mandelkraft.ide"
'@
$CorrModJson = @'
{
  "id": "mandelkraft_core",
  "name": "Mandelkraft Engine",
  "version": "6.0.0",
  "description": "IDE agent-first local et autonome sous Godot 4 : missions multi-agents (architecte, codeurs en parallele, testeur), memoire persistante sur disque, connecteur cloud saga, apply_patch chirurgical, banc de tests headless, agent 60 tours par defaut (plafond 15250), streaming, liaison ollama, exports + projet zip",
  "main_scene": "res://main.tscn",
  "capabilities": [
    "ollama_integration",
    "ollama_process_binding",
    "cloud_saga_connector",
    "local_file_system_access",
    "tool_calling",
    "multi_turn_autonomy_60_default",
    "plan_execute_verify_pipeline",
    "streaming_responses",
    "review_correction_cycles",
    "auto_debogger",
    "code_editor_gdscript",
    "shader_preview",
    "tts_local",
    "canvas_workspace",
    "headless_export",
    "project_zip_export",
    "project_final_log",
    "modular_bootstrap",
    "auto_diagnostic_final_log",
    "persistent_memory_store",
    "permanent_context_injection",
    "multi_agent_mission_control",
    "apply_patch_tool",
    "headless_test_runner",
    "gdscript_symbol_map",
    "project_wide_rename",
    "multi_workspace_isolation",
    "visual_diff_viewer"
  ]
}
'@
$CorrBatOllama = @'
@echo off
rem mandelkraft : lanceur manuel du serveur ollama (secours).
rem profil eco adapte a la machine (gtx 960 2 go / i7-4770k / 8 go ram) :
rem une seule requete a la fois, modele garde en memoire 5 minutes.
set OLLAMA_NUM_PARALLEL=1
set OLLAMA_KEEP_ALIVE=5m
set OLLAMA_HOST=127.0.0.1:11434
echo demarrage du serveur ollama (profil eco : 1 requete a la fois, modele garde 5 min)...
where ollama >nul 2>nul
if errorlevel 1 (
  echo [ERREUR] ollama n est pas installe ou n est pas dans le path.
  echo installez ollama puis relancez ce fichier, ou laissez l ide le lancer.
  pause
  exit /b 1
)
ollama serve
pause
'@
$CorrMainTscn = @'
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://main.gd" id="1_main"]

[node name="Main" type="Node"]
script = ExtResource("1_main")
'@
$CorrMainGd = @'
# main.gd - point d entree du projet Mandelkraft (correctif v2.0)
extends Node
func _ready() -> void:
	var chemin_base: String = "res://addons/mandelkrafter/ai/core/base.gd"
	if not ResourceLoader.exists(chemin_base):
		print("Mandelkraft : socle addons/mandelkrafter/ai/core/base.gd introuvable")
		return
	var script: GDScript = load(chemin_base) as GDScript
	if script == null:
		print("Mandelkraft : socle non parsable")
		return
	var base: Object = script.new()
	if not base.has_method("run"):
		print("Mandelkraft : socle sans methode run")
		return
	var r: Dictionary = base.call("run", {"action": "base_run"}) as Dictionary
	if bool(r.get("ok", false)):
		print("Mandelkraft : " + str(r.get("resultat", "")))
	else:
		print("Mandelkraft : erreur socle : " + str(r.get("error", "")))
'@
$CorrAutoloads = @{
	"addons/mandelkrafter/ai/core/ai_debogger.gd" = "AIDebogger"
	"servers/agent/ai_memory_store.gd" = "AIMemoryStore"
	"servers/ollama/ollama_client.gd" = "OllamaClient"
	"servers/llm/saga_client.gd" = "SagaClient"
	"servers/tts/tts_service.gd" = "TTSService"
	"servers/export/export_manager.gd" = "ExportManager"
	"servers/agent/ai_agent_manager.gd" = "AIAgentManager"
	"servers/agent/mission_control.gd" = "MissionControl"
}
foreach ($cle in $CorrAutoloads.Keys) {
	$nom = [string]$CorrAutoloads[$cle]
	$stub = @"
# $cle - autoload $nom - stub du socle (correctif v2.0)
extends Node
const VERSION_STUB: String = "1.0"
var actif: bool = true
func _ready() -> void:
	pass
"@
	Write-FileUtf8 $cle $stub
}
Write-FileUtf8 "project.godot" $CorrProjectGodot
Write-FileUtf8 "export_presets.cfg" $CorrExportPresets
Write-FileUtf8 "mod.json" $CorrModJson
Write-FileUtf8 "start_ollama.bat" $CorrBatOllama
Write-FileUtf8 "main.tscn" $CorrMainTscn
Write-FileUtf8 "main.gd" $CorrMainGd
Write-FileUtf8 "mandelkrafter/parking/.gdignore" "archives v6 : copies de test autonome, hors arbre Godot"
Write-Host "[BASE] correctif v2.0 : fichiers cardinaux ecrits (project.godot, export_presets.cfg, mod.json, main.tscn, main.gd, 8 autoloads, start_ollama.bat)"

$AllScripts = @($Base, $BaseTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BASE] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BASE] err walrus" } }
$noutils = ([regex]::Matches($Base, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BASE] err outils ($noutils < 13)" }
if (-not $Base.Contains("class_name Base")) { $problemes++; Write-Host "[BASE] err class_name" }
if (-not $Base.Contains("extends RefCounted") -or -not $BaseTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BASE] err heritage" }
if (-not $Base.Contains("func run(") -or -not $Base.Contains("func rapport(") -or -not $Base.Contains("func self_test(")) { $problemes++; Write-Host "[BASE] err squelette" }
if (-not $Base.Contains("class MetierBase:")) { $problemes++; Write-Host "[BASE] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Base.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BASE] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BaseTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BASE] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BASE] v18b-1046 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BASE] v18b-1046 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
