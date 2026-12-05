class_name TaskBoard
extends RefCounted
## TaskBoard : plan de taches persistant, artefact de confiance partage
## entre l agent et l interface.
##  - fichier user://ia/plan.json : {"objectif": "...", "date": "...",
##    "taches": [{"texte": "...", "fait": false}, ...]} ;
##  - set_plan(objectif, taches) : remplace le plan courant (decomposition
##    deposee par l architecte) ; add_task, set_done, remove_done ;
##  - summary() : "objectif - x/y tache(s)" pour la barre d etat ;
##  - un fichier absent ou corrompu retombe sur un plan vide (aucun
##    blocage du developpement).
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

var board_path: String = "user://ia/plan.json"

func _load_board() -> Dictionary:
	var out: Dictionary = {"objectif": "", "date": "", "taches": []}
	if not FileAccess.file_exists(board_path):
		return out
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(board_path)) != OK:
		return out
	var parsed: Variant = parser.data
	if parsed is Dictionary:
		var obj: Variant = parsed.get("objectif", "")
		if obj is String:
			out["objectif"] = str(obj)
		var tches: Variant = parsed.get("taches", [])
		if tches is Array:
			var clean: Array = []
			for t in tches:
				if t is Dictionary and t.has("texte"):
					clean.append({"texte": str(t["texte"]), "fait": bool(t.get("fait", false))})
			out["taches"] = clean
	return out

func _save_board(board: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var wf: FileAccess = FileAccess.open(board_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture du plan impossible : " + board_path
		return out
	wf.store_string(JSON.stringify(board))
	wf.close()
	out["ok"] = true
	return out

func set_plan(objectif: String, taches: Array) -> Dictionary:
	var clean: Array = []
	for t in taches:
		var txt: String = str(t).strip_edges()
		if txt != "":
			clean.append({"texte": txt, "fait": false})
	var board: Dictionary = {"objectif": objectif.strip_edges(), "date": Time.get_datetime_string_from_system(), "taches": clean}
	var res: Dictionary = _save_board(board)
	res["taches"] = clean.size()
	return res

func add_task(texte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "total": 0}
	var txt: String = texte.strip_edges()
	if txt == "":
		out["error"] = "texte de tache vide"
		return out
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	tches.append({"texte": txt, "fait": false})
	board["taches"] = tches
	var res: Dictionary = _save_board(board)
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	out["total"] = tches.size()
	return out

func set_done(index: int, fait: bool) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	if index < 1 or index > tches.size():
		out["error"] = "index hors limites (1-" + str(tches.size()) + ")"
		return out
	var entry: Dictionary = tches[index - 1]
	entry["fait"] = fait
	tches[index - 1] = entry
	board["taches"] = tches
	var res: Dictionary = _save_board(board)
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	return out

func remove_done() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "retirees": 0}
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	var kept: Array = []
	var retired: int = 0
	for t in tches:
		var td: Dictionary = t
		if bool(td.get("fait", false)):
			retired += 1
		else:
			kept.append(td)
	board["taches"] = kept
	var res: Dictionary = _save_board(board)
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	out["retirees"] = retired
	return out

func list_tasks() -> Dictionary:
	var board: Dictionary = _load_board()
	var out: Dictionary = {"ok": true, "error": "", "objectif": str(board["objectif"]), "taches": board["taches"]}
	return out

func summary() -> String:
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	var done: int = 0
	for t in tches:
		if bool(t.get("fait", false) if t is Dictionary else false):
			done += 1
	var obj: String = str(board["objectif"])
	if obj == "":
		obj = "(aucun objectif)"
	return obj + " - " + str(done) + "/" + str(tches.size()) + " tache(s)"
