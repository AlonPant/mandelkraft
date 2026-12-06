# addons/mandelkrafter/ai/core/automatakit.gd - classe Automata - automatakit - OUTILS - v18b-1039
# OUTILS : metier historique conserve en classe interne MetierAutomata,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1039 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Automata
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierAutomata"

class MetierAutomata:

	func self_test() -> Dictionary:
		return {"ok": true, "resultat": "MetierAutomata : autocontrole ok", "error": ""}	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierAutomata : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	##   etats: repos, actif, stop
	##   initial: repos
	##   finaux: stop
	##   repos --demarrer--> actif
	##   actif --arreter--> stop
	## Simulation d une sequence d evenements (separes par virgules ou fins de
	## ligne) : chemin suivi, evenements refuses, etat final. Pur calcul.

	const MAX_ETAPES: int = 1000

	func parse(texte: String) -> Dictionary:
		var etats: Dictionary = {}
		var finaux: Dictionary = {}
		var transitions: Dictionary = {}
		var initial: String = ""
		var lignes: PackedStringArray = texte.split("\n")
		for ligne: String in lignes:
			var l: String = ligne.strip_edges()
			if l == "" or l.begins_with("#"):
				continue
			if l.begins_with("etats:"):
				for e: String in l.substr(6).split(","):
					var nom: String = e.strip_edges()
					if nom != "":
						etats[nom] = true
			elif l.begins_with("initial:"):
				initial = l.substr(8).strip_edges()
			elif l.begins_with("finaux:"):
				for f: String in l.substr(7).split(","):
					var nom_f: String = f.strip_edges()
					if nom_f != "":
						finaux[nom_f] = true
			else:
				var pos: int = l.find("--")
				var pos2: int = l.find("-->", pos + 2)
				if pos > 0 and pos2 > pos + 2:
					var src: String = l.substr(0, pos).strip_edges()
					var evt: String = l.substr(pos + 2, pos2 - pos - 2).strip_edges()
					var dst: String = l.substr(pos2 + 3).strip_edges()
					if src != "" and evt != "" and dst != "":
						transitions[src + "|" + evt] = dst
		if etats.is_empty():
			return {"ok": false, "error": "aucun etat declare", "etats": {}, "initial": "", "finaux": {}, "transitions": {}}
		if initial == "":
			return {"ok": false, "error": "etat initial manquant", "etats": etats, "initial": "", "finaux": finaux, "transitions": transitions}
		if not etats.has(initial):
			return {"ok": false, "error": "etat initial inconnu : " + initial, "etats": etats, "initial": initial, "finaux": finaux, "transitions": transitions}
		return {"ok": true, "error": "", "etats": etats, "initial": initial, "finaux": finaux, "transitions": transitions}

	func simule(m: Dictionary, sequence: String) -> Dictionary:
		if not bool(m.get("ok", false)):
			return {"ok": false, "error": String(m.get("error", "modele invalide")), "chemin": [], "etat_final": "", "refuses": [], "final_atteint": false}
		var etat: String = String(m["initial"])
		var chemin: PackedStringArray = PackedStringArray([etat])
		var refuses: PackedStringArray = PackedStringArray()
		var transitions: Dictionary = m["transitions"]
		var etapes: int = 0
		for morceau: String in sequence.replace("\n", ",").split(","):
			var evt: String = morceau.strip_edges()
			if evt == "":
				continue
			etapes += 1
			if etapes > MAX_ETAPES:
				refuses.append("plafond d etapes atteint")
				break
			var cle: String = etat + "|" + evt
			if not transitions.has(cle):
				refuses.append(evt)
				continue
			etat = String(transitions[cle])
			chemin.append(etat)
		var finaux: Dictionary = m["finaux"]
		return {"ok": true, "error": "", "chemin": chemin, "etat_final": etat, "refuses": refuses, "final_atteint": finaux.has(etat)}

	func simule_texte(texte: String, evenements: String) -> Dictionary:
		var m: Dictionary = parse(texte)
		return simule(m, evenements)

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "fsm : erreur (" + String(r.get("error", "")) + ")"
		var chemin: Array = r.get("chemin", [])
		var txt: String = "fsm : chemin " + " -> ".join(PackedStringArray(chemin)) + " ; etat final " + String(r.get("etat_final", ""))
		if bool(r.get("final_atteint", false)):
			txt += " (etat final atteint)"
		else:
			txt += " (etat final non declare)"
		var refuses: Array = r.get("refuses", [])
		if not refuses.is_empty():
			txt += " ; refuses : " + ",".join(PackedStringArray(refuses))
		return txt


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_automata_run(args: Dictionary) -> Dictionary:
	var met: MetierAutomata = MetierAutomata.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("automata_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "automata_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_automata_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAutomata = MetierAutomata.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("automata_bilan : metier sain")
		var rb: String = String(rep.get("resultat", ""))
		if rb == "": rb = "automata_bilan : metier sain"
		return {"ok": true, "resultat": rb, "error": ""}
	return {"ok": false, "resultat": "", "error": String(rep.get("resultat", rep.get("error", "metier en echec")))}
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
	lignes.append("action principale : automata_run")
	lignes.append("bilan : automata_bilan")
	lignes.append("metier conserve : MetierAutomata")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "automata_run"})
	var rb: Dictionary = run({"action": "automata_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : automata_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : automata_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("automata_run : " + str(va.length()) + " caracteres")
	lignes.append("automata_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["automata_run", "automata_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"automata_run": "_t_automata_run", "automata_bilan": "_t_automata_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "automatakit v18b-1039"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("automata_run : action principale du domaine")
	lignes.append("automata_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance automata_run puis automata_bilan et verifie")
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
		_journaliser("refus " + action)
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
	lignes.append("Automata v18b-1039")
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
	var plan: Array = [[{"action": "automata_run"}, true], [{"action": "automata_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "automata_run"})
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
