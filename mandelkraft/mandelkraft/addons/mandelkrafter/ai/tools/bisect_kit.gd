# bisectkit - bisection d instantanes : resultats ordonnes ok/echec, dichotomie, instantane fautif, lecture seule.

# v6-66 lot 39 - TESTS V4 - BISECTION

class_name BisectKit

extends RefCounted



const PLAFOND: int = 64

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_bisect_run(args: Dictionary) -> Dictionary:

	var inst: String = str(args.get("instantanes", "")).strip_edges()

	var res: String = str(args.get("resultats", "")).strip_edges()

	if inst == "" or res == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "instantanes et resultats requis (virgules)"}

	var noms: Array = []

	for s: String in inst.split(","):

		var ss: String = s.strip_edges()

		if ss != "":

			noms.append(ss)

	var res_arr: Array = []

	for r: String in res.split(","):

		var rr: String = r.strip_edges()

		if rr != "":

			res_arr.append(rr)

	if noms.size() != res_arr.size() or noms.is_empty() or noms.size() > PLAFOND:

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "listes de meme taille (1 a " + str(PLAFOND) + ")"}

	var debut: int = 0

	var fin: int = noms.size() - 1

	var pas: int = 0

	while debut < fin and pas < 16:

		var milieu: int = (debut + fin) / 2

		if str(res_arr[milieu]) == "ok":

			debut = milieu + 1

		else:

			fin = milieu

		pas += 1

	return {"ok": true, "resultat": "instantane fautif : " + str(noms[fin]) + " (" + str(pas) + " pas de dichotomie)", "error": ""}



func version() -> String:

	return "bisectkit v6-66"



func capacites() -> String:

	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0))) + " - taux : " + str(taux_refus()) + "%"



func taux_refus() -> int:

	return int(float(int(stats.get("refus", 0))) * 100.0 / float(int(stats.get("runs", 0)))) if int(stats.get("runs", 0)) > 0 else 0



func formate_liste(texte: String, format: String) -> String:

	var morceaux: PackedStringArray = texte.split(char(10))

	var sortie: PackedStringArray = PackedStringArray()

	var idx: int = 0

	for m: String in morceaux:

		idx = idx + 1

		if format == "puce":

			sortie.append("- " + m)

		elif format == "json":

			sortie.append(m)

		else:

			sortie.append(str(idx) + ". " + m)

	if format == "json":

		return JSON.stringify(sortie)

	return char(10).join(sortie)





func aide() -> String:

	return "outils : " + ", ".join(["bisect_run", "aide", "reset"])



func reset_etat() -> String:

	config.clear()

	entrees.clear()

	if has_method("_sauver"):

		_sauver()

	return "etat reinitialise"



func run(tool_name: String, args: Dictionary) -> Dictionary:

	stats["runs"] = int(stats["runs"]) + 1

	return _dispatch(tool_name, args)



func _dispatch(tool_name: String, args: Dictionary) -> Dictionary:

	match tool_name:

		"bisect_run":

			return _t_bisect_run(args)

		"version":

			return {"ok": true, "resultat": version(), "error": ""}



		"formats":

			return {"ok": true, "resultat": formate_liste(str(args.get("texte", "")), str(args.get("format", "num"))), "error": ""}



		"capacites":

			return {"ok": true, "resultat": capacites(), "error": ""}



		"aide":

			return {"ok": true, "resultat": aide(), "error": ""}

		"reset":

			return {"ok": true, "resultat": reset_etat(), "error": ""}

		_:

			stats["refus"] = int(stats["refus"]) + 1

			return {"ok": false, "resultat": "", "error": "outil inconnu : " + tool_name}



func _liste_texte() -> String:

	if entrees.is_empty():

		return "liste vide"

	var lignes: Array = []

	var i: int = 1

	for e: Dictionary in entrees:

		lignes.append(str(i) + ". " + JSON.stringify(e))

		i += 1

	return char(10).join(lignes)



func rapport() -> String:

	return "BisectKit v6-66 lot 39 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



func detail_rapport() -> String:

	return "entrees : " + str(entrees.size()) + ", cles config : " + str(config.size())



func _sauver() -> bool:
	return true

func self_test() -> String:

	var r1: Dictionary = run("outil_inexistant", {})

	if bool(r1.get("ok", true)):

		return "echec : outil inconnu accepte"

	return ""



func _horodatage() -> String:

	if horloge.is_valid():

		return str(horloge.call())

	return Time.get_datetime_string_from_system(false, true)
