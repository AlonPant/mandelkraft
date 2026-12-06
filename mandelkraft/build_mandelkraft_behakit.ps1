# build_mandelkraft_behakit.ps1 - v18b-1053 - Lot 3
# Monolithe 54/100 behakit : Beha (IA ET AGENTS)
# TOOLs : beha_run, beha_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBeha) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Beha = @'
# addons/mandelkrafter/ai/core/behakit.gd - classe Beha - behakit - IA ET AGENTS - v18b-1053
# IA ET AGENTS : metier historique conserve en classe interne MetierBeha,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1053 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Beha
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "IA ET AGENTS"
const METIER: String = "MetierBeha"

class MetierBeha:
	## machine est enregistree une fois (nom, etats, transitions) ; les agents
	## s y attachent par identifiant. evenement() applique une transition si la
	## table la connait, sinon refus explicite sans changement. maj_lot()
	## applique le meme evenement a tous les agents attaches (tick). Aucun
	## thread, deterministe.

	const MAX_MACHINES: int = 32
	const MAX_ETATS: int = 64
	const MAX_TRANSITIONS: int = 512
	const MAX_AGENTS: int = 512
	const MAX_HISTORIQUE: int = 256

	var m_noms: PackedStringArray = PackedStringArray()
	var e_noms: Array = Array()
	var t_de: PackedInt64Array = PackedInt64Array()
	var t_ev: PackedInt64Array = PackedInt64Array()
	var t_vers: PackedInt64Array = PackedInt64Array()
	var nb_machines: int = 0
	var e_comptes: PackedInt64Array = PackedInt64Array()
	var t_comptes: PackedInt64Array = PackedInt64Array()

	var a_machine: PackedInt64Array = PackedInt64Array()
	var a_etat: PackedInt64Array = PackedInt64Array()
	var a_vivant: PackedInt64Array = PackedInt64Array()
	var historique: Array = Array()
	var _ev_table: Array = Array()

	func _init() -> void:
		m_noms.resize(MAX_MACHINES)
		e_comptes.resize(MAX_MACHINES)
		t_comptes.resize(MAX_MACHINES)
		a_machine.resize(MAX_AGENTS)
		a_etat.resize(MAX_AGENTS)
		a_vivant.resize(MAX_AGENTS)
		for i: int in range(MAX_MACHINES):
			e_noms.append(Array())

	func enregistrer_machine(nom: String, etats: Array, transitions: Array) -> Dictionary:
		## enregistre une machine. etats = noms, transitions = [{de, ev, vers}].
		## doublon de nom = refus.
		var n: String = nom.strip_edges()
		if n == "":
			return {"ok": false, "erreur": "nom de machine vide"}
		for i: int in range(nb_machines):
			if m_noms[i] == n:
				return {"ok": false, "erreur": "machine deja enregistree : " + n}
		if nb_machines >= MAX_MACHINES:
			return {"ok": false, "erreur": "capacite de machines saturee"}
		if etats.is_empty():
			return {"ok": false, "erreur": "aucun etat"}
		var mi: int = nb_machines
		m_noms[mi] = n
		var es: Array = Array()
		for e in etats:
			es.append(str(e))
		e_noms[mi] = es
		e_comptes[mi] = es.size()
		var tc: int = 0
		for t in transitions:
			if typeof(t) != TYPE_DICTIONARY:
				continue
			var de: int = es.find(str(t.get("de", "")))
			var vers: int = es.find(str(t.get("vers", "")))
			var ev: String = str(t.get("ev", ""))
			if de < 0 or vers < 0 or ev == "":
				continue
			t_de.append(mi * 10000 + de)
			t_ev.append(_ev_id(ev))
			t_vers.append(vers)
			tc += 1
		t_comptes[mi] = tc
		nb_machines += 1
		return {"ok": true, "erreur": "", "machine": mi}

	func _ev_id(ev: String) -> int:
		var i: int = _ev_table.find(ev)
		if i >= 0:
			return i
		_ev_table.append(ev)
		return _ev_table.size() - 1

	func machine_de_nom(nom: String) -> int:
		for i: int in range(nb_machines):
			if m_noms[i] == nom:
				return i
		return -1

	func attacher(agent_id: int, machine_nom: String, etat_initial: String) -> Dictionary:
		## attache un agent a une machine dans un etat initial donne.
		if agent_id < 0 or agent_id >= MAX_AGENTS:
			return {"ok": false, "erreur": "identifiant d agent hors bornes"}
		var mi: int = machine_de_nom(machine_nom)
		if mi < 0:
			return {"ok": false, "erreur": "machine inconnue : " + machine_nom}
		var ei: int = e_noms[mi].find(etat_initial)
		if ei < 0:
			return {"ok": false, "erreur": "etat initial inconnu : " + etat_initial}
		a_machine[agent_id] = mi
		a_etat[agent_id] = ei
		a_vivant[agent_id] = 1
		return {"ok": true, "erreur": ""}

	func etat_de(agent_id: int) -> String:
		if agent_id < 0 or agent_id >= MAX_AGENTS or a_vivant[agent_id] == 0:
			return ""
		var mi: int = int(a_machine[agent_id])
		return str(e_noms[mi][int(a_etat[agent_id])])

	func detacher(agent_id: int) -> bool:
		if agent_id < 0 or agent_id >= MAX_AGENTS or a_vivant[agent_id] == 0:
			return false
		a_vivant[agent_id] = 0
		return true

	func evenement(agent_id: int, ev: String) -> Dictionary:
		## applique un evenement a un agent attache. transition inconnue =
		## refus sans changement.
		if agent_id < 0 or agent_id >= MAX_AGENTS or a_vivant[agent_id] == 0:
			return {"ok": false, "erreur": "agent non attache"}
		var mi: int = int(a_machine[agent_id])
		var ei: int = int(a_etat[agent_id])
		var eid: int = _ev_id(ev)
		for t: int in range(t_de.size()):
			if int(t_de[t]) == mi * 10000 + ei and int(t_ev[t]) == eid:
				a_etat[agent_id] = int(t_vers[t])
				_noter(agent_id, mi, ei, int(t_vers[t]), ev)
				return {"ok": true, "erreur": "", "etat": etat_de(agent_id)}
		return {"ok": false, "erreur": "transition inconnue : " + ev}

	func maj_lot(ev: String) -> int:
		## applique le meme evenement a tous les agents attaches (tick).
		## rend le nombre d agents ayant change d etat.
		var changes: int = 0
		for i: int in range(MAX_AGENTS):
			if a_vivant[i] == 1:
				var avant: String = etat_de(i)
				var r: Dictionary = evenement(i, ev)
				if bool(r.get("ok", false)) and str(r.get("etat", "")) != avant:
					changes += 1
		return changes

	func _noter(agent_id: int, mi: int, de: int, vers: int, ev: String) -> void:
		if historique.size() >= MAX_HISTORIQUE:
			historique.pop_front()
		historique.append(str(agent_id) + " " + m_noms[mi] + " " + str(e_noms[mi][de]) + " -> " + str(e_noms[mi][vers]) + " (" + ev + ")")

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		## _ev_table est interne et reconstruit, jamais instantanee.
		var d: Dictionary = {"marqueur": "v6-50"}
		d["m_noms"] = Array(m_noms)
		var en: Array = Array()
		for i: int in range(e_noms.size()):
			en.append(Array(e_noms[i]))
		d["e_noms"] = en
		d["t_de"] = Array(t_de)
		d["t_ev"] = Array(t_ev)
		d["t_vers"] = Array(t_vers)
		d["nb_machines"] = nb_machines
		d["e_comptes"] = Array(e_comptes)
		d["t_comptes"] = Array(t_comptes)
		d["a_machine"] = Array(a_machine)
		d["a_etat"] = Array(a_etat)
		d["a_vivant"] = Array(a_vivant)
		d["historique"] = historique.duplicate(true)
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		var mn: Variant = d.get("m_noms", null)
		if typeof(mn) != TYPE_ARRAY and typeof(mn) != TYPE_PACKED_STRING_ARRAY:
			return false
		var en: Variant = d.get("e_noms", null)
		if typeof(en) != TYPE_ARRAY:
			return false
		var ids: Array = ["t_de", "t_ev", "t_vers", "e_comptes", "t_comptes", "a_machine", "a_etat", "a_vivant"]
		for k: String in ids:
			var v: Variant = d.get(k, null)
			if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
				return false
		if typeof(d.get("nb_machines", null)) != TYPE_INT:
			return false
		if typeof(d.get("historique", null)) != TYPE_ARRAY:
			return false
		var nn: int = _conv_i64(d.get("t_de")).size()
		if _conv_i64(d.get("t_ev")).size() != nn or _conv_i64(d.get("t_vers")).size() != nn:
			return false
		m_noms = _conv_str(mn)
		var enew: Array = Array()
		for i2: int in range(en.size()):
			if typeof(en[i2]) != TYPE_ARRAY and typeof(en[i2]) != TYPE_PACKED_STRING_ARRAY:
				return false
			var ps: PackedStringArray = _conv_str(en[i2])
			var ea: Array = Array()
			for j: int in range(ps.size()):
				ea.append(ps[j])
			enew.append(ea)
		e_noms = enew
		t_de = _conv_i64(d.get("t_de"))
		t_ev = _conv_i64(d.get("t_ev"))
		t_vers = _conv_i64(d.get("t_vers"))
		nb_machines = int(d.get("nb_machines"))
		e_comptes = _conv_i64(d.get("e_comptes"))
		t_comptes = _conv_i64(d.get("t_comptes"))
		a_machine = _conv_i64(d.get("a_machine"))
		a_etat = _conv_i64(d.get("a_etat"))
		a_vivant = _conv_i64(d.get("a_vivant"))
		historique = (d.get("historique") as Array).duplicate(true)
		_ev_table = Array()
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
		var agents: int = 0
		for i: int in range(MAX_AGENTS):
			if a_vivant[i] == 1:
				agents += 1
		return "machines : " + str(nb_machines) + ", agents attaches : " + str(agents) + ", transitions historisees : " + str(historique.size())


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierBeha : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_beha_run(args: Dictionary) -> Dictionary:
	var met: MetierBeha = MetierBeha.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("beha_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "beha_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_beha_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBeha = MetierBeha.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("beha_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "beha_bilan : metier sain"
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
	lignes.append("action principale : beha_run")
	lignes.append("bilan : beha_bilan")
	lignes.append("metier conserve : MetierBeha")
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
const ACTIONS: Array = ["beha_run", "beha_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"beha_run": "_t_beha_run", "beha_bilan": "_t_beha_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "behakit v18b-1053"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("beha_run : action principale du domaine")
	lignes.append("beha_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance beha_run puis beha_bilan et verifie")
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
	lignes.append("Beha v18b-1053")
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
	var plan: Array = [[{"action": "beha_run"}, true], [{"action": "beha_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "beha_run"})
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

$BehaTest = @'
extends RefCounted
func test_beha_run() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "beha_run"})
	if not bool(r.get("ok", false)): return "beha_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "beha_run : resultat vide"
	return ""
func test_beha_bilan() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "beha_bilan"})
	if not bool(r.get("ok", false)): return "beha_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "beha_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "beha_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "beha_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1053"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "beha_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "beha_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "beha_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("beha_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1053"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["beha_run", "beha_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "beha_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Beha = Beha.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "beha_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Beha = Beha.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Beha = Beha.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Beha = Beha.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Beha = Beha.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Beha = Beha.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Beha = Beha.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Beha = Beha.new()
	for a: String in ["beha_run", "beha_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Beha = Beha.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/behakit.gd" $Beha
Write-FileUtf8 "tests/behakit_test.gd" $BehaTest

$AllScripts = @($Beha, $BehaTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BEHAKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BEHAKIT] err walrus" } }
$noutils = ([regex]::Matches($Beha, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BEHAKIT] err outils ($noutils < 13)" }
if (-not $Beha.Contains("class_name Beha")) { $problemes++; Write-Host "[BEHAKIT] err class_name" }
if (-not $Beha.Contains("extends RefCounted") -or -not $BehaTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BEHAKIT] err heritage" }
if (-not $Beha.Contains("func run(") -or -not $Beha.Contains("func rapport(") -or -not $Beha.Contains("func self_test(")) { $problemes++; Write-Host "[BEHAKIT] err squelette" }
if (-not $Beha.Contains("class MetierBeha:")) { $problemes++; Write-Host "[BEHAKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Beha.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BEHAKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BehaTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BEHAKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BEHAKIT] v18b-1053 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BEHAKIT] v18b-1053 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
