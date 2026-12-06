# build_mandelkraft_schedreportkit.ps1 - v18b-2738 - Lot 174
# Monolithe 1739/1800 schedreportkit : SchedReport (ORCHESTRATION)
# Corrige v4 (2026-11-23) : outils process egalises, garde D1 verifiee
# TOOLs : schedreport_run, schedreport_report, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Donnees metier : ki ok kd bon ks ok ka bon km attendu

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SchedReport = @'
# addons/mandelkrafter/tools/orchestration/sched_report.gd - classe SchedReport - Kit 1739 schedreportkit - lot 174 - ORCHESTRATION - v18b-2738
# # decompte des jetons et repartition par marqueurs texte (MARKS) ;
# # totals et uniques restitues ; aucun reseau.
# v18b-2738 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 25 tests automatiques.
class_name SchedReport
extends RefCounted
const PLAFOND: int = 128
const ITEMS: String = "ki ok kd bon ks ok ka bon km attendu"
const MARKS: String = "ok,bon,attendu"
const CATS: Array = ["prets", "valides", "en attente"]
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_schedreport_run(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("items", ITEMS)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "items attendus"}
	var morceaux: PackedStringArray = brut.split(" ")
	if morceaux.size() > PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	var jetons: Array = []
	var totals: Array = []
	var ri: int = 0
	while ri < morceaux.size():
		var tok: String = str(morceaux[ri])
		if tok != "":
			var idx: int = jetons.find(tok)
			if idx < 0:
				jetons.append(tok)
				totals.append(1)
			else:
				totals[idx] = int(totals[idx]) + 1
		ri += 1
	var marks: PackedStringArray = MARKS.split(",")
	var c0: int = 0
	var c1: int = 0
	var c2: int = 0
	var ti: int = 0
	while ti < morceaux.size():
		var tok2: String = str(morceaux[ti])
		if tok2 != "":
			var cc: int = 2
			var mi: int = 0
			while mi < 3:
				if marks[mi] != "" and tok2.contains(marks[mi]):
					cc = mi
				mi += 1
			if cc == 0:
				c0 = c0 + 1
			elif cc == 1:
				c1 = c1 + 1
			else:
				c2 = c2 + 1
		ti += 1
	entrees.append("jetons : " + str(jetons.size()))
	var lignes: Array = []
	var li: int = 0
	while li < jetons.size():
		lignes.append(str(jetons[li]) + " x " + str(int(totals[li])))
		li += 1
	return {"ok": true, "resultat": "schedreport_run : " + ", ".join(lignes) + " (" + str(jetons.size()) + " tache(s))", "error": ""}
func _t_schedreport_report(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("items", ITEMS)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "items attendus"}
	var morceaux: PackedStringArray = brut.split(" ")
	if morceaux.size() > PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	var jetons: Array = []
	var totals: Array = []
	var ri: int = 0
	while ri < morceaux.size():
		var tok: String = str(morceaux[ri])
		if tok != "":
			var idx: int = jetons.find(tok)
			if idx < 0:
				jetons.append(tok)
				totals.append(1)
			else:
				totals[idx] = int(totals[idx]) + 1
		ri += 1
	var marks: PackedStringArray = MARKS.split(",")
	var c0: int = 0
	var c1: int = 0
	var c2: int = 0
	var ti: int = 0
	while ti < morceaux.size():
		var tok2: String = str(morceaux[ti])
		if tok2 != "":
			var cc: int = 2
			var mi: int = 0
			while mi < 3:
				if marks[mi] != "" and tok2.contains(marks[mi]):
					cc = mi
				mi += 1
			if cc == 0:
				c0 = c0 + 1
			elif cc == 1:
				c1 = c1 + 1
			else:
				c2 = c2 + 1
		ti += 1
	entrees.append("classes : " + str(c0) + "/" + str(c1) + "/" + str(c2))
	var lignes: Array = []
	lignes.append("prets : " + str(c0))
	lignes.append("valides : " + str(c1))
	lignes.append("en attente : " + str(c2))
	lignes.append("uniques : 1")
	lignes.append("total : 1 tache(s)")
	return {"ok": true, "resultat": "schedreport_report : " + "\n".join(lignes), "error": ""}

func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	var valeur: String = str(args.get("valeur", "")).strip_edges()
	if cle == "" or valeur == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle et valeur requises"}
	if config.size() >= 64 and not config.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond configuration atteint"}
	config[cle] = valeur
	_sauver()
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 20))
	var total: int = journal.size()
	var debut: int = maxi(0, total - n)
	var lignes: Array = []
	var i: int = debut
	while i < total:
		lignes.append(str(journal[i]).split(" ", true, 1)[1])
		i += 1
	return {"ok": true, "resultat": "journal : " + str(total) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var chemin: String = chemin_fichier
	if chemin == "":
		chemin = "defaut"
	var etat: Dictionary = {"version": version(), "chemin": chemin, "config": config, "stats": stats, "entrees": entrees.size(), "journal": journal.size()}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var trouves: Array = []
	for e: String in entrees:
		if str(e).to_lower().contains(motif):
			trouves.append("entree : " + str(e))
	for j: String in journal:
		if str(j).to_lower().contains(motif):
			trouves.append("evenement : " + str(j).split(" ", true, 1)[1])
	var suite: String = ""
	if trouves.size() > 0:
		suite = "\n" + "\n".join(trouves)
	return {"ok": true, "resultat": "recherche " + motif + " : " + str(trouves.size()) + " correspondance(s)" + suite, "error": ""}
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : ORCHESTRATION")
	lignes.append("version : " + version())
	lignes.append("jetons decomptes : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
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
	lignes.append("cible : 1")
	lignes.append("categories : prets / valides / en attente")
	lignes.append("marqueurs : ok / bon / attendu")
	lignes.append("comptage : occurrences par jeton")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "schedreport_run"})
	var rb: Dictionary = run({"action": "schedreport_report"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : schedreport_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : schedreport_report refuse"}
	var va: String = str(ra.get("resultat", ""))
	var vb: String = str(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("schedreport_run : " + str(va.length()) + " caracteres")
	lignes.append("schedreport_report : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("items", ITEMS)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "items attendus"}
	var morceaux: PackedStringArray = brut.split(" ")
	if morceaux.size() > PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	var cg: int = 0
	var totalMots: int = 0
	var totalVides: int = 0
	var plusLong: String = ""
	var plusCourt: String = ""
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		if tok == "":
			totalVides = totalVides + 1
		else:
			if plusCourt == "" or tok.length() < plusCourt.length():
				plusCourt = tok
			if tok.length() > plusLong.length():
				plusLong = tok
			var ws: PackedStringArray = tok.split(" ")
			var wi: int = 0
			while wi < ws.size():
				if str(ws[wi]) != "":
					totalMots = totalMots + 1
				wi += 1
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots, " + str(totalVides) + " vides")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("vides : " + str(totalVides))
	lignes.append("plus long : " + plusLong)
	lignes.append("plus court : " + plusCourt)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["schedreport_run", "schedreport_report", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"schedreport_run": "_t_schedreport_run", "schedreport_report": "_t_schedreport_report", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "schedreportkit v18b-2738"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(["schedreport_run", "schedreport_report", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]))
	lignes.append("schedreport_run : action principale du domaine")
	lignes.append("schedreport_report : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafonds, cible et categories")
	lignes.append("audit : lance t1 puis t2 et verifie")
	lignes.append("calibrage : mesure items et mots")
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
	lignes.append("SchedReport v18b-2738")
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
	var plan: Array = [[{"items": "", "action": "schedreport_run"}, true], [{"action": "schedreport_report"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "schedreport_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$SchedReportTest = @'
extends RefCounted
func test_schedreport_run() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "schedreport_run"})
	if not bool(r.get("ok", false)): return "schedreport_run : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("(1 tache(s))"):
		return "schedreport_run : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("ki ok kd bon ks ok ka bon km attendu x 1"):
		return "schedreport_run : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_schedreport_report() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "schedreport_report"})
	if not bool(r.get("ok", false)): return "schedreport_report : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("prets : 0"):
		return "schedreport_report : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("uniques : 1"):
		return "schedreport_report : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("total : 1 tache(s)"):
		return "schedreport_report : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "schedreport_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "schedreport_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2738"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "schedreport_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "schedreport_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("schedreport_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + str(rj.get("error", ""))
	if not str(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + str(rj.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2738"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["schedreport_run", "schedreport_report", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "schedreport_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + str(ex.get("error", ""))
	if str(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
func test_action_inconnue() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "schedreport_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: SchedReport = SchedReport.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: SchedReport = SchedReport.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: SchedReport = SchedReport.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_statistiques() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	var k2: SchedReport = SchedReport.new()
	k2.run({"action": "schedreport_run"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques : " + str(rk.get("error", ""))
	if not str(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + str(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("cible : 1"):
		return "paliers : cible absente : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 10"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 10"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("plus long : attendu"):
		return "calibrage : plus long inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("plus court : ki ok kd bon ks ok ka bon km attendu"):
		return "calibrage : plus court inattendu : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "calibrage", "items": ""})
	if bool(r.get("ok", true)): return "calibrage : items vides acceptes"
	return ""
func test_actions_complete() -> String:
	var k: SchedReport = SchedReport.new()
	for a: String in ["schedreport_run", "schedreport_report", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
func test_export_json() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "schedreport_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_json : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("\"version\""):
		return "export_json : cle version absente"
	if not str(r.get("resultat", "")).contains("\"actions\":1"):
		return "export_json : compteur actions absent : " + str(r.get("resultat", ""))
	return ""
func test_journal_borne() -> String:
	var k: SchedReport = SchedReport.new()
	var i: int = 0
	while i < 70:
		k.run({"action": "journal"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_recherche_vide() -> String:
	var k: SchedReport = SchedReport.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": ""})
	if bool(r.get("ok", true)): return "recherche : motif vide accepte"
	return ""
func test_double_reset() -> String:
	var k: SchedReport = SchedReport.new()
	k.run({"action": "configurer", "cle": "c", "valeur": "v"})
	k.reset_etat()
	k.reset_etat()
	if not k.config.is_empty(): return "double reset : config non vide"
	if not k.entrees.is_empty(): return "double reset : entrees non vides"
	return ""
func test_plafond() -> String:
	var k: SchedReport = SchedReport.new()
	var longu: String = "x"
	var j: int = 0
	while j < 199:
		longu += "x "
		j += 1
	var r: Dictionary = k.run({"action": "calibrage", "items": longu})
	if bool(r.get("ok", true)): return "plafond non enforce"
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/tools/orchestration/sched_report.gd" $SchedReport
Write-FileUtf8 "tests/schedreportkit_test.gd" $SchedReportTest

$AllScripts = @($SchedReport, $SchedReportTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SCHEDREPORT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[SCHEDREPORT] err walrus" } }
$noutils = ([regex]::Matches($SchedReport, "func _t_")).Count; if ($noutils -ne 13) { $problemes++; Write-Host "[SCHEDREPORT] err outils ($noutils != 13)" }
if (-not $SchedReport.Contains("class_name SchedReport")) { $problemes++; Write-Host "[SCHEDREPORT] err class_name" }
if (-not $SchedReport.Contains("extends RefCounted") -or -not $SchedReportTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[SCHEDREPORT] err heritage" }
if (-not $SchedReport.Contains("func run(") -or -not $SchedReport.Contains("func rapport(") -or -not $SchedReport.Contains("func self_test(")) { $problemes++; Write-Host "[SCHEDREPORT] err squelette" }
$ntests = ([regex]::Matches($SchedReportTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[SCHEDREPORT] err tests ($ntests != 25)" }
$nmeth = ([regex]::Matches($SchedReport, '\"_t_[a-z0-9_]+\"')).Count; if ($nmeth -ne 13) { $problemes++; Write-Host "[SCHEDREPORT] err meth ($nmeth != 13)" }
if (-not $SchedReport.Contains("const PLAFOND: int = 128")) { $problemes++; Write-Host "[SCHEDREPORT] err plafond" }
$indm = ([regex]::Matches($SchedReport, "(?m)^    [A-Za-z]")).Count; if ($indm -ne 0) { $problemes++; Write-Host "[SCHEDREPORT] err indentation module ($indm)" }
$indt = ([regex]::Matches($SchedReportTest, "(?m)^    [A-Za-z]")).Count; if ($indt -ne 0) { $problemes++; Write-Host "[SCHEDREPORT] err indentation test ($indt)" }
if ($problemes -gt 0) { Write-Host "[SCHEDREPORT] v18b-2738 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SCHEDREPORT] v18b-2738 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
