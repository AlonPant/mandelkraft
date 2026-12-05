# searchpanelkit - panneau de recherche : filtre instantane par sous-chaine insensible a la casse, resultats plafonnes, aucun index global requis.

# v6-66 lot 37 - UI V3 - RECHERCHE

class_name SearchPanel

extends RefCounted



const PLAFOND: int = 32

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_searchpanel_open(args: Dictionary) -> Dictionary:

	var requete: String = str(args.get("requete", "")).strip_edges().to_lower()

	var resultats: String = str(args.get("resultats", "")).strip_edges()

	if requete == "" or resultats == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "requete et resultats requis (resultats separes par des virgules)"}

	var retenus: Array = []

	for r: String in resultats.split(","):

		var rr: String = r.strip_edges()

		if rr == "":

			continue

		if rr.to_lower().contains(requete):

			retenus.append(rr)

	if retenus.is_empty():

		return {"ok": true, "resultat": "aucun resultat pour : " + requete, "error": ""}

	if retenus.size() > 20:

		retenus = retenus.slice(0, 20)

	var lignes: Array = []

	var i: int = 0

	while i < retenus.size():

		lignes.append(str(i + 1) + ". " + str(retenus[i]))

		i += 1

	return {"ok": true, "resultat": str(retenus.size()) + " resultat(s) :" + char(10) + char(10).join(lignes), "error": ""}



func version() -> String:

	return "searchpanelkit v6-66"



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

	return "outils : " + ", ".join(["searchpanel_open", "aide", "reset"])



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

		"searchpanel_open":

			return _t_searchpanel_open(args)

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

	return "SearchPanel v6-66 lot 37 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
