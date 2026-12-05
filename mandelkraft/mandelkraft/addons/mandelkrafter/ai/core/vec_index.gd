class_name VectorIndex
extends RefCounted

## index vectoriel 100 pour cent local : hachage de signature (hashing
## trick) sur 256 dimensions, vecteurs creux en Dictionary, similarite
## cosinus. aucun reseau, aucun modele externe : chaque token est hache
## dans une dimension (String.hash deterministe, index persistant d une
## session a l autre). persistance user://ia/vec_index.json, plafonds
## stricts (2000 documents, extraits tronques).

const DIMS: int = 256
const MAX_DOCS: int = 2000
const VEC_PATH: String = "user://ia/vec_index.json"
const EXTRAIT_LEN: int = 140

var _vecs: Dictionary = {}
var _texts: Dictionary = {}

# =====================================================================
# api publique
# =====================================================================

func vectorize(texte: String) -> Dictionary:
	## vecteur creux : chaque token hache dans une dimension, poids =
	## frequence. methode pure, testable sans disque.
	var out: Dictionary = {}
	var re: RegEx = RegEx.new()
	if re.compile("[a-z0-9_]+") != OK:
		return out
	for m in re.search_all(texte.to_lower()):
		var tok: String = m.get_string(0)
		var dim: int = absi(tok.hash()) % DIMS
		out[dim] = float(out.get(dim, 0.0)) + 1.0
	return out

func add(id: String, texte: String) -> Dictionary:
	## ajoute ou remplace un document. renvoie {ok, error}.
	var i: String = id.strip_edges()
	var t: String = texte.strip_edges()
	if i == "" or t == "":
		return {"ok": false, "error": "identifiant ou texte vide"}
	if not _vecs.has(i) and _vecs.size() >= MAX_DOCS:
		return {"ok": false, "error": "plafond de documents atteint (" + str(MAX_DOCS) + ")"}
	_vecs[i] = vectorize(t)
	_texts[i] = t.substr(0, 400)
	return {"ok": true, "error": ""}

func remove(id: String) -> bool:
	## retire un document ; false si l identifiant est inconnu.
	if not _vecs.has(id):
		return false
	_vecs.erase(id)
	_texts.erase(id)
	return true

func has_doc(id: String) -> bool:
	## true si l identifiant est indexe.
	return _vecs.has(id)

func count() -> int:
	## nombre de documents indexes.
	return _vecs.size()

func search(texte: String, limite: int = 5) -> Array:
	## recherche par similarite cosinus decroissante :
	## [{id, score, extrait}].
	var q: Dictionary = vectorize(texte)
	if q.is_empty() or _vecs.is_empty():
		return []
	var keep: int = clampi(limite, 1, 20)
	var hits: Array = []
	for id in _vecs.keys():
		var v: Dictionary = _vecs[id]
		var s: float = cosinus(q, v)
		if s > 0.0:
			hits.append({"id": str(id), "score": snappedf(s, 0.001), "extrait": str(_texts[id]).substr(0, EXTRAIT_LEN)})
	hits.sort_custom(_desc_score)
	if hits.size() > keep:
		hits = hits.slice(0, keep)
	return hits

func save() -> Dictionary:
	## persiste l index (user://ia/vec_index.json). renvoie {ok, error}.
	var doc: Dictionary = {}
	for id in _vecs.keys():
		var v: Dictionary = _vecs[id]
		var pairs: Array = []
		for d in v.keys():
			pairs.append([int(d), float(v[d])])
		doc[str(id)] = {"texte": str(_texts[id]), "vec": pairs}
	var f: FileAccess = FileAccess.open(VEC_PATH, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + str(FileAccess.get_open_error())}
	f.store_string(JSON.stringify(doc))
	f.close()
	return {"ok": true, "error": ""}

func load_index() -> Dictionary:
	## recharge l index sauvegarde ; validation stricte (typeof avant tout
	## cast, piege connu des structures mal formees). renvoie {ok, count}.
	_vecs = {}
	_texts = {}
	if not FileAccess.file_exists(VEC_PATH):
		return {"ok": false, "count": 0, "error": "aucun index sauvegarde"}
	var txt: String = FileAccess.get_file_as_string(VEC_PATH)
	if txt.strip_edges() == "":
		return {"ok": false, "count": 0, "error": "fichier vide"}
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return {"ok": false, "count": 0, "error": "structure json invalide"}
	var doc: Dictionary = parsed
	for id in doc.keys():
		var e: Dictionary = doc[id]
		var pairs: Variant = e.get("vec", [])
		if not (pairs is Array):
			continue
		var v: Dictionary = {}
		for pr in (pairs as Array):
			if not (pr is Array):
				continue
			var pair: Array = pr
			if pair.size() == 2:
				v[int(pair[0])] = float(pair[1])
		_vecs[str(id)] = v
		_texts[str(id)] = str(e.get("texte", ""))
	return {"ok": true, "count": _vecs.size(), "error": ""}

# =====================================================================
# interne
# =====================================================================

func cosinus(a: Dictionary, b: Dictionary) -> float:
	## cosinus de deux vecteurs creux (0 si norme nulle). methode pure.
	var dot: float = 0.0
	var na: float = 0.0
	var nb: float = 0.0
	for d in a.keys():
		var wa: float = float(a[d])
		na += wa * wa
		if b.has(d):
			dot += wa * float(b[d])
	for d in b.keys():
		var wb: float = float(b[d])
		nb += wb * wb
	if na <= 0.0 or nb <= 0.0:
		return 0.0
	return dot / sqrt(na * nb)

func _desc_score(a: Variant, b: Variant) -> bool:
	return float((a as Dictionary)["score"]) > float((b as Dictionary)["score"])
