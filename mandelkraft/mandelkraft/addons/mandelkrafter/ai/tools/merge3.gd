# merge3kit - fusion a trois voies : base, notre version, leur version, conflits proposes ligne a ligne, jamais de fusion silencieuse, plafonds.

# v6-66 lot 33 - GENERATION DE CODE V2 - FUSION

class_name Merge3

extends RefCounted



const PLAFOND: int = 64

var config: Dictionary = {}

var entrees: Array = []

var stats: Dictionary = {"runs": 0, "refus": 0}



var horloge: Callable = Callable()

func _t_merge3_run(args: Dictionary) -> Dictionary:

	var base: String = str(args.get("base", ""))

	var notre: String = str(args.get("notre", ""))

	var leur: String = str(args.get("leur", ""))

	if base.strip_edges() == "" or notre.strip_edges() == "" or leur.strip_edges() == "":

		stats["refus"] = int(stats["refus"]) + 1

		return {"ok": false, "resultat": "", "error": "base, notre et leur requis (lignes separees par des virgules)"}

	var lb: PackedStringArray = base.split(",")

	var ln: PackedStringArray = notre.split(",")

	var ll: PackedStringArray = leur.split(",")

	var n: int = maxi(lb.size(), maxi(ln.size(), ll.size()))

	var sorties: Array = []

	var conflits: int = 0

	for i: int in n:

		var b: String = lb[i] if i < lb.size() else ""

		var a: String = ln[i] if i < ln.size() else ""

		var c: String = ll[i] if i < ll.size() else ""

		if a == c:

			sorties.append(a)

		elif b == a:

			sorties.append(c)

		elif b == c:

			sorties.append(a)

		else:

			conflits += 1

			sorties.append("<<conflit>> nous : " + a + " / eux : " + c)

	var verdict: String = "fusion propre (" + str(n) + " lignes)"

	if conflits > 0:

		verdict = str(conflits) + " conflit(s) propose(s) ligne a ligne"

	return {"ok": true, "resultat": verdict + char(10) + char(10).join(sorties), "error": ""}



func version() -> String:

	return "merge3kit v6-66"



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

	return "outils : " + ", ".join(["merge3_run", "aide", "reset"])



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

		"merge3_run":

			return _t_merge3_run(args)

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

	return "Merge3 v6-66 lot 33 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))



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
