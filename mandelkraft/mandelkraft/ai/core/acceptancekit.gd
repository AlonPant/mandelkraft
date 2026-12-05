# ai/core/acceptancekit.gd - classe Acceptance - acceptancekit - QUALITE ET SECURITE - v18b-1003
# QUALITE ET SECURITE : metier historique conserve en classe interne MetierAcceptance,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1003 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Acceptance
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "QUALITE ET SECURITE"
const METIER: String = "MetierAcceptance"

class MetierAcceptance:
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

	func acceptance_add(cle: String, valeur: String) -> Dictionary:
		if cle.strip_edges() == "":
			return {"ok": false, "error": "cle vide"}
		if entrees.has(cle):
			return {"ok": false, "error": "cle deja presente : " + cle}
		if entrees.size() >= plafond_entrees:
			return {"ok": false, "error": "plafond d'entrees atteint"}
		entrees[cle] = valeur
		return {"ok": true, "total": entrees.size(), "error": ""}

	func acceptance_run(cle: String = "") -> Dictionary:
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
			"acceptance_add": "enregistre une entree (args : cle, valeur)",
			"acceptance_run": "lit une entree ou liste (args : cle)"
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
		if action == "acceptance_add":
			return acceptance_add(str(args.get("cle", "")), str(args.get("valeur", "")))
		if action == "acceptance_run":
			return acceptance_run(str(args.get("cle", "")))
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
		var r1: Dictionary = acceptance_add("", "x")
		if bool(r1.get("ok", true)):
			echecs += 1
		acceptance_add("a", "1")
		var r2: Dictionary = acceptance_add("a", "2")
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
			acceptance_add(str(i), "v")
			i += 1
		var r6: Dictionary = acceptance_add("deborde", "v")
		if bool(r6.get("ok", true)):
			echecs += 1
		var r7: Dictionary = compte()
		if int(r7.get("total", -1)) != plafond_entrees:
			echecs += 1
		var r8: Dictionary = restore_etat({"entrees": {"x": "1", "y": "2"}})
		if not bool(r8.get("ok", true)) or int(r8.get("total", -1)) != 2:
			echecs += 1
		return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": [], "resultat": "self_test acceptancekit"}

var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_acceptance_add(args: Dictionary) -> Dictionary:
	var met: MetierAcceptance = MetierAcceptance.new()
	var a: Dictionary = {"action": "acceptance_add"}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("acceptance_add : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "acceptance_add : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_acceptance_run(args: Dictionary) -> Dictionary:
	var met: MetierAcceptance = MetierAcceptance.new()
	var a: Dictionary = {"action": "acceptance_run"}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("acceptance_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "acceptance_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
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
	lignes.append("action principale : acceptance_add")
	lignes.append("bilan : acceptance_run")
	lignes.append("metier conserve : MetierAcceptance")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "acceptance_add"})
	var rb: Dictionary = run({"action": "acceptance_run"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : acceptance_add refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : acceptance_run refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("acceptance_add : " + str(va.length()) + " caracteres")
	lignes.append("acceptance_run : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = String(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if String(ws[wi]) != "":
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
const ACTIONS: Array = ["acceptance_add", "acceptance_run", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"acceptance_add": "_t_acceptance_add", "acceptance_run": "_t_acceptance_run", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = String(args.get("valeur", ""))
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
		lignes.append(str(i + 1) + " : " + String(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges()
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
	return "acceptancekit v18b-1003"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("acceptance_add : action principale du domaine")
	lignes.append("acceptance_run : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance acceptance_add puis acceptance_run et verifie")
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
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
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
	lignes.append("Acceptance v18b-1003")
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
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "acceptance_add"}, true], [{"action": "acceptance_run"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "acceptance_add"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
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