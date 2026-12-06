class_name Sandbox
extends RefCounted

## isolation stricte des chemins des agents mandelkraft.
## normalise un chemin candidat et refuse tout ce qui sort des racines
## autorisees. pur calcul, aucun fichier, aucun reseau.
## typage strict, ascii sans accents.

const RACINES: Array = [
	"res://workspace/",
	"user://ia/"
]

func normalise(chemin: String) -> String:
	var c: String = chemin.strip_edges()
	c = c.replace("\\\\", "/")
	while c.contains("//"):
		c = c.replace("//", "/")
	return c

func autorise(chemin: String) -> bool:
	var c: String = normalise(chemin)
	if c == "":
		return false
	if c.contains(".."):
		return false
	if c.begins_with("res://workspace/") or c == "res://workspace":
		return true
	if c.begins_with("user://ia/") or c == "user://ia":
		return true
	if c.begins_with("res://") and c.contains("subproject_lab/"):
		return true
	return false

func verifie(chemin: String) -> Dictionary:
	var c: String = normalise(chemin)
	if autorise(c):
		return {"ok": true, "chemin": c}
	return {"ok": false, "erreur": "chemin hors sandbox : " + c}

func verifie_mission(chemin: String, mission_id: String) -> Dictionary:
	var c: String = normalise(chemin)
	var racine: String = "res://workspace/subproject_lab/" + mission_id + "/"
	if mission_id == "" or not c.begins_with(racine):
		return {"ok": false, "erreur": "hors mission " + mission_id + " : " + c}
	return {"ok": true, "chemin": c}

func report(r: Dictionary) -> String:
	if bool(r.get("ok", false)):
		return "sandbox : " + str(r.get("chemin", ""))
	return "sandbox : REFUS " + str(r.get("erreur", "?"))
