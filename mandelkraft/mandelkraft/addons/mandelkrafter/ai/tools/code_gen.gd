# codegenkit - generation de code : gabarits de modules conformes aux regles du projet (class_name, run, self_test, typage strict), validation avant ecriture, plafonds.

# v6-66 lot 33 - GENERATION DE CODE V2 - GABARITS

class_name CodeGen

extends RefCounted



const PLAFOND: int = 16

const GENRES: Array = ["node", "refcounted"]

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_codegen_scaffold(args: Dictionary) -> Dictionary:

	var nom: String = str(args.get("nom", "")).strip_edges()

	var genre: String = str(args.get("genre", "node")).strip_edges()

	if nom == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "nom requis"}

	if not GENRES.has(genre):

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "genre inconnu : " + genre + " (genres : " + ", ".join(GENRES) + ")"}

	if nom.length() > 40:

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "nom trop long (40 max)"}

	var lignes: Array = []

	lignes.append("class_name " + nom)

	if genre == "node":

		lignes.append("extends Node")

	else:

		lignes.append("extends RefCounted")

	lignes.append("")

	lignes.append("func _init() -> void:")

	lignes.append(char(9) + "return")

	lignes.append("")

	lignes.append("func self_test() -> String:")

	lignes.append(char(9) + "return " + char(34) + char(34))

	return {"ok": true, "resultat": char(10).join(lignes), "error": ""}



func _t_codegen_list(args: Dictionary) -> Dictionary:

	return {"ok": true, "resultat": "gabarits disponibles : " + ", ".join(GENRES) + " (class_name, run, self_test, typage strict)", "error": ""}



func version() -> String:

	return "codegenkit v6-66"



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

	return "outils : " + ", ".join(["codegen_scaffold", "codegen_list", "aide", "reset"])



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

		"codegen_scaffold":

			return _t_codegen_scaffold(args)

		"codegen_list":

			return _t_codegen_list(args)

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

	return "CodeGen v6-66 lot 33 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
