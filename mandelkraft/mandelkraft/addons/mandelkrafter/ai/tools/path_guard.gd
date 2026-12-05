class_name PathGuard
extends RefCounted
## PathGuard : confinement des ecritures de l agent (correctif du motif
## d alerte GHSA-p5x8-v25q-qw69 du projet Godot AI : une ecriture confinee
## ne doit jamais sortir des racines autorisees, meme par remontee "..").
##  - normalize : antislash -> slash, double slashes reduites ;
##  - is_confined(chemin, racines) : aucune remontee hors racine ("..")
##    ET le chemin normalise commence par une des racines ;
##  - check_write(chemin, racines, protections) : refus hors racines et
##    refus des chemins proteges (.godot/, project.godot par defaut).
## typage strict, ascii.

const PROTECTED_DEFAULT: Array = [".godot/", "project.godot"]

func normalize(path: String) -> String:
	var p: String = path.strip_edges().replace("\\", "/")
	while p.contains("//"):
		p = p.replace("//", "/")
	return p

func is_confined(path: String, roots: PackedStringArray) -> bool:
	var p: String = normalize(path)
	if p == "":
		return false
	var parts: PackedStringArray = p.split("/", false)
	var depth: int = 0
	for part in parts:
		if part == "..":
			depth -= 1
		elif part != ".":
			depth += 1
		if depth < 0:
			return false
	var found: bool = false
	for r in roots:
		var root: String = normalize(str(r))
		if root != "" and p.begins_with(root):
			found = true
	return found

func check_write(path: String, roots: PackedStringArray, protected_parts: Array = PROTECTED_DEFAULT) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var p: String = normalize(path)
	if not is_confined(p, roots):
		out["error"] = "ecriture hors des racines autorisees : " + p
		return out
	for pr in protected_parts:
		if p.contains(str(pr)):
			out["error"] = "chemin protege : " + str(pr)
			return out
	out["ok"] = true
	return out
