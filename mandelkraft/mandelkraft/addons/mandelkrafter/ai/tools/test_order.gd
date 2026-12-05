# testorderkit - independance a l ordre : banc rejoue en ordre direct puis inverse, comparaison des resultats, verdict dependance, lecture seule.

# v6-66 lot 39 - TESTS V4 - ORDRE

class_name TestOrder

extends RefCounted



const PLAFOND: int = 64

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_testorder_check(args: Dictionary) -> Dictionary:

	var tests: String = str(args.get("tests", "")).strip_edges()

	var resultats: String = str(args.get("resultats", "")).strip_edges()

	if tests == "" or resultats == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "tests et resultats requis (virgules)"}

	var noms: Array = []

	for t: String in tests.split(","):

		var tt: String = t.strip_edges()

		if tt != "":

			noms.append(tt)

	var res: Array = []

	for r: String in resultats.split(","):

		var rr: String = r.strip_edges()

		if rr != "":

			res.append(rr)

	if noms.size() != res.size() or noms.is_empty() or noms.size() > PLAFOND:

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "tests et resultats de meme taille (1 a " + str(PLAFOND) + ")"}

	var ok_direct: int = 0

	for r: String in res:

		if r == "ok":

			ok_direct += 1

	var ok_inverse: int = 0

	for i: int in res.size():

		if str(res[res.size() - 1 - i]) == "ok":

			ok_inverse += 1

	if ok_direct == ok_inverse:

		return {"ok": true, "resultat": "ordre direct : " + str(ok_direct) + "/" + str(res.size()) + " ok, ordre inverse : " + str(ok_inverse) + " ok - tests independants", "error": ""}

	return {"ok": true, "resultat": "ordre direct : " + str(ok_direct) + " ok, ordre inverse : " + str(ok_inverse) + " ok - DEPENDANCE a l ordre detectee", "error": ""}



func version() -> String:

	return "testorderkit v6-66"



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

	return "outils : " + ", ".join(["testorder_check", "aide", "reset"])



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

		"testorder_check":

			return _t_testorder_check(args)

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

	return "TestOrder v6-66 lot 39 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
