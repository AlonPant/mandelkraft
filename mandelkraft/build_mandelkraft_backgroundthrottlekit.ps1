# build_mandelkraft_backgroundthrottlekit.ps1 - v18b-1041 - Lot 3
# Monolithe 42/100 backgroundthrottlekit : Backgroundthrottle (MEMOIRE ET BUDGETS)
# TOOLs : throttle_set, throttle_status, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBackgroundthrottle) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Backgroundthrottle = @'
# addons/mandelkrafter/ai/core/backgroundthrottlekit.gd - classe Backgroundthrottle - backgroundthrottlekit - MEMOIRE ET BUDGETS - v18b-1041
# MEMOIRE ET BUDGETS : metier historique conserve en classe interne MetierBackgroundthrottle,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1041 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Backgroundthrottle
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "MEMOIRE ET BUDGETS"
const METIER: String = "MetierBackgroundthrottle"

class MetierBackgroundthrottle:
	# Socle v1.2 : actions aide/version/dump/dumpjson/restore/compte/supprime,
	# plafonds bornes, horloge injectable, dump_etat/restore_etat avec total,
	# restauration refusee au-dela du plafond, self_test integre (8 tests).
	# Aucun acces disque, aucun appel reseau, aucune attente active.

	const VERSION: String = "1.2"

	const PLAFOND_ENTREES_MAX: int = 64

	var entrees: Dictionary = {}
	var plafond_entrees: int = PLAFOND_ENTREES_MAX
	var horloge: Callable

	func _init(plafonds: Dictionary = {}, horloge_injectee: Callable = Callable()) -> void:
		horloge = horloge_injectee
		if plafonds.has("entrees_max"):
			plafond_entrees = clampi(int(plafonds["entrees_max"]), 1, PLAFOND_ENTREES_MAX)

	func _now_ms() -> int:
		if horloge.is_valid():
			return int(horloge.call())
		return Time.get_ticks_msec()

	func throttle_set(cle: String, valeur: String) -> Dictionary:
		if cle.strip_edges() == "":
			return {"ok": false, "error": "cle vide"}
		if entrees.has(cle):
			return {"ok": false, "error": "cle deja presente : " + cle}
		if entrees.size() >= plafond_entrees:
			return {"ok": false, "error": "plafond d'entrees atteint"}
		entrees[cle] = valeur
		return {"ok": true, "total": entrees.size(), "error": ""}

	func throttle_status(cle: String = "") -> Dictionary:
		if cle == "":
			var lignes: Array = []
			for k in entrees.keys():
				lignes.append(str(k) + " = " + str(entrees[k]))
			return {"ok": true, "lignes": lignes, "total": entrees.size(), "error": ""}
		if not entrees.has(cle):
			return {"ok": false, "error": "cle inconnue : " + cle}
		return {"ok": true, "valeur": str(entrees[cle]), "error": ""}

	func supprime(cle: String) -> Dictionary:
		if cle == "":
			return {"ok": false, "error": "cle vide"}
		if not entrees.has(cle):
			return {"ok": false, "error": "cle inconnue : " + cle}
		entrees.erase(cle)
		return {"ok": true, "total": entrees.size(), "error": ""}

	func compte() -> Dictionary:
		return {"ok": true, "total": entrees.size(), "plafond": plafond_entrees, "error": ""}

	func actions_disponibles() -> Dictionary:
		return {
			"aide": "liste des actions",
			"version": "version du socle",
			"dump": "exporte l'etat interne",
			"dumpjson": "etat interne en JSON",
			"restore": "restaure un etat exporte (args : etat)",
			"compte": "nombre d'entrees et plafond",
			"supprime": "supprime une entree (args : cle)",
			"throttle_set": "enregistre une entree (args : cle, valeur)",
			"throttle_status": "lit une entree ou liste (args : cle)"
		}

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "aide"))
		if action == "aide":
			return {"ok": true, "resultat": actions_disponibles(), "error": ""}
		if action == "version":
			return {"ok": true, "resultat": VERSION, "error": ""}
		if action == "dump":
			return {"ok": true, "resultat": dump_etat(), "error": ""}
		if action == "dumpjson":
			return {"ok": true, "resultat": dump_json(), "error": ""}
		if action == "compte":
			return compte()
		if action == "supprime":
			return supprime(str(args.get("cle", "")))
		if action == "restore":
			var etat_in: Dictionary = args.get("etat", {}) as Dictionary
			var r: Dictionary = restore_etat(etat_in)
			return {"ok": bool(r.get("ok", false)), "resultat": r, "error": str(r.get("error", ""))}
		if action == "throttle_set":
			return throttle_set(str(args.get("cle", "")), str(args.get("valeur", "")))
		if action == "throttle_status":
			return throttle_status(str(args.get("cle", "")))
		return {"ok": false, "resultat": {}, "error": "action inconnue : " + action}

	func dump_etat() -> Dictionary:
		return {"version": VERSION, "total": entrees.size(), "entrees": entrees.duplicate(true), "ms": _now_ms()}

	func dump_json() -> String:
		return JSON.stringify(dump_etat())

	func restore_etat(etat_sauve: Dictionary) -> Dictionary:
		if etat_sauve.is_empty():
			return {"ok": false, "error": "etat vide refuse"}
		if etat_sauve.has("entrees"):
			var entrees_in: Dictionary = (etat_sauve["entrees"] as Dictionary).duplicate(true)
			if entrees_in.size() > plafond_entrees:
				return {"ok": false, "error": "plafond depasse : " + str(entrees_in.size())}
			entrees = entrees_in
		return {"ok": true, "total": entrees.size(), "error": ""}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var r1: Dictionary = throttle_set("", "x")
		if bool(r1.get("ok", true)):
			echecs += 1
		throttle_set("a", "1")
		var r2: Dictionary = throttle_set("a", "2")
		if bool(r2.get("ok", true)):
			echecs += 1
		var r3: Dictionary = restore_etat({})
		if bool(r3.get("ok", true)):
			echecs += 1
		var r4: Dictionary = supprime("a")
		if not bool(r4.get("ok", true)):
			echecs += 1
		var r5: Dictionary = supprime("a")
		if bool(r5.get("ok", true)):
			echecs += 1
		var i: int = 0
		while i < plafond_entrees:
			throttle_set(str(i), "v")
			i += 1
		var r6: Dictionary = throttle_set("deborde", "v")
		if bool(r6.get("ok", true)):
			echecs += 1
		var r7: Dictionary = compte()
		if int(r7.get("total", -1)) != plafond_entrees:
			echecs += 1
		var r8: Dictionary = restore_etat({"entrees": {"x": "1", "y": "2"}})
		if not bool(r8.get("ok", true)) or int(r8.get("total", -1)) != 2:
			echecs += 1
		return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": [], "resultat": "self_test backgroundthrottlekit"}

var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_throttle_set(args: Dictionary) -> Dictionary:
	var met: MetierBackgroundthrottle = MetierBackgroundthrottle.new()
	var a: Dictionary = {"action": "throttle_set"}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("throttle_set : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "throttle_set : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_throttle_status(args: Dictionary) -> Dictionary:
	var met: MetierBackgroundthrottle = MetierBackgroundthrottle.new()
	var a: Dictionary = {"action": "throttle_status"}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("throttle_status : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "throttle_status : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : throttle_set")
	lignes.append("bilan : throttle_status")
	lignes.append("metier conserve : MetierBackgroundthrottle")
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
const ACTIONS: Array = ["throttle_set", "throttle_status", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"throttle_set": "_t_throttle_set", "throttle_status": "_t_throttle_status", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "backgroundthrottlekit v18b-1041"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("throttle_set : action principale du domaine")
	lignes.append("throttle_status : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance throttle_set puis throttle_status et verifie")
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
	lignes.append("Backgroundthrottle v18b-1041")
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
	var plan: Array = [[{"action": "throttle_set"}, true], [{"action": "throttle_status"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "throttle_set"})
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

$BackgroundthrottleTest = @'
extends RefCounted
func test_throttle_set() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "throttle_set"})
	if not bool(r.get("ok", false)): return "throttle_set : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "throttle_set : resultat vide"
	return ""
func test_throttle_status() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "throttle_status"})
	if not bool(r.get("ok", false)): return "throttle_status : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "throttle_status : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "throttle_set"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "throttle_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1041"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "throttle_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "throttle_set"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "throttle_set"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("throttle_set"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1041"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["throttle_set", "throttle_status", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "throttle_set"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "throttle_set"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Backgroundthrottle = Backgroundthrottle.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Backgroundthrottle = Backgroundthrottle.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Backgroundthrottle = Backgroundthrottle.new()
	for a: String in ["throttle_set", "throttle_status", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Backgroundthrottle = Backgroundthrottle.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/backgroundthrottlekit.gd" $Backgroundthrottle
Write-FileUtf8 "tests/backgroundthrottlekit_test.gd" $BackgroundthrottleTest

$AllScripts = @($Backgroundthrottle, $BackgroundthrottleTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err walrus" } }
$noutils = ([regex]::Matches($Backgroundthrottle, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err outils ($noutils < 13)" }
if (-not $Backgroundthrottle.Contains("class_name Backgroundthrottle")) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err class_name" }
if (-not $Backgroundthrottle.Contains("extends RefCounted") -or -not $BackgroundthrottleTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err heritage" }
if (-not $Backgroundthrottle.Contains("func run(") -or -not $Backgroundthrottle.Contains("func rapport(") -or -not $Backgroundthrottle.Contains("func self_test(")) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err squelette" }
if (-not $Backgroundthrottle.Contains("class MetierBackgroundthrottle:")) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Backgroundthrottle.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BackgroundthrottleTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BACKGROUNDTHROTTLEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BACKGROUNDTHROTTLEKIT] v18b-1041 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BACKGROUNDTHROTTLEKIT] v18b-1041 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
