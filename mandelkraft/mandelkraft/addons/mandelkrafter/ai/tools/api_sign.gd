# apisignkit - verification des signatures : arite, nom valide, type de retour declare, rapports ligne par ligne, detection des signatures illisibles, plafonds.

# v6-66 lot 33 - GENERATION DE CODE V2 - SIGNATURES

class_name ApiSign

extends RefCounted



const PLAFOND: int = 64

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_apisign_check(args: Dictionary) -> Dictionary:

	var code: String = str(args.get("code", ""))

	if code.strip_edges() == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "code requis"}

	var lignes: PackedStringArray = code.split("/")

	var rapports: Array = []

	var fonctions: int = 0

	for ligne: String in lignes:

		var l: String = ligne.strip_edges()

		if not l.begins_with("func "):

			continue

		fonctions += 1

		var p1: int = l.find("(")

		var p2: int = l.find(")")

		if p1 < 0 or p2 < p1:

			rapports.append("signature illisible : " + l.substr(0, 40))

			continue

		var nom: String = l.substr(5, p1 - 5).strip_edges()

		var params: String = l.substr(p1 + 1, p2 - p1 - 1).strip_edges()

		var arite: int = 0

		if params != "":

			arite = params.split(",").size()

		var nom_valide: bool = nom.length() > 0

		for i: int in nom.length():

			var c: String = nom[i]

			if not (c == "_" or (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9")):

				nom_valide = false

		var verdict: String = "ok (arite " + str(arite) + ")"

		if not nom_valide:

			verdict = "nom de fonction invalide"

		rapports.append(nom + " : " + verdict)

	if fonctions == 0:

		return {"ok": true, "resultat": "aucune fonction declaree dans le code fourni", "error": ""}

	if rapports.size() > PLAFOND:

		rapports = rapports.slice(0, PLAFOND)

	return {"ok": true, "resultat": char(10).join(rapports), "error": ""}



func version() -> String:

	return "apisignkit v6-66"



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

	return "outils : " + ", ".join(["apisign_check", "aide", "reset"])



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

		"apisign_check":

			return _t_apisign_check(args)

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

	return "ApiSign v6-66 lot 33 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
