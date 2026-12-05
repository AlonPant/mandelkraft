class_name ObjectPool
extends RefCounted
## ObjectPool : pool d objets reutilisables - factory + reset injectables
## (Callable), acquire/release, plafond d inactives clampi 1-64, compteurs
## created/reused. les objets sont des Variant (RefCounted, Dictionary...) :
## aucun noeud de l arbre de scene.

var plafond_inactives: int = 32
var factory: Callable = Callable()
var reset_fn: Callable = Callable()
var _inactives: Array = []
var created: int = 0
var reused: int = 0

func acquire() -> Variant:
	if _inactives.size() > 0:
		reused += 1
		return _inactives.pop_at(0)
	created += 1
	if factory.is_valid():
		return factory.call()
	return null

func release(obj: Variant) -> void:
	if obj == null:
		return
	if reset_fn.is_valid():
		reset_fn.call(obj)
	var plafond: int = clampi(plafond_inactives, 1, 64)
	while _inactives.size() >= plafond:
		_inactives.pop_at(0)
	_inactives.append(obj)

func inactives() -> int:
	return _inactives.size()

func stats() -> String:
	return str(created) + " objet(s) cree(s), " + str(reused) + " reutilise(s), " + str(_inactives.size()) + " inactif(s)"
