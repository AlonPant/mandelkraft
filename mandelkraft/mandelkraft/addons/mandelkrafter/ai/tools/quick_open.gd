class_name QuickOpen
extends RefCounted

## Index des chemins du projet pour ouverture rapide par fragment de nom.
## Pur calcul et disque local : aucun reseau, aucune dependance.

const PLAFOND_CHEMINS: int = 4000
const PROFONDEUR_MAX: int = 8
const TOP: int = 20

var _index: Array = []

func _sous_sequence(aiguille: String, botte: String) -> bool:
	var pos: int = 0
	if aiguille == "":
		return false
	for c in botte:
		if pos < aiguille.length() and str(c) == str(aiguille[pos]):
			pos += 1
	return pos == aiguille.length()

func _score(fragment: String, chemin: String) -> int:
	var f: String = fragment.to_lower()
	var c: String = chemin.to_lower()
	var nom: String = c.get_file()
	var score: int = 0
	if nom.begins_with(f):
		score += 50
	if nom.contains(f):
		score += 25
	if c.contains(f):
		score += 10
	if _sous_sequence(f, nom):
		score += 5
	score -= c.length() / 10
	if score <= 0:
		return 0
	return score

func index_fichiers(chemins: Array) -> int:
	_index = []
	for c in chemins:
		if _index.size() >= PLAFOND_CHEMINS:
			break
		var chemin: String = str(c)
		if chemin != "":
			_index.append(chemin)
	return _index.size()

func index(dossier: String) -> Dictionary:
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "taille": 0}
	var chemins: Array = []
	_scan(dossier, chemins, 0)
	index_fichiers(chemins)
	return {"ok": true, "error": "", "taille": _index.size()}

func _scan(dossier: String, chemins: Array, profondeur: int) -> void:
	if chemins.size() >= PLAFOND_CHEMINS or profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if entree != ".godot" and entree != ".git" and not entree.begins_with("."):
				_scan(chemin, chemins, profondeur + 1)
		else:
			chemins.append(chemin)
		entree = d.get_next()
	d.list_dir_end()

func find(fragment: String) -> Dictionary:
	var f: String = fragment.strip_edges()
	if f == "":
		return {"ok": false, "error": "fragment vide", "resultats": [], "taille": _index.size()}
	var resultats: Array = []
	for chemin in _index:
		var s: int = _score(f, str(chemin))
		if s > 0:
			resultats.append({"chemin": str(chemin), "score": s})
	resultats.sort_custom(Callable(self, "_tri_score"))
	if resultats.size() > TOP:
		resultats = resultats.slice(0, TOP)
	return {"ok": true, "error": "", "resultats": resultats, "taille": _index.size()}

func _tri_score(a: Dictionary, b: Dictionary) -> bool:
	var sa: int = int(a.get("score", 0))
	var sb: int = int(b.get("score", 0))
	if sa == sb:
		return str(a.get("chemin", "")) < str(b.get("chemin", ""))
	return sa > sb

func taille_index() -> int:
	return _index.size()

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		return "erreur : " + str(res.get("error", ""))
	var lignes: Array = []
	lignes.append("index : " + str(int(res.get("taille", 0))) + " chemin(s)")
	for r in res.get("resultats", []):
		var rd: Dictionary = r
		lignes.append(str(rd.get("chemin", "?")) + " (score " + str(int(rd.get("score", 0))) + ")")
	return "\n".join(lignes)
