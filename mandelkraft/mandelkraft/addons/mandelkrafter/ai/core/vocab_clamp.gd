# vocabclampkit - vocabulaire ferme : verdicts limites a une liste canonique, synonymes plies, valeur hors liste refusee explicitement, aucune interpretation libre.

# v6-66 lot 34 - IA V4 PETITS MODELES - VOCABULAIRE

class_name VocabClamp

extends RefCounted



const PLAFOND: int = 16

const VERDICTS: Array = ["oui", "non", "ne_sait_pas"]

const SYNONYMES: Dictionary = {"ok": "oui", "yes": "oui", "no": "non", "ko": "non"}

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_vocabclamp_map(args: Dictionary) -> Dictionary:

	var valeur: String = str(args.get("valeur", "")).strip_edges().to_lower()

	var contexte: String = str(args.get("contexte", "verdict")).strip_edges()

	if valeur == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "valeur requise"}

	if SYNONYMES.has(valeur):

		valeur = str(SYNONYMES[valeur])

	if not VERDICTS.has(valeur):

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "hors liste fermee : " + valeur + " (valeurs : " + ", ".join(VERDICTS) + ")"}

	return {"ok": true, "resultat": "valeur canonique (" + contexte + ") : " + valeur, "error": ""}



func _t_vocabclamp_check(args: Dictionary) -> Dictionary:

	var valeur: String = str(args.get("valeur", "")).strip_edges().to_lower()

	if valeur == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "valeur requise"}

	if VERDICTS.has(valeur):

		return {"ok": true, "resultat": "conforme : " + valeur, "error": ""}

	return {"ok": true, "resultat": "hors liste : " + valeur + " (rejet explicite)", "error": ""}



func version() -> String:

	return "vocabclampkit v6-66"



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

	return "outils : " + ", ".join(["vocabclamp_map", "vocabclamp_check", "aide", "reset"])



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

		"vocabclamp_map":

			return _t_vocabclamp_map(args)

		"vocabclamp_check":

			return _t_vocabclamp_check(args)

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

	return "VocabClamp v6-66 lot 34 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
