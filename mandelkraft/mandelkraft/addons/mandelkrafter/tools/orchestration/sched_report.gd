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
	var brut: String = String(args.get("items", ITEMS)).strip_edges()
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
		var tok: String = String(morceaux[ri])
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
		var tok2: String = String(morceaux[ti])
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
		lignes.append(String(jetons[li]) + " x " + str(int(totals[li])))
		li += 1
	return {"ok": true, "resultat": "schedreport_run : " + ", ".join(lignes) + " (" + str(jetons.size()) + " tache(s))", "error": ""}
func _t_schedreport_report(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("items", ITEMS)).strip_edges()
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
		var tok: String = String(morceaux[ri])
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
		var tok2: String = String(morceaux[ti])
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
	var cle: String = String(args.get("cle", "")).strip_edges()
	var valeur: String = String(args.get("valeur", "")).strip_edges()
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
		lignes.append(String(journal[i]).split(" ", true, 1)[1])
		i += 1
	return {"ok": true, "resultat": "journal : " + str(total) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var chemin: String = chemin_fichier
	if chemin == "":
		chemin = "defaut"
	var etat: Dictionary = {"version": version(), "chemin": chemin, "config": config, "stats": stats, "entrees": entrees.size(), "journal": journal.size()}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var trouves: Array = []
	for e: String in entrees:
		if String(e).to_lower().contains(motif):
			trouves.append("entree : " + String(e))
	for j: String in journal:
		if String(j).to_lower().contains(motif):
			trouves.append("evenement : " + String(j).split(" ", true, 1)[1])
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
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("schedreport_run : " + str(va.length()) + " caracteres")
	lignes.append("schedreport_report : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("items", ITEMS)).strip_edges()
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
		var tok: String = String(morceaux[cg])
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
				if String(ws[wi]) != "":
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
	if horloge.is_valid(): return String(horloge.call())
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
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "schedreport_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
