class_name SnipVault
extends RefCounted
## SnipVault : bibliotheque de fragments de code reutilisables, artefact
## de confiance partage entre l agent et l interface.
##  - fichier user://ia/snippets.json : {"snippets": [{"nom": "...",
##    "code": "...", "tags": ["a", "b"], "date": "..."}]} ;
##  - add(nom, code, tags) : enregistre ou met a jour un fragment (meme
##    nom = remplacement) ; get_snippet, list_all, search, remove ;
##  - un fichier absent ou corrompu retombe sur un coffre vide.
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

var vault_path: String = "user://ia/snippets.json"

func _load_vault() -> Array:
	var out: Array = []
	if not FileAccess.file_exists(vault_path):
		return out
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(vault_path)) != OK:
		return out
	var parsed: Variant = parser.data
	if not (parsed is Dictionary):
		return out
	var items: Variant = parsed.get("snippets", [])
	if not (items is Array):
		return out
	for it in items:
		if it is Dictionary and it.has("nom") and it.has("code"):
			var tags: Array = []
			var raw_tags: Variant = it.get("tags", [])
			if raw_tags is Array:
				for tg in raw_tags:
					tags.append(str(tg))
			out.append({"nom": str(it["nom"]), "code": str(it["code"]), "tags": tags, "date": str(it.get("date", ""))})
	return out

func _save_vault(items: Array) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var wf: FileAccess = FileAccess.open(vault_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture du coffre impossible : " + vault_path
		return out
	wf.store_string(JSON.stringify({"snippets": items}))
	wf.close()
	out["ok"] = true
	return out

func _parse_tags(tags: String) -> Array:
	var clean: Array = []
	for tg in tags.split(","):
		var t: String = str(tg).strip_edges().to_lower()
		if t != "" and not clean.has(t):
			clean.append(t)
	return clean

func add(nom: String, code: String, tags: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "remplace": false}
	var n: String = nom.strip_edges()
	if n == "":
		out["error"] = "nom de snippet vide"
		return out
	if code.strip_edges() == "":
		out["error"] = "code de snippet vide"
		return out
	var items: Array = _load_vault()
	var entry: Dictionary = {"nom": n, "code": code, "tags": _parse_tags(tags), "date": Time.get_datetime_string_from_system()}
	var replaced: bool = false
	var kept: Array = []
	for it in items:
		if str(it.get("nom", "")) == n:
			replaced = true
			kept.append(entry)
		else:
			kept.append(it)
	if not replaced:
		kept.append(entry)
	var res: Dictionary = _save_vault(kept)
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	out["remplace"] = replaced
	return out

func get_snippet(nom: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "snippet": {}}
	var n: String = nom.strip_edges()
	for it in _load_vault():
		if str(it.get("nom", "")) == n:
			out["ok"] = true
			out["snippet"] = it
			return out
	out["error"] = "snippet introuvable : " + n
	return out

func list_all() -> Dictionary:
	var items: Array = _load_vault()
	var resume: Array = []
	for it in items:
		var td: Dictionary = it
		resume.append({"nom": str(td.get("nom", "")), "tags": td.get("tags", []), "lignes": str(td.get("code", "")).split("\n").size()})
	return {"ok": true, "error": "", "snippets": resume}

func search(requete: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "resultats": []}
	var q: String = requete.strip_edges().to_lower()
	if q == "":
		out["error"] = "requete de recherche vide"
		return out
	var found: Array = []
	for it in _load_vault():
		var td: Dictionary = it
		if str(td.get("nom", "")).to_lower().contains(q):
			found.append(str(td.get("nom", "")))
			continue
		for tg in td.get("tags", []):
			if str(tg).to_lower().contains(q):
				found.append(str(td.get("nom", "")))
				break
	out["ok"] = true
	out["resultats"] = found
	return out

func remove(nom: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var n: String = nom.strip_edges()
	var kept: Array = []
	var removed: bool = false
	for it in _load_vault():
		if str(it.get("nom", "")) == n:
			removed = true
		else:
			kept.append(it)
	if not removed:
		out["error"] = "snippet introuvable : " + n
		return out
	var res: Dictionary = _save_vault(kept)
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	return out
