class_name TaskgraphKit
extends RefCounted

# TaskGraph : taches nommees avec dependances. Le tri
# topologique donne un ordre ou chaque tache vient apres ses
# dependances. Un cycle est detecte et refuse. Plafond de
# taches, tache inconnue refusee, doublon refuse.

const PLAFOND_TACHES: int = 50

var _taches: Dictionary = {}

func _init() -> void:
	pass

func ajoute(nom: String, deps: Array) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "tache double : " + nom}
	if _taches.size() >= PLAFOND_TACHES:
		return {"ok": false, "resultat": {}, "error": "plafond de taches atteint"}
	for d in deps:
		if not _taches.has(str(d)):
			return {"ok": false, "resultat": {}, "error": "tache inconnue : " + str(d)}
	_taches[nom] = deps.duplicate()
	return {"ok": true, "resultat": {"nom": nom, "deps": deps.size()}, "error": ""}

func ordre() -> Dictionary:
	var ordre: Array = []
	var marques: Dictionary = {}
	var en_cours: Dictionary = {}
	var i: int = 0
	while i < _taches.size() + 1:
		for nom in _taches.keys():
			if not marques.has(nom) and not en_cours.has(nom):
				var deps: Array = _taches[nom] as Array
				var pretes: bool = true
				for d in deps:
					if not marques.has(str(d)):
						pretes = false
				if pretes:
					ordre.append(str(nom))
					marques[nom] = true
		i += 1
	if ordre.size() < _taches.size():
		return {"ok": false, "resultat": {}, "error": "cycle detecte"}
	return {"ok": true, "resultat": {"ordre": ordre}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String, deps: Array) -> Dictionary", "ordre() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "taskgraphkit", "version": "1.3", "classe": "TaskgraphKit", "fichiers": ["addons/mandelkrafter/ai/core/task_graph.gd", "tests/task_graph_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: TaskgraphKit = TaskgraphKit.new()
	resultats.append({"nom": "tache_sans_dep", "ok": bool(k.ajoute("base", []).get("ok", false))})
	k.ajoute("milieu", ["base"])
	k.ajoute("fin", ["milieu"])
	var o: Array = k.ordre().get("resultat", {}).get("ordre", []) as Array
	resultats.append({"nom": "ordre_dependances", "ok": o.find("base") < o.find("milieu") and o.find("milieu") < o.find("fin")})
	resultats.append({"nom": "ordre_complet", "ok": o.size() == 3})
	resultats.append({"nom": "tache_inconnue", "ok": not bool(k.ajoute("x", ["fantome"]).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.ajoute("base", []).get("ok", true))})
	var c: TaskgraphKit = TaskgraphKit.new()
	c.ajoute("a", [])
	c.ajoute("b", ["a"])
	c.ajoute("c", ["b"])
	c._taches["a"] = ["c"]
	resultats.append({"nom": "cycle", "ok": not bool(c.ordre().get("ok", true))})
	var gros: TaskgraphKit = TaskgraphKit.new()
	gros.ajoute("t0", [])
	var i: int = 1
	while i <= PLAFOND_TACHES:
		gros.ajoute("t" + str(i), [])
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop", []).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
