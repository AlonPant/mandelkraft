class_name TableJsonPath
extends RefCounted
## TableJsonPath : lecture pointee d une structure JSON en memoire. le chemin
## "missions.0.nom" descend dans les Dictionary par cle et dans les Array
## par index numerique. plafonds stricts (12 segments, 32 caracteres par
## segment). parse lit un fichier JSON (absent ou corrompu = echec explique).
## typage strict, ascii sans accents, tabs. aucun reseau.

const MAX_SEGMENTS: int = 12
const MAX_SEGMENT: int = 32

var last_report: Dictionary = {}

func _segments(chemin: String) -> Dictionary:
	if chemin.strip_edges() == "":
		return {"ok": false, "segments": [], "error": "chemin vide"}
	var morceaux: PackedStringArray = chemin.split(".")
	if morceaux.size() > MAX_SEGMENTS:
		return {"ok": false, "segments": [], "error": "trop de segments (max 12)"}
	for m: String in morceaux:
		if m == "" or m.length() > MAX_SEGMENT:
			return {"ok": false, "segments": [], "error": "segment vide ou trop long"}
	return {"ok": true, "segments": Array(morceaux), "error": ""}

func get_valeur(data: Variant, chemin: String) -> Dictionary:
	var s: Dictionary = _segments(chemin)
	if not bool(s.get("ok", false)):
		return {"ok": false, "valeur": null, "error": str(s.get("error", ""))}
	var courant: Variant = data
	for seg: String in s.get("segments", []):
		var t: int = typeof(courant)
		if t == TYPE_DICTIONARY:
			if not (courant as Dictionary).has(seg):
				return {"ok": false, "valeur": null, "error": "cle absente : " + seg}
			courant = (courant as Dictionary).get(seg)
		elif t == TYPE_ARRAY:
			if not seg.is_valid_int():
				return {"ok": false, "valeur": null, "error": "index non numerique : " + seg}
			var idx: int = int(seg)
			if idx < 0 or idx >= (courant as Array).size():
				return {"ok": false, "valeur": null, "error": "index hors bornes : " + seg}
			courant = (courant as Array)[idx]
		else:
			return {"ok": false, "valeur": null, "error": "le chemin sort de la structure a : " + seg}
	return {"ok": true, "valeur": courant, "error": ""}

func has(data: Variant, chemin: String) -> bool:
	return bool(get_valeur(data, chemin).get("ok", false))

func parse(fichier: String) -> Dictionary:
	if not FileAccess.file_exists(fichier):
		return {"ok": false, "data": null, "error": "fichier absent : " + fichier}
	var f: FileAccess = FileAccess.open(fichier, FileAccess.READ)
	if f == null:
		return {"ok": false, "data": null, "error": "ouverture impossible : " + fichier}
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) == TYPE_NIL:
		return {"ok": false, "data": null, "error": "json invalide : " + fichier}
	return {"ok": true, "data": data, "error": ""}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "json : ERREUR : " + str(r.get("error", ""))
	return "json : " + JSON.stringify(r.get("valeur"), "  ")
