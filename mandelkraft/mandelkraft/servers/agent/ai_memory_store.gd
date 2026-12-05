# servers/agent/ai_memory_store.gd - autoload AIMemoryStore (socle v3.0)
extends Node
const VERSION: String = "3.0"
const PLAFOND: int = 1000
const CHEMIN_STORE: String = "user://ia/memoire.json"
const CLE_CONTEXTE: String = "contexte_permanent"
var _memoire: Dictionary = {}
func _ready() -> void:
	charger()
func ecrire(cle: String, valeur: String) -> bool:
	if cle.is_empty():
		return false
	_memoire[cle] = valeur
	if _memoire.size() > PLAFOND:
		var premiere: String = str(_memoire.keys()[0])
		_memoire.erase(premiere)
	return true
func lire(cle: String) -> String:
	if _memoire.has(cle):
		return str(_memoire[cle])
	return ""
func get_permanent_context() -> String:
	return lire(CLE_CONTEXTE)
func set_permanent_context(texte: String) -> bool:
	var ok: bool = ecrire(CLE_CONTEXTE, texte)
	sauver()
	return ok
func list_memories() -> PackedStringArray:
	var cles: PackedStringArray = PackedStringArray()
	for cle: String in _memoire.keys():
		cles.append(str(cle))
	cles.sort()
	return cles
func load_memory(cle: String) -> Dictionary:
	if _memoire.has(cle):
		return {"cle": cle, "texte": str(_memoire[cle])}
	return {}
func save_memory(cle: String, donnees: Dictionary) -> bool:
	return ecrire(cle, str(donnees.get("texte", "")))
func delete_memory(cle: String) -> bool:
	if not _memoire.has(cle):
		return false
	_memoire.erase(cle)
	return sauver()
func taille() -> int:
	return _memoire.size()
func sauver() -> bool:
	var fichier: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.WRITE)
	if fichier == null:
		return false
	fichier.store_string(JSON.stringify(_memoire))
	fichier.close()
	return true
func charger() -> bool:
	if not FileAccess.file_exists(CHEMIN_STORE):
		return false
	var fichier: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.READ)
	if fichier == null:
		return false
	var donnees: Variant = JSON.parse_string(fichier.get_as_text())
	fichier.close()
	if donnees is Dictionary:
		_memoire = donnees
		return true
	return false
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _memoire.size()}, "error": ""}
