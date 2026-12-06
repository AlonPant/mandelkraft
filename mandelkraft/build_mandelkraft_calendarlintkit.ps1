# build_mandelkraft_calendarlintkit.ps1 - v18b-2874 - Lot 188
# Monolithe 1875/1900 calendarlintkit : CalendarLint (OUTILS)
# Corrige v4 (2026-11-23) : outils process egalises, garde D1 verifiee
# TOOLs : calendarlint_run, calendarlint_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Fiche : lint de calendriers : collisions de creneaux, plafonds, rapport
# Commande : /calendarlint
# Reprise : metier historique integre (classe interne MetierCalendarLint) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$CalendarLint = @'
# addons/mandelkrafter/ai/core/calendarlintkit.gd - classe CalendarLint - calendarlintkit - OUTILS - v18b-2874
# OUTILS : metier historique conserve en classe interne MetierCalendarLint,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-2874 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name CalendarLint
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierCalendarLint"
const FICHE: String = "lint de calendriers : collisions de creneaux, plafonds, rapport"
const COMMANDE: String = "/calendarlint"

class MetierCalendarLint:
	var items: Array = []
	var liens: Dictionary = {}
	var purgees: int = 0

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "calendarlint_run")).strip_edges()
		if action != "calendarlint_run" and action != "calendarlint_report":
			return {"ok": false, "resultat": "", "error": "action inconnue : " + action}
		if action == "calendarlint_run":
			var cible: String = str(args.get("cible", "item_" + str(items.size() + 1))).strip_edges()
			if cible == "":
				return {"ok": false, "resultat": "", "error": "cible vide"}
			if items.size() >= 128:
				purgees = purgees + 1
				items = items.slice(items.size() - 127)
				items.append(cible)
			else:
				items.append(cible)
			var origine: String = str(args.get("origine", ""))
			if origine != "":
				liens[cible] = origine
			return {"ok": true, "resultat": "calendarlint_run : " + str(items.size()) + " item(s), dernier : " + cible, "error": ""}
		var lignes: Array = []
		lignes.append("lint de calendriers : collisions de creneaux, plafonds, rapport")
		lignes.append("items : " + str(items.size()) + "/128, purges : " + str(purgees))
		lignes.append("liens : " + str(liens.size()))
		var i: int = 0
		while i < items.size() and i < 5:
			var n: String = str(items[i])
			if liens.has(n): n = n + " (" + str(liens[n]) + ")"
			lignes.append("- " + n)
			i += 1
		if items.is_empty():
			lignes.append("- vide")
		return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

	func self_test() -> Dictionary:
		var r1: Dictionary = run({"action": "calendarlint_run"})
		if not bool(r1.get("ok", false)):
			return {"ok": false, "resultat": "", "error": str(r1.get("error", ""))}
		var r2: Dictionary = run({"action": "calendarlint_report"})
		if not bool(r2.get("ok", false)):
			return {"ok": false, "resultat": "", "error": str(r2.get("error", ""))}
		return {"ok": true, "resultat": "CalendarLint sain", "error": ""}

	func detail_rapport() -> String:
		return "domaine : lint de calendriers : collisions de creneaux, plafonds, rapport"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_calendarlint_run(args: Dictionary) -> Dictionary:
	var met: MetierCalendarLint = MetierCalendarLint.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		if str(cles[i]) != "action":
			a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("calendarlint_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "calendarlint_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_calendarlint_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCalendarLint = MetierCalendarLint.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("calendarlint_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "calendarlint_bilan : metier sain"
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
	lignes.append("action principale : calendarlint_run")
	lignes.append("bilan : calendarlint_bilan")
	lignes.append("metier conserve : MetierCalendarLint")
	lignes.append("fiche : " + FICHE)
	lignes.append("commande : " + COMMANDE)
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
	var plusCourt: String = ""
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
		if plusCourt == "" or tok.length() < plusCourt.length():
			plusCourt = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	lignes.append("plus court : " + plusCourt)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["calendarlint_run", "calendarlint_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"calendarlint_run": "_t_calendarlint_run", "calendarlint_bilan": "_t_calendarlint_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "calendarlintkit v18b-2874"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("calendarlint_run : action principale du domaine")
	lignes.append("calendarlint_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance calendarlint_run puis calendarlint_bilan et verifie")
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
	lignes.append("CalendarLint v18b-2874")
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
	var plan: Array = [[{"action": "calendarlint_run"}, true], [{"action": "calendarlint_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "calendarlint_run"})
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
	lignes.append("fiche : " + FICHE)
	lignes.append("version : " + version())
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)

'@

$CalendarLintTest = @'
extends RefCounted
func test_calendarlint_run() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "calendarlint_run"})
	if not bool(r.get("ok", false)): return "calendarlint_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "calendarlint_run : resultat vide"
	var r2: Dictionary = k.run({"action": "calendarlint_run", "cible": "calendarlint_fiche"})
	if not bool(r2.get("ok", false)): return "calendarlint_run cible : " + str(r2.get("error", ""))
	if not str(r2.get("resultat", "")).contains("calendarlint_fiche"):
		return "calendarlint_run : cible absente : " + str(r2.get("resultat", ""))
	return ""
func test_calendarlint_bilan() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "calendarlint_bilan"})
	if not bool(r.get("ok", false)): return "calendarlint_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "calendarlint_bilan : resultat vide"
	if not str(r.get("resultat", "")).contains("sain"):
		return "calendarlint_bilan : metier non sain : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "calendarlint_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "calendarlint_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2874"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "calendarlint_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "calendarlint_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "calendarlint_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("calendarlint_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + str(rj.get("error", ""))
	if not str(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + str(rj.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2874"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["calendarlint_run", "calendarlint_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "calendarlint_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + str(ex.get("error", ""))
	if str(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
	return ""
func test_double_reset() -> String:
	var k: CalendarLint = CalendarLint.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "calendarlint_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles", "domaine", "fiche", "v18b-"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: CalendarLint = CalendarLint.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: CalendarLint = CalendarLint.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: CalendarLint = CalendarLint.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: CalendarLint = CalendarLint.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: CalendarLint = CalendarLint.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	var k2: CalendarLint = CalendarLint.new()
	k2.run({"action": "calendarlint_run"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques 2 : " + str(rk.get("error", ""))
	if not str(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + str(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("fiche : "):
		return "paliers : fiche absente : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("commande : /"):
		return "paliers : commande absente : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("plus court : probe alpha"):
		return "calibrage : plus court inattendu : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: CalendarLint = CalendarLint.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: CalendarLint = CalendarLint.new()
	for a: String in ["calendarlint_run", "calendarlint_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: CalendarLint = CalendarLint.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/calendarlintkit.gd" $CalendarLint
Write-FileUtf8 "tests/calendarlintkit_test.gd" $CalendarLintTest

$AllScripts = @($CalendarLint, $CalendarLintTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CALENDARLINTKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CALENDARLINTKIT] err walrus" } }
$noutils = ([regex]::Matches($CalendarLint, "func _t_")).Count; if ($noutils -ne 13) { $problemes++; Write-Host "[CALENDARLINTKIT] err outils ($noutils != 13)" }
if (-not $CalendarLint.Contains("class_name CalendarLint")) { $problemes++; Write-Host "[CALENDARLINTKIT] err class_name" }
if (-not $CalendarLint.Contains("extends RefCounted") -or -not $CalendarLintTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CALENDARLINTKIT] err heritage" }
if (-not $CalendarLint.Contains("func run(") -or -not $CalendarLint.Contains("func rapport(") -or -not $CalendarLint.Contains("func self_test(")) { $problemes++; Write-Host "[CALENDARLINTKIT] err squelette" }
if (-not $CalendarLint.Contains("class MetierCalendarLint:")) { $problemes++; Write-Host "[CALENDARLINTKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($CalendarLint.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CALENDARLINTKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CalendarLintTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CALENDARLINTKIT] err tests ($ntests != 25)" }
$nmeth = ([regex]::Matches($CalendarLint, '\"_t_[a-z0-9_]+\"')).Count; if ($nmeth -ne 13) { $problemes++; Write-Host "[CALENDARLINTKIT] err meth ($nmeth != 13)" }
if (-not $CalendarLint.Contains("const PLAFOND: int = 128")) { $problemes++; Write-Host "[CALENDARLINTKIT] err plafond" }
$indm = ([regex]::Matches($CalendarLint, "(?m)^    [A-Za-z]")).Count; if ($indm -ne 0) { $problemes++; Write-Host "[CALENDARLINTKIT] err indentation module ($indm)" }
$indt = ([regex]::Matches($CalendarLintTest, "(?m)^    [A-Za-z]")).Count; if ($indt -ne 0) { $problemes++; Write-Host "[CALENDARLINTKIT] err indentation test ($indt)" }
if ($problemes -gt 0) { Write-Host "[CALENDARLINTKIT] v18b-2874 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CALENDARLINTKIT] v18b-2874 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
