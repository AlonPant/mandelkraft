class_name LiveLog
extends RefCounted
## LiveLog : lecture des journaux de l IDE et du moteur pour l agent.
##  - tail(chemin, lignes) : extrait des N dernieres lignes d un journal,
##    tronque a MAX_CHARS (aucune reponse geante dans le contexte) ;
##  - read_sources(filtre_erreurs) : lit toutes les sources declarees,
##    optionnellement reduites aux seules lignes d erreur ;
##  - errors_of(texte) : fonction pure de filtrage (ERROR, ECHEC,
##    SCRIPT ERROR, Parse Error).
## les sources sont une variable surchargeable pour les tests.
## typage strict, ascii.

const MAX_LINES: int = 200
const MAX_CHARS: int = 12000

var sources: Dictionary = {
	"session": "res://../final_log.txt",
	"session_user": "user://final_log.txt",
	"projet": "res://../project_final_log.txt",
	"moteur": "user://logs/godot.log"
}

func tail(path: String, lines: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "text": ""}
	var p: String = path.strip_edges()
	if p == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(p):
		out["error"] = "journal introuvable : " + p
		return out
	var n: int = clampi(lines, 1, MAX_LINES)
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null:
		out["error"] = "lecture impossible : " + p
		return out
	var all: PackedStringArray = f.get_as_text().split("\n")
	f.close()
	var start: int = maxi(0, all.size() - n)
	var kept: PackedStringArray = PackedStringArray()
	var i: int = start
	while i < all.size():
		kept.append(all[i])
		i += 1
	var text: String = "\n".join(kept)
	if text.length() > MAX_CHARS:
		text = text.substr(text.length() - MAX_CHARS)
	out["ok"] = true
	out["text"] = text
	return out

func read_sources(filter_errors: bool) -> Dictionary:
	var out: Dictionary = {"ok": true, "error": "", "parts": {}}
	for key in sources.keys():
		var k: String = str(key)
		var path: String = str(sources[k])
		if not FileAccess.file_exists(path):
			continue
		var t: Dictionary = tail(path, MAX_LINES)
		if not bool(t.get("ok", false)):
			continue
		var text: String = str(t.get("text", ""))
		if filter_errors:
			text = errors_of(text)
			if text == "":
				continue
		(out["parts"] as Dictionary)[k] = text
	if (out["parts"] as Dictionary).is_empty():
		(out["parts"] as Dictionary)["info"] = "aucun journal disponible"
	return out

func errors_of(text: String) -> String:
	var kept: PackedStringArray = PackedStringArray()
	for line in text.split("\n"):
		var l: String = line
		if l.contains("ERROR") or l.contains("error") or l.contains("ECHEC") or l.contains("SCRIPT ERROR") or l.contains("Parse Error"):
			kept.append(l)
	return "\n".join(kept)
