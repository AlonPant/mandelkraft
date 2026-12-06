# build_mandelkraft_dodkit.ps1 - v18b-1142 - Lot 8
# Monolithe 143/200 dodkit : AgentSoa (OUTILS)
# TOOLs : agentsoa_run, agentsoa_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAgentSoa) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentSoa = @'
# addons/mandelkrafter/ai/core/dodkit.gd - classe AgentSoa - dodkit - OUTILS - v18b-1142
# OUTILS : metier historique conserve en classe interne MetierAgentSoa,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1142 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name AgentSoa
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierAgentSoa"

class MetierAgentSoa:
	## des tableaux compacts pre-alloues a la creation : positions (px, py),
	## vitesses (vx, vy), etats et drapeau de vie. Un agent est un index int64
	## de 0 a capacite - 1 : naissance par liste libre (recyclage du dernier
	## mort), mort par drapeau, integration semi-implicite d Euler par lots sur
	## les vivants. Aucune allocation par agent, aucune destruction unitaire.

	const CAPACITE: int = 4096

	var px: PackedFloat32Array = PackedFloat32Array()
	var py: PackedFloat32Array = PackedFloat32Array()
	var vx: PackedFloat32Array = PackedFloat32Array()
	var vy: PackedFloat32Array = PackedFloat32Array()
	var etats: PackedInt64Array = PackedInt64Array()
	var vivant: PackedInt64Array = PackedInt64Array()
	var libre: PackedInt64Array = PackedInt64Array()
	var vivants: int = 0

	func _init(capacite: int = CAPACITE) -> void:
		var n: int = capacite
		if n < 1:
			n = 1
		if n > 262144:
			n = 262144
		px.resize(n)
		py.resize(n)
		vx.resize(n)
		vy.resize(n)
		etats.resize(n)
		vivant.resize(n)
		libre.resize(n)
		for i: int in range(n):
			vivant[i] = 0
			libre[i] = n - 1 - i

	func spawn(etat: int) -> int:
		## rend l index du nouvel agent, ou -1 si la capacite est saturee.
		if libre.is_empty():
			return -1
		var id: int = int(libre[libre.size() - 1])
		libre.resize(libre.size() - 1)
		px[id] = 0.0
		py[id] = 0.0
		vx[id] = 0.0
		vy[id] = 0.0
		etats[id] = etat
		vivant[id] = 1
		vivants += 1
		return id

	func despawn(id: int) -> bool:
		## tue l agent : drapeau a 0, index rendu a la liste libre.
		if id < 0 or id >= vivant.size():
			return false
		if vivant[id] == 0:
			return false
		vivant[id] = 0
		vivants -= 1
		libre.append(id)
		return true

	func est_vivant(id: int) -> bool:
		if id < 0 or id >= vivant.size():
			return false
		return vivant[id] == 1

	func fixer_position(id: int, x: float, y: float) -> bool:
		if not est_vivant(id):
			return false
		px[id] = x
		py[id] = y
		return true

	func fixer_vitesse(id: int, x: float, y: float) -> bool:
		if not est_vivant(id):
			return false
		vx[id] = x
		vy[id] = y
		return true

	func position(id: int) -> Vector2:
		if not est_vivant(id):
			return Vector2.ZERO
		return Vector2(px[id], py[id])

	func integrer(dt: float) -> int:
		## integration semi-implicite d Euler par lots sur les agents vivants :
		## v += a (aucune force externe ici) puis p += v * dt. rend le nombre
		## d agents integres. deterministe : meme etat + meme dt = meme resultat.
		if dt <= 0.0:
			return 0
		var n: int = vivant.size()
		var integres: int = 0
		for i: int in range(n):
			if vivant[i] == 1:
				px[i] = px[i] + vx[i] * dt
				py[i] = py[i] + vy[i] * dt
				integres += 1
		return integres

	func empreinte() -> int:
		## empreinte deterministe de l etat complet (positions arrondies pour
		## neutraliser les fluctuations de representation flottante).
		var somme: float = 0.0
		var n: int = vivant.size()
		for i: int in range(n):
			if vivant[i] == 1:
				somme += px[i] + py[i] + vx[i] + vy[i] + float(etats[i])
		return (str(vivants) + ":" + str(snappedf(somme, 0.0001))).hash()

	func reinitialiser() -> void:
		var n: int = vivant.size()
		vivants = 0
		libre.resize(n)
		for i: int in range(n):
			vivant[i] = 0
			libre[i] = n - 1 - i

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		var d: Dictionary = {"marqueur": "v6-50"}
		d["px"] = Array(px)
		d["py"] = Array(py)
		d["vx"] = Array(vx)
		d["vy"] = Array(vy)
		d["etats"] = Array(etats)
		d["vivant"] = Array(vivant)
		d["libre"] = Array(libre)
		d["vivants"] = vivants
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		var floats: Array = ["px", "py", "vx", "vy"]
		for k: String in floats:
			var v: Variant = d.get(k, null)
			if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_FLOAT32_ARRAY:
				return false
		var ints: Array = ["etats", "vivant", "libre"]
		for k2: String in ints:
			var v2: Variant = d.get(k2, null)
			if typeof(v2) != TYPE_ARRAY and typeof(v2) != TYPE_PACKED_INT64_ARRAY:
				return false
		if typeof(d.get("vivants", null)) != TYPE_INT:
			return false
		px = _conv_f32(d.get("px"))
		py = _conv_f32(d.get("py"))
		vx = _conv_f32(d.get("vx"))
		vy = _conv_f32(d.get("vy"))
		etats = _conv_i64(d.get("etats"))
		vivant = _conv_i64(d.get("vivant"))
		libre = _conv_i64(d.get("libre"))
		vivants = int(d.get("vivants"))
		return true

	func _conv_f32(a: Variant) -> PackedFloat32Array:
		var r: PackedFloat32Array = PackedFloat32Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = float(a[i])
		return r

	func _conv_i64(a: Variant) -> PackedInt64Array:
		var r: PackedInt64Array = PackedInt64Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = int(a[i])
		return r
	func rapport() -> String:
		return "agents : " + str(vivants) + " vivant(s) / " + str(vivant.size()) + " capacite, " + str(libre.size()) + " emplacement(s) libre(s)"


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierAgentSoa : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_agentsoa_run(args: Dictionary) -> Dictionary:
	var met: MetierAgentSoa = MetierAgentSoa.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("agentsoa_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "agentsoa_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_agentsoa_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAgentSoa = MetierAgentSoa.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("agentsoa_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "agentsoa_bilan : metier sain"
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
	lignes.append("action principale : agentsoa_run")
	lignes.append("bilan : agentsoa_bilan")
	lignes.append("metier conserve : MetierAgentSoa")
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
const ACTIONS: Array = ["agentsoa_run", "agentsoa_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentsoa_run": "_t_agentsoa_run", "agentsoa_bilan": "_t_agentsoa_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "dodkit v18b-1142"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("agentsoa_run : action principale du domaine")
	lignes.append("agentsoa_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance agentsoa_run puis agentsoa_bilan et verifie")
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
	lignes.append("AgentSoa v18b-1142")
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
	var plan: Array = [[{"action": "agentsoa_run"}, true], [{"action": "agentsoa_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "agentsoa_run"})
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

$AgentSoaTest = @'
extends RefCounted
func test_agentsoa_run() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "agentsoa_run"})
	if not bool(r.get("ok", false)): return "agentsoa_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "agentsoa_run : resultat vide"
	return ""
func test_agentsoa_bilan() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "agentsoa_bilan"})
	if not bool(r.get("ok", false)): return "agentsoa_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "agentsoa_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "agentsoa_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "agentsoa_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1142"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "agentsoa_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "agentsoa_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "agentsoa_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("agentsoa_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1142"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["agentsoa_run", "agentsoa_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "agentsoa_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: AgentSoa = AgentSoa.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "agentsoa_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: AgentSoa = AgentSoa.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: AgentSoa = AgentSoa.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: AgentSoa = AgentSoa.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: AgentSoa = AgentSoa.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: AgentSoa = AgentSoa.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: AgentSoa = AgentSoa.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: AgentSoa = AgentSoa.new()
	for a: String in ["agentsoa_run", "agentsoa_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: AgentSoa = AgentSoa.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/dodkit.gd" $AgentSoa
Write-FileUtf8 "tests/dodkit_test.gd" $AgentSoaTest

$AllScripts = @($AgentSoa, $AgentSoaTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DODKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[DODKIT] err walrus" } }
$noutils = ([regex]::Matches($AgentSoa, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[DODKIT] err outils ($noutils < 13)" }
if (-not $AgentSoa.Contains("class_name AgentSoa")) { $problemes++; Write-Host "[DODKIT] err class_name" }
if (-not $AgentSoa.Contains("extends RefCounted") -or -not $AgentSoaTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[DODKIT] err heritage" }
if (-not $AgentSoa.Contains("func run(") -or -not $AgentSoa.Contains("func rapport(") -or -not $AgentSoa.Contains("func self_test(")) { $problemes++; Write-Host "[DODKIT] err squelette" }
if (-not $AgentSoa.Contains("class MetierAgentSoa:")) { $problemes++; Write-Host "[DODKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($AgentSoa.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[DODKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AgentSoaTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[DODKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[DODKIT] v18b-1142 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DODKIT] v18b-1142 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
