class_name SemanticIndex
extends RefCounted

## index semantique local leger : decoupage des scripts .gd par fonction,
## scoring sac-de-mots TF-IDF sans reseau ni modele externe, rafraichissement
## incrementiel par mtime. ascii pur, typage strict, plafonds RAM stricts.

const MAX_FILES: int = 2000
const MAX_CHUNKS: int = 4000
const MAX_DEPTH: int = 6
const MAX_CHUNK_LINES: int = 60
const DEFAULT_LIMIT: int = 5
const EXTRAIT_LEN: int = 140
const SKIP_DIRS: Array = [".godot", ".git"]

var _chunks: Array = []
var _df: Dictionary = {}
var _mtimes: Dictionary = {}
var _files_indexed: int = 0

# =====================================================================
# api publique
# =====================================================================

func index_dir(root_path: String = "res://", force: bool = false) -> Dictionary:
	## (re)indexe les .gd du projet. incrementiel par mtime sauf force.
	## renvoie {ok, fichiers, fragments, erreur}.
	var found: Dictionary = _collect_gd(root_path, 0)
	var files: PackedStringArray = found.get("files", PackedStringArray())
	if files.size() > MAX_FILES:
		files = files.slice(0, MAX_FILES)
	var changed: int = 0
	for fp in files:
		var path: String = str(fp)
		var mtime: int = FileAccess.get_modified_time(path)
		if not force and _mtimes.has(path) and int(_mtimes[path]) == mtime:
			continue
		_remove_file_chunks(path)
		var err: Dictionary = _index_file(path, mtime)
		if not bool(err.get("ok", false)):
			continue
		changed += 1
	_files_indexed = files.size()
	return {"ok": true, "fichiers": _files_indexed, "fragments": _chunks.size(), "modifies": changed, "erreur": ""}

func search(query: String, limit: int = DEFAULT_LIMIT) -> Array:
	## recherche par mots cles, score TF-IDF decroissant. renvoie un Array
	## de {"file", "func", "ligne", "score", "extrait"}.
	var terms: PackedStringArray = tokenize(query)
	if terms.is_empty() or _chunks.is_empty():
		return []
	var keep: int = clampi(limit, 1, 20)
	var n: float = float(_chunks.size())
	var scores: Array = []
	var idx: int = 0
	for c in _chunks:
		var cd: Dictionary = c
		var toks: Dictionary = cd["tokens"]
		var score: float = 0.0
		for t in terms:
			if toks.has(t):
				var tf: float = float(toks[t])
				var df: float = float(_df.get(t, 0))
				var idf: float = log(1.0 + n / (1.0 + df))
				score += tf * idf
		if score > 0.0:
			scores.append({"i": idx, "score": score})
		idx += 1
	scores.sort_custom(_desc_score)
	var out: Array = []
	for s in scores:
		if out.size() >= keep:
			break
		var sd: Dictionary = s
		var cd2: Dictionary = _chunks[int(sd["i"])]
		out.append({
			"file": str(cd2["file"]),
			"func": str(cd2["func"]),
			"ligne": int(cd2["ligne"]),
			"score": snappedf(float(sd["score"]), 0.01),
			"extrait": str(cd2["texte"]).substr(0, EXTRAIT_LEN).replace("\n", " ")
		})
	return out

func tokenize(texte: String) -> PackedStringArray:
	## mots en minuscules [a-z0-9_]+, doublons conserves (le tf compte).
	var re: RegEx = RegEx.new()
	if re.compile("[a-z0-9_]+") != OK:
		return PackedStringArray()
	var out: PackedStringArray = PackedStringArray()
	for m in re.search_all(texte.to_lower()):
		out.append(m.get_string(0))
	return out

func summary() -> String:
	## etat de l index : fichiers, fragments, termes distincts.
	return "index semantique : " + str(_files_indexed) + " fichier(s), " + str(_chunks.size()) + " fragment(s), " + str(_df.size()) + " terme(s) distinct(s)"

# =====================================================================
# decoupage et scoring
# =====================================================================

func _index_file(path: String, mtime: int) -> Dictionary:
	## decoupe un fichier : fragment d en-tete + un fragment par fonction.
	if _chunks.size() >= MAX_CHUNKS:
		return {"ok": false, "error": "plafond de fragments atteint"}
	var content: String = FileAccess.get_file_as_string(path)
	if content.strip_edges() == "":
		_mtimes[path] = mtime
		return {"ok": true, "error": ""}
	var lines: PackedStringArray = content.split("\n")
	var header: String = ""
	var hcount: int = 0
	var current_func: String = ""
	var buf: String = ""
	var start_line: int = 1
	for i in range(0, lines.size()):
		var l: String = lines[i]
		var stripped: String = l.strip_edges()
		var is_func: bool = stripped.begins_with("func ") or stripped.begins_with("static func ")
		if is_func:
			if buf != "":
				_add_chunk(path, current_func, start_line, buf)
			current_func = stripped.substr(0, 80)
			start_line = i + 1
			buf = l + "\n"
		elif current_func == "":
			if hcount < MAX_CHUNK_LINES:
				header += l + "\n"
				hcount += 1
		else:
			buf += l + "\n"
			if buf.length() > 4000:
				_add_chunk(path, current_func, start_line, buf)
				buf = ""
				start_line = i + 2
	if buf != "":
		_add_chunk(path, current_func, start_line, buf)
	if header != "":
		_add_chunk(path, "(en-tete)", 1, header)
	_mtimes[path] = mtime
	return {"ok": true, "error": ""}

func _add_chunk(path: String, func_name: String, ligne: int, texte: String) -> Dictionary:
	## ajoute un fragment et met a jour les frequences documentaires.
	if _chunks.size() >= MAX_CHUNKS:
		return {"ok": false, "error": "plafond de fragments atteint"}
	var toks: Dictionary = {}
	for t in tokenize(texte):
		toks[t] = int(toks.get(t, 0)) + 1
	for t in toks.keys():
		_df[t] = int(_df.get(t, 0)) + 1
	_chunks.append({"file": path, "func": func_name, "ligne": ligne, "texte": texte, "tokens": toks})
	return {"ok": true, "error": ""}

func _remove_file_chunks(path: String) -> void:
	## retire les fragments d un fichier (fichier modifie ou supprime)
	## et decremente les frequences documentaires.
	var kept: Array = []
	for c in _chunks:
		var cd: Dictionary = c
		if str(cd["file"]) == path:
			var toks: Dictionary = cd["tokens"]
			for t in toks.keys():
				var dfn: int = int(_df.get(t, 0)) - 1
				if dfn <= 0:
					_df.erase(t)
				else:
					_df[t] = dfn
		else:
			kept.append(c)
	_chunks = kept
	_mtimes.erase(path)

func _desc_score(a: Variant, b: Variant) -> bool:
	return float((a as Dictionary)["score"]) > float((b as Dictionary)["score"])

func _collect_gd(dir_path: String, depth: int) -> Dictionary:
	## collecte recursivement les .gd (hors .godot et .git, profondeur plafonnee).
	var out: Dictionary = {"files": PackedStringArray()}
	if depth > MAX_DEPTH:
		return out
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return out
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not fname.begins_with("."):
			var full: String = dir_path.path_join(fname)
			if dir.current_is_dir():
				if not SKIP_DIRS.has(fname):
					var sub: Dictionary = _collect_gd(full, depth + 1)
					var acc: PackedStringArray = out["files"]
					for f in (sub["files"] as PackedStringArray):
						acc.append(f)
					out["files"] = acc
			elif fname.ends_with(".gd"):
				var accf: PackedStringArray = out["files"]
				accf.append(full)
				out["files"] = accf
		fname = dir.get_next()
	dir.list_dir_end()
	return out
