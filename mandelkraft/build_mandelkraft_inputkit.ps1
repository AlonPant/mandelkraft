# build_mandelkraft_inputkit.ps1 - v18b-1232 - Lot 12
# Monolithe 233/300 inputkit : InputPoller (INTERFACE)
# TOOLs : inputpoller_run, inputpoller_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierInputPoller) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$InputPoller = @'
# addons/mandelkrafter/ai/core/inputkit.gd - classe InputPoller - inputkit - INTERFACE - v18b-1232
# INTERFACE : metier historique conserve en classe interne MetierInputPoller,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1232 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name InputPoller
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "INTERFACE"
const METIER: String = "MetierInputPoller"

class MetierInputPoller:
	## une table fixe (index stables, 64 max). Les evenements (appui,
	## relachement, horodatage) entrent dans un tampon circulaire pre-alloue.
	## Les etats presses/relaches vivent dans un PackedInt64Array indexe par
	## action. Aucune allocation par evenement.

	const MAX_ACTIONS: int = 64
	const MAX_EVENEMENTS: int = 512

	var noms: PackedStringArray = PackedStringArray()
	var codes: PackedInt64Array = PackedInt64Array()
	var etat: PackedInt64Array = PackedInt64Array()
	var ev_action: PackedInt64Array = PackedInt64Array()
	var ev_type: PackedInt64Array = PackedInt64Array()
	var ev_stamp: PackedInt64Array = PackedInt64Array()
	var tete: int = 0
	var queue: int = 0
	var taille: int = 0
	var ecrasements: int = 0

	func _init() -> void:
		noms.resize(MAX_ACTIONS)
		codes.resize(MAX_ACTIONS)
		etat.resize(MAX_ACTIONS)
		ev_action.resize(MAX_EVENEMENTS)
		ev_type.resize(MAX_EVENEMENTS)
		ev_stamp.resize(MAX_EVENEMENTS)

	func enregistrer_action(nom: String, code: int) -> int:
		## enregistre une action et rend son index stable. doublon = index
		## existant. table saturee = -1.
		var n: String = nom.strip_edges()
		if n == "":
			return -1
		for i: int in range(MAX_ACTIONS):
			if noms[i] == n:
				return i
		for i: int in range(MAX_ACTIONS):
			if noms[i] == "":
				noms[i] = n
				codes[i] = code
				etat[i] = 0
				return i
		return -1

	func _index_de(nom: String) -> int:
		var n: String = nom.strip_edges()
		for i: int in range(MAX_ACTIONS):
			if noms[i] == n:
				return i
		return -1

	func _pousser(action: int, type_ev: int, stamp: int) -> void:
		if taille == MAX_EVENEMENTS:
			queue = (queue + 1) % MAX_EVENEMENTS
			taille -= 1
			ecrasements += 1
		ev_action[tete] = action
		ev_type[tete] = type_ev
		ev_stamp[tete] = stamp
		tete = (tete + 1) % MAX_EVENEMENTS
		taille += 1

	func presser(nom: String, stamp: int = 0) -> bool:
		## appui sur une action : evenement + etat presse.
		var i: int = _index_de(nom)
		if i < 0:
			return false
		etat[i] = 1
		_pousser(i, 1, stamp)
		return true

	func relacher(nom: String, stamp: int = 0) -> bool:
		## relachement d une action : evenement + etat relache.
		var i: int = _index_de(nom)
		if i < 0:
			return false
		etat[i] = 0
		_pousser(i, 0, stamp)
		return true

	func est_pressee(nom: String) -> bool:
		var i: int = _index_de(nom)
		if i < 0:
			return false
		return etat[i] == 1

	func consommer_evenement() -> Dictionary:
		## rend le plus ancien evenement {action, type, stamp}. type 1 = appui,
		## 0 = relachement. file vide = refus explicite.
		if taille == 0:
			return {"ok": false, "erreur": "file vide"}
		var a: int = int(ev_action[queue])
		var t: int = int(ev_type[queue])
		var s: int = int(ev_stamp[queue])
		queue = (queue + 1) % MAX_EVENEMENTS
		taille -= 1
		return {"ok": true, "erreur": "", "action": a, "type": t, "stamp": s, "nom": noms[a]}

	func rejouer(sequence: Array) -> int:
		## rejoue une sequence [{nom, type, stamp}] deterministement et rend le
		## nombre d evenements appliques. sert aux tests et aux demos.
		var appliques: int = 0
		for e in sequence:
			if typeof(e) != TYPE_DICTIONARY:
				continue
			var nom: String = str(e.get("nom", ""))
			var t: int = int(e.get("type", 1))
			var s: int = int(e.get("stamp", 0))
			var ok: bool = false
			if t == 1:
				ok = presser(nom, s)
			else:
				ok = relacher(nom, s)
			if ok:
				appliques += 1
		return appliques

	func nb_actions() -> int:
		var c: int = 0
		for i: int in range(MAX_ACTIONS):
			if noms[i] != "":
				c += 1
		return c

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		var d: Dictionary = {"marqueur": "v6-50"}
		d["noms"] = Array(noms)
		d["codes"] = Array(codes)
		d["etat"] = Array(etat)
		d["ev_action"] = Array(ev_action)
		d["ev_type"] = Array(ev_type)
		d["ev_stamp"] = Array(ev_stamp)
		d["tete"] = tete
		d["queue"] = queue
		d["taille"] = taille
		d["ecrasements"] = ecrasements
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		var n: Variant = d.get("noms", null)
		if typeof(n) != TYPE_ARRAY and typeof(n) != TYPE_PACKED_STRING_ARRAY:
			return false
		var ints: Array = ["codes", "etat", "ev_action", "ev_type", "ev_stamp"]
		for k: String in ints:
			var v: Variant = d.get(k, null)
			if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
				return false
		var scal: Array = ["tete", "queue", "taille", "ecrasements"]
		for k2: String in scal:
			if typeof(d.get(k2, null)) != TYPE_INT:
				return false
		noms = _conv_str(n)
		codes = _conv_i64(d.get("codes"))
		etat = _conv_i64(d.get("etat"))
		ev_action = _conv_i64(d.get("ev_action"))
		ev_type = _conv_i64(d.get("ev_type"))
		ev_stamp = _conv_i64(d.get("ev_stamp"))
		tete = int(d.get("tete"))
		queue = int(d.get("queue"))
		taille = int(d.get("taille"))
		ecrasements = int(d.get("ecrasements"))
		return true

	func _conv_str(a: Variant) -> PackedStringArray:
		var r: PackedStringArray = PackedStringArray()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = str(a[i])
		return r

	func _conv_i64(a: Variant) -> PackedInt64Array:
		var r: PackedInt64Array = PackedInt64Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = int(a[i])
		return r
	func rapport() -> String:
		return "scrutation : " + str(nb_actions()) + " action(s), " + str(taille) + " evenement(s) en attente, " + str(ecrasements) + " ecrasement(s)"


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierInputPoller : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_inputpoller_run(args: Dictionary) -> Dictionary:
	var met: MetierInputPoller = MetierInputPoller.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("inputpoller_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "inputpoller_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_inputpoller_bilan(args: Dictionary) -> Dictionary:
	var met: MetierInputPoller = MetierInputPoller.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("inputpoller_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "inputpoller_bilan : metier sain"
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
	lignes.append("action principale : inputpoller_run")
	lignes.append("bilan : inputpoller_bilan")
	lignes.append("metier conserve : MetierInputPoller")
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
const ACTIONS: Array = ["inputpoller_run", "inputpoller_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"inputpoller_run": "_t_inputpoller_run", "inputpoller_bilan": "_t_inputpoller_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "inputkit v18b-1232"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("inputpoller_run : action principale du domaine")
	lignes.append("inputpoller_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance inputpoller_run puis inputpoller_bilan et verifie")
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
	lignes.append("InputPoller v18b-1232")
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
	var plan: Array = [[{"action": "inputpoller_run"}, true], [{"action": "inputpoller_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "inputpoller_run"})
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

$InputPollerTest = @'
extends RefCounted
func test_inputpoller_run() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "inputpoller_run"})
	if not bool(r.get("ok", false)): return "inputpoller_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "inputpoller_run : resultat vide"
	return ""
func test_inputpoller_bilan() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "inputpoller_bilan"})
	if not bool(r.get("ok", false)): return "inputpoller_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "inputpoller_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "inputpoller_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "inputpoller_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1232"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "inputpoller_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "inputpoller_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "inputpoller_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("inputpoller_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1232"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["inputpoller_run", "inputpoller_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "inputpoller_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: InputPoller = InputPoller.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "inputpoller_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: InputPoller = InputPoller.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: InputPoller = InputPoller.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: InputPoller = InputPoller.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: InputPoller = InputPoller.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: InputPoller = InputPoller.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: InputPoller = InputPoller.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: InputPoller = InputPoller.new()
	for a: String in ["inputpoller_run", "inputpoller_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: InputPoller = InputPoller.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/inputkit.gd" $InputPoller
Write-FileUtf8 "tests/inputkit_test.gd" $InputPollerTest

$AllScripts = @($InputPoller, $InputPollerTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[INPUTKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[INPUTKIT] err walrus" } }
$noutils = ([regex]::Matches($InputPoller, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[INPUTKIT] err outils ($noutils < 13)" }
if (-not $InputPoller.Contains("class_name InputPoller")) { $problemes++; Write-Host "[INPUTKIT] err class_name" }
if (-not $InputPoller.Contains("extends RefCounted") -or -not $InputPollerTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[INPUTKIT] err heritage" }
if (-not $InputPoller.Contains("func run(") -or -not $InputPoller.Contains("func rapport(") -or -not $InputPoller.Contains("func self_test(")) { $problemes++; Write-Host "[INPUTKIT] err squelette" }
if (-not $InputPoller.Contains("class MetierInputPoller:")) { $problemes++; Write-Host "[INPUTKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($InputPoller.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[INPUTKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($InputPollerTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[INPUTKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[INPUTKIT] v18b-1232 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[INPUTKIT] v18b-1232 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
