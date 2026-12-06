class_name WriteLock
extends RefCounted

## verrous d ecriture centralises pour les agents concurrents de mandelkraft.
## acquire / release par chemin, Mutex interne, proprietaire memorise.
## pur calcul, aucun fichier, aucun reseau. typage strict, ascii.

var _mutex: Mutex = Mutex.new()
var _detenus: Dictionary = {}

func acquire(chemin: String, proprietaire: String) -> String:
	if chemin == "" or proprietaire == "":
		return "REFUS chemin ou proprietaire vide"
	_mutex.lock()
	if _detenus.has(chemin):
		var titulaire: String = str(_detenus[chemin])
		_mutex.unlock()
		if titulaire == proprietaire:
			return "REFUS deja detenu par " + titulaire
		return "REFUS detenu par " + titulaire
	_detenus[chemin] = proprietaire
	_mutex.unlock()
	return "OK"

func release(chemin: String, proprietaire: String) -> String:
	_mutex.lock()
	if not _detenus.has(chemin):
		_mutex.unlock()
		return "REFUS non verrouille"
	if str(_detenus[chemin]) != proprietaire:
		var titulaire: String = str(_detenus[chemin])
		_mutex.unlock()
		return "REFUS detenu par " + titulaire
	_detenus.erase(chemin)
	_mutex.unlock()
	return "OK"

func release_tout(proprietaire: String) -> int:
	var n: int = 0
	_mutex.lock()
	for c in _detenus.keys():
		if str(_detenus[c]) == proprietaire:
			_detenus.erase(c)
			n += 1
	_mutex.unlock()
	return n

func titulaire(chemin: String) -> String:
	_mutex.lock()
	var t: String = str(_detenus.get(chemin, ""))
	_mutex.unlock()
	return t

func summary() -> String:
	_mutex.lock()
	var n: int = _detenus.size()
	_mutex.unlock()
	return "verrous : " + str(n) + " detenu(s)"
