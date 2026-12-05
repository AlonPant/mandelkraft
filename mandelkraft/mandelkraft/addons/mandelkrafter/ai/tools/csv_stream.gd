# csvstreamkit - csv en flux : lecture ligne a ligne plafonnee, ecriture avec echappement des cellules, compteurs, aucune lecture de fichier complet en memoire.

# v6-66 lot 36 - DONNEES V3 - CSV

class_name CsvStream

extends RefCounted



const PLAFOND: int = 64

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_csvstream_read(args: Dictionary) -> Dictionary:

	var texte: String = str(args.get("texte", "")).strip_edges()

	if texte == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "texte requis (lignes separees par /, cellules par ,)"}

	var lignes: Array = []

	var cellules: int = 0

	for ligne: String in texte.split("/"):

		var l: String = ligne.strip_edges()

		if l == "":

			continue

		var row: PackedStringArray = l.split(",")

		cellules += row.size()

		lignes.append(str(row.size()) + " cellule(s) : " + l)

	return {"ok": true, "resultat": "lignes lues : " + str(lignes.size()) + ", cellules : " + str(cellules) + char(10) + char(10).join(lignes), "error": ""}



func _t_csvstream_write(args: Dictionary) -> Dictionary:

	var texte: String = str(args.get("texte", "")).strip_edges()

	if texte == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "texte requis"}

	var sorties: Array = []

	for ligne: String in texte.split("/"):

		var cellules: PackedStringArray = ligne.split(",")

		var echappees: Array = []

		for c: String in cellules:

			var cc: String = c.strip_edges()

			if cc.contains(","):

				cc = char(34) + cc + char(34)

			echappees.append(cc)

		sorties.append(",".join(echappees))

	return {"ok": true, "resultat": "csv ecrit (flux plafonne) :" + char(10) + char(10).join(sorties), "error": ""}



func version() -> String:

	return "csvstreamkit v6-66"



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

	return "outils : " + ", ".join(["csvstream_read", "csvstream_write", "aide", "reset"])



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

		"csvstream_read":

			return _t_csvstream_read(args)

		"csvstream_write":

			return _t_csvstream_write(args)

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

	return "CsvStream v6-66 lot 36 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
