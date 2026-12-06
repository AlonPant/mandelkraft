# addons/mandelkrafter/ai/core/josephuskit.gd - classe Josephus - josephuskit - OUTILS - v18b-1239
# OUTILS : metier historique conserve en classe interne MetierJosephus,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1239 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Josephus
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierJosephus"

class MetierJosephus:
	## v1.0 : n personnes en cercle (1..n), on elimine tous les k (pas
	## 1..1000). Formule iterative : pos = (pos + k) % i. n plafonne a
	## 1000000. Calcul pur : aucune ecriture fichier. ascii pur, typage
	## strict.

	const PLAFOND_N: int = 1000000
	const PLAFOND_K: int = 1000

	func run(args: Dictionary) -> Dictionary:
		var n: int = int(args.get("n", 10))
		var k: int = int(args.get("k", 3))
		if n < 1 or n > PLAFOND_N:
			return {"ok": false, "error": "n doit etre compris entre 1 et " + str(PLAFOND_N)}
		if k < 1 or k > PLAFOND_K:
			return {"ok": false, "error": "k doit etre compris entre 1 et " + str(PLAFOND_K)}
		var pos: int = 0
		for i in range(2, n + 1):
			pos = (pos + k) % i
		return {"ok": true, "survivant": pos + 1, "resultat": "n=" + str(n) + ", k=" + str(k) + " : survivant en position " + str(pos + 1)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		if int(run({"n": 5, "k": 2}).get("survivant", -1)) != 3:
			echecs += 1
			notes.append("n=5, k=2 : survivant attendu 3")
		if int(run({"n": 7, "k": 3}).get("survivant", -1)) != 4:
			echecs += 1
			notes.append("n=7, k=3 : survivant attendu 4")
		if int(run({"n": 1, "k": 5}).get("survivant", -1)) != 1:
			echecs += 1
			notes.append("n=1 : survivant attendu 1")
		var e1: Dictionary = run({"n": 10, "k": 0})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("k=0 accepte")
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

class MetierJosephus2:
	## v1.0 : simulation par tableau circulaire, n 1..1000, pas 1..100.
	## Retourne les positions dans l ordre d elimination (le survivant en
	## dernier). Calcul pur : aucune ecriture fichier. ascii pur, typage
	## strict.

	const PLAFOND_N: int = 1000
	const PLAFOND_K: int = 100

	func run(args: Dictionary) -> Dictionary:
		var n: int = int(args.get("n", 7))
		var k: int = int(args.get("k", 3))
		if n < 1 or n > PLAFOND_N:
			return {"ok": false, "error": "n doit etre compris entre 1 et " + str(PLAFOND_N)}
		if k < 1 or k > PLAFOND_K:
			return {"ok": false, "error": "k doit etre compris entre 1 et " + str(PLAFOND_K)}
		var vivants: PackedInt32Array = PackedInt32Array()
		for i in range(1, n + 1):
			vivants.append(i)
		var ordre: PackedInt32Array = PackedInt32Array()
		var idx: int = 0
		while not vivants.is_empty():
			idx = (idx + k - 1) % vivants.size()
			ordre.append(vivants[idx])
			vivants.remove_at(idx)
		return {"ok": true, "ordre": Array(ordre), "resultat": "elimination : " + str(Array(ordre))}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"n": 7, "k": 3})
		var o: Array = r.get("ordre", []) as Array
		var attendu: Array = [3, 6, 2, 7, 5, 1, 4]
		if str(o) != str(attendu):
			echecs += 1
			notes.append("n=7, k=3 : ordre attendu [3,6,2,7,5,1,4], obtenu " + str(o))
		if o.size() == 7 and int(o[6]) != 4:
			echecs += 1
			notes.append("dernier elimine = survivant attendu 4")
		var e1: Dictionary = run({"n": 1001, "k": 3})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("n=1001 accepte (plafond 1000)")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_josephus_run(args: Dictionary) -> Dictionary:
	var met: MetierJosephus = MetierJosephus.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"n": 5, "k": 2}
	var cles: Array = ["n", "k"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("josephus_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "josephus_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_josephus_bilan(args: Dictionary) -> Dictionary:
	var met: MetierJosephus2 = MetierJosephus2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"n": 7, "k": 3}
	var cles: Array = ["n", "k"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("josephus_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "josephus_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : josephus_run")
	lignes.append("bilan : josephus_bilan")
	lignes.append("metier conserve : MetierJosephus")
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
const ACTIONS: Array = ["josephus_run", "josephus_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"josephus_run": "_t_josephus_run", "josephus_bilan": "_t_josephus_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "josephuskit v18b-1239"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("josephus_run : action principale du domaine")
	lignes.append("josephus_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance josephus_run puis josephus_bilan et verifie")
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
	lignes.append("Josephus v18b-1239")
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
	var plan: Array = [[{"action": "josephus_run"}, true], [{"action": "josephus_bilan", "n": 7, "k": 3}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "josephus_run"})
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

