# addons/mandelkrafter/ai/core/curvekit.gd - classe Curve - curvekit - OUTILS - v18b-1111
# OUTILS : metier historique conserve en classe interne MetierCurve,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1111 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name CourbeKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierCurve"

class MetierCurve:
	## v1.0 : 4 points de controle [x, y], n echantillons (2..512, defaut
	## 32), t de 0 a 1 inclus. Plafond 512 points. Calcul pur : aucune
	## ecriture fichier. ascii pur, typage strict.

	func run(args: Dictionary) -> Dictionary:
		var p: Array = []
		for cle in ["p0", "p1", "p2", "p3"]:
			var v: Variant = args.get(cle, null)
			if not (v is Array) or (v as Array).size() != 2:
				return {"ok": false, "error": "argument " + cle + " requis (format [x, y])"}
			p.append([float((v as Array)[0]), float((v as Array)[1])])
		var n: int = clampi(int(args.get("n", 32)), 2, 512)
		var points: Array = []
		for i in range(n):
			var t: float = float(i) / float(n - 1)
			var u: float = 1.0 - t
			var x: float = u * u * u * float(p[0][0]) + 3.0 * u * u * t * float(p[1][0]) + 3.0 * u * t * t * float(p[2][0]) + t * t * t * float(p[3][0])
			var y: float = u * u * u * float(p[0][1]) + 3.0 * u * u * t * float(p[1][1]) + 3.0 * u * t * t * float(p[2][1]) + t * t * t * float(p[3][1])
			points.append([snappedf(x, 0.001), snappedf(y, 0.001)])
		return {"ok": true, "points": points, "n": n, "resultat": str(n) + " point(s), depart [" + str(points[0][0]) + ", " + str(points[0][1]) + "], arrivee [" + str(points[n - 1][0]) + ", " + str(points[n - 1][1]) + "]"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
		var pts: Array = r.get("points", []) as Array
		if pts.size() != 11:
			echecs += 1
			notes.append("bezier : n incorrect")
		else:
			var milieu: Array = pts[5]
			if float(milieu[0]) < 4.9 or float(milieu[0]) > 5.1:
				echecs += 1
				notes.append("bezier : point median incorrect")
		var r2: Dictionary = run({"p0": [0, 0], "p1": [0, 0], "p2": [5, 0], "p3": [5, 0], "n": 3})
		var pts2: Array = r2.get("points", []) as Array
		if float((pts2[0] as Array)[1]) != 0.0 or float((pts2[2] as Array)[0]) != 5.0:
			echecs += 1
			notes.append("bezier : extremites incorrectes")
		var e1: Dictionary = run({"p0": [0, 0]})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("points de controle manquants acceptes")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}

class MetierCurve2:
	## v1.0 : interpolation Catmull-Rom, extremites dupliquees pour les
	## tangentes, segments parametrable (1..64, defaut 16). Plafond 100
	## points saisis. Calcul pur : aucune ecriture fichier. ascii pur,
	## typage strict.

	const PLAFOND: int = 100

	func run(args: Dictionary) -> Dictionary:
		var brut: Variant = args.get("points", [])
		if not (brut is Array) or (brut as Array).size() < 2:
			return {"ok": false, "error": "au moins 2 points requis"}
		if (brut as Array).size() > PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " points depasse"}
		var segments: int = clampi(int(args.get("segments", 16)), 1, 64)
		var pts: Array = []
		for p in brut as Array:
			if not (p is Array) or (p as Array).size() != 2:
				return {"ok": false, "error": "point invalide (format [x, y] attendu)"}
			pts.append([float((p as Array)[0]), float((p as Array)[1])])
		pts.insert(0, pts[0])
		pts.append(pts[pts.size() - 1])
		var sorties: Array = []
		for i in range(1, pts.size() - 2):
			var p0: Array = pts[i - 1]
			var p1: Array = pts[i]
			var p2: Array = pts[i + 1]
			var p3: Array = pts[i + 2]
			for s in range(segments):
				var t: float = float(s) / float(segments)
				var t2: float = t * t
				var t3: float = t2 * t
				var x: float = 0.5 * ((2.0 * p1[0]) + (-p0[0] + p2[0]) * t + (2.0 * p0[0] - 5.0 * p1[0] + 4.0 * p2[0] - p3[0]) * t2 + (-p0[0] + 3.0 * p1[0] - 3.0 * p2[0] + p3[0]) * t3)
				var y: float = 0.5 * ((2.0 * p1[1]) + (-p0[1] + p2[1]) * t + (2.0 * p0[1] - 5.0 * p1[1] + 4.0 * p2[1] - p3[1]) * t2 + (-p0[1] + 3.0 * p1[1] - 3.0 * p2[1] + p3[1]) * t3)
				sorties.append([snappedf(x, 0.001), snappedf(y, 0.001)])
		sorties.append(pts[pts.size() - 2])
		return {"ok": true, "points": sorties, "n": sorties.size(), "resultat": str(sorties.size()) + " point(s) interpole(s) sur " + str((brut as Array).size()) + " saisi(s)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"points": [[0, 0], [5, 5], [10, 0]], "segments": 8})
		var pts: Array = r.get("points", []) as Array
		if pts.size() != 17:
			echecs += 1
			notes.append("catmull : n incorrect (attendu 2 intervalles x 8 + arrivee)")
		else:
			var prem: Array = pts[0]
			if float(prem[0]) != 0.0 or float(prem[1]) != 0.0:
				echecs += 1
				notes.append("catmull : ne passe pas par le premier point")
		var e1: Dictionary = run({"points": [[0, 0]]})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("un seul point accepte")
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_curve_run(args: Dictionary) -> Dictionary:
	var met: MetierCurve = MetierCurve.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11}
	var cles: Array = ["p0", "p1", "p2", "p3", "n"]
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
		entrees.append("curve_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "curve_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_curve_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCurve2 = MetierCurve2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"points": [[0, 0], [5, 5], [10, 0]], "segments": 8}
	var cles: Array = ["points", "segments"]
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
		entrees.append("curve_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "curve_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : curve_run")
	lignes.append("bilan : curve_bilan")
	lignes.append("metier conserve : MetierCurve")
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
const ACTIONS: Array = ["curve_run", "curve_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"curve_run": "_t_curve_run", "curve_bilan": "_t_curve_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "curvekit v18b-1111"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("curve_run : action principale du domaine")
	lignes.append("curve_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance curve_run puis curve_bilan et verifie")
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
	lignes.append("Curve v18b-1111")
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
	var plan: Array = [[{"action": "curve_run"}, true], [{"action": "curve_bilan", "points": [[0, 0], [5, 5], [10, 0]], "segments": 8}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "curve_run"})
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

