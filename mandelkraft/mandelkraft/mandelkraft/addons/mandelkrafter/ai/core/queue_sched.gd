class_name QueueschedKit
extends RefCounted

# QueueSched : file de taches priorisee. Priorite 1 urgente,
# 2 normale, 3 basse. Le tirage sort la tache de plus petite
# priorite, et a priorite egale la plus ancienne. Plafond de
# file, vidage complet, compte par priorite.

const PLAFOND_FILE: int = 100

var _file: Array = []
var _horloge: int = 0

func _init() -> void:
	pass

func pousse(nom: String, priorite: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if priorite < 1 or priorite > 3:
		return {"ok": false, "resultat": {}, "error": "priorite invalide : " + str(priorite)}
	if _file.size() >= PLAFOND_FILE:
		return {"ok": false, "resultat": {}, "error": "plafond de file atteint"}
	_horloge += 1
	_file.append({"nom": nom, "priorite": priorite, "rang": _horloge})
	return {"ok": true, "resultat": {"nom": nom, "taille": _file.size()}, "error": ""}

func tire() -> Dictionary:
	if _file.size() == 0:
		return {"ok": false, "resultat": {}, "error": "file vide"}
	var meilleur: int = 0
	var i: int = 1
	while i < _file.size():
		var courant: Dictionary = _file[i] as Dictionary
		var actuel: Dictionary = _file[meilleur] as Dictionary
		if int(courant.get("priorite", 9)) < int(actuel.get("priorite", 0)) or (int(courant.get("priorite", 9)) == int(actuel.get("priorite", 0)) and int(courant.get("rang", 0)) < int(actuel.get("rang", 0))):
			meilleur = i
		i += 1
	var tache: Dictionary = _file[meilleur] as Dictionary
	_file.remove_at(meilleur)
	return {"ok": true, "resultat": {"nom": str(tache.get("nom", "")), "priorite": int(tache.get("priorite", 0))}, "error": ""}

func compte() -> Dictionary:
	var p1: int = 0
	var p2: int = 0
	var p3: int = 0
	for t in _file:
		var pr: int = int((t as Dictionary).get("priorite", 0))
		if pr == 1:
			p1 += 1
		elif pr == 2:
			p2 += 1
		else:
			p3 += 1
	return {"ok": true, "resultat": {"taille": _file.size(), "urgentes": p1, "normales": p2, "basses": p3}, "error": ""}

func vide() -> Dictionary:
	_file.clear()
	return {"ok": true, "resultat": {"taille": 0}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["pousse(nom: String, priorite: int) -> Dictionary", "tire() -> Dictionary", "compte() -> Dictionary", "vide() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "queueschedkit", "version": "1.3", "classe": "QueueschedKit", "fichiers": ["addons/mandelkrafter/ai/core/queue_sched.gd", "tests/queue_sched_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: QueueschedKit = QueueschedKit.new()
	resultats.append({"nom": "vide", "ok": not bool(k.tire().get("ok", true))})
	k.pousse("a", 2)
	k.pousse("b", 1)
	k.pousse("c", 3)
	var t1: Dictionary = k.tire()
	resultats.append({"nom": "priorite", "ok": str(t1.get("resultat", {}).get("nom", "")) == "b"})
	var t2: Dictionary = k.tire()
	resultats.append({"nom": "fifo", "ok": str(t2.get("resultat", {}).get("nom", "")) == "a"})
	k.vide()
	k.pousse("x", 2)
	k.pousse("y", 2)
	k.pousse("z", 2)
	var t3: Dictionary = k.tire()
	resultats.append({"nom": "ordre_meme_priorite", "ok": str(t3.get("resultat", {}).get("nom", "")) == "x"})
	resultats.append({"nom": "priorite_invalide", "ok": not bool(k.pousse("m", 5).get("ok", true))})
	k.vide()
	var i: int = 0
	while i < 100:
		k.pousse("t" + str(i), 2)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.pousse("de_trop", 2).get("ok", true))})
	k.vide()
	k.pousse("u", 1)
	k.pousse("v", 3)
	k.pousse("w", 1)
	var c: Dictionary = k.compte().get("resultat", {})
	resultats.append({"nom": "compte", "ok": int(c.get("urgentes", 0)) == 2 and int(c.get("basses", 0)) == 1 and int(c.get("taille", 0)) == 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
