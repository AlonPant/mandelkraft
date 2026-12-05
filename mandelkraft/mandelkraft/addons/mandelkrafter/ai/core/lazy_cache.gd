class_name LazyCache
extends RefCounted
## LazyCache : un seul load() par chemin et par instance ; garde
## ResourceLoader.exists (absent = null, sans memoriser l echec) ; plafond
## 64 entrees avec purge des plus anciennes.

const PLAFOND: int = 64

var _cache: Dictionary = {}
var _ordre: Array = []
var _hits: int = 0
var _loads: int = 0

func load_res(chemin: String) -> Resource:
	if _cache.has(chemin):
		_hits += 1
		return _cache[chemin] as Resource
	if not ResourceLoader.exists(chemin):
		return null
	var res: Resource = load(chemin)
	if res == null:
		return null
	_loads += 1
	_cache[chemin] = res
	_ordre.append(chemin)
	while _ordre.size() > PLAFOND:
		var vieux: String = str(_ordre.pop_at(0))
		_cache.erase(vieux)
	return res

func count() -> int:
	return _cache.size()

func clear() -> void:
	_cache.clear()
	_ordre.clear()

func stats() -> String:
	return str(_cache.size()) + " ressource(s) en cache, " + str(_hits) + " reutilisation(s), " + str(_loads) + " chargement(s)"
