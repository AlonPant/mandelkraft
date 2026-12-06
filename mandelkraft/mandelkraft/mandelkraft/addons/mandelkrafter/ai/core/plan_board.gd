class_name PlanboardKit
extends RefCounted

# PlanBoard : tableau de planification. Entrees nommees avec
# statut parmi a_faire, en_cours, fait, bloque. Transitions
# validees : a_faire -> en_cours, en_cours -> fait ou bloque,
# bloque -> en_cours. Toute autre transition est refusee.
# Compte par statut, plafond d entrees.

const PLAFOND_ENTREES: int = 100

var _entrees: Dictionary = {}

func _init() -> void:
	pass

func ajoute(nom: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _entrees.has(nom):
		return {"ok": false, "resultat": {}, "error": "entree double : " + nom}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	_entrees[nom] = "a_faire"
	return {"ok": true, "resultat": {"nom": nom, "statut": "a_faire"}, "error": ""}

func statut(nom: String, statut: String) -> Dictionary:
	if not _entrees.has(nom):
		return {"ok": false, "resultat": {}, "error": "entree inconnue : " + nom}
	var actuel: String = str(_entrees[nom])
	var valide: bool = false
	if actuel == "a_faire" and statut == "en_cours":
		valide = true
	elif actuel == "en_cours" and (statut == "fait" or statut == "bloque"):
		valide = true
	elif actuel == "bloque" and statut == "en_cours":
		valide = true
	if not valide:
		return {"ok": false, "resultat": {}, "error": "transition invalide : " + actuel + " -> " + statut}
	_entrees[nom] = statut
	return {"ok": true, "resultat": {"nom": nom, "statut": statut}, "error": ""}

func compte() -> Dictionary:
	var a_faire: int = 0
	var en_cours: int = 0
	var fait: int = 0
	var bloque: int = 0
	for nom in _entrees.keys():
		var s: String = str(_entrees[nom])
		if s == "a_faire":
			a_faire += 1
		elif s == "en_cours":
			en_cours += 1
		elif s == "fait":
			fait += 1
		else:
			bloque += 1
	return {"ok": true, "resultat": {"a_faire": a_faire, "en_cours": en_cours, "fait": fait, "bloque": bloque}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String) -> Dictionary", "statut(nom: String, statut: String) -> Dictionary", "compte() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "planboardkit", "version": "1.3", "classe": "PlanboardKit", "fichiers": ["addons/mandelkrafter/ai/core/plan_board.gd", "tests/plan_board_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: PlanboardKit = PlanboardKit.new()
	k.ajoute("tache_a")
	resultats.append({"nom": "ajoute", "ok": int(k.compte().get("resultat", {}).get("a_faire", 0)) == 1})
	resultats.append({"nom": "transition_valide", "ok": bool(k.statut("tache_a", "en_cours").get("ok", false)) and bool(k.statut("tache_a", "fait").get("ok", false))})
	resultats.append({"nom": "transition_invalide", "ok": not bool(k.statut("tache_a", "en_cours").get("ok", true))})
	k.ajoute("tache_b")
	k.ajoute("tache_c")
	k.statut("tache_b", "en_cours")
	k.statut("tache_b", "bloque")
	k.statut("tache_b", "en_cours")
	var c: Dictionary = k.compte().get("resultat", {})
	resultats.append({"nom": "compte", "ok": int(c.get("fait", 0)) == 1 and int(c.get("en_cours", 0)) == 1 and int(c.get("a_faire", 0)) == 1})
	resultats.append({"nom": "inconnu", "ok": not bool(k.statut("fantome", "en_cours").get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.ajoute("tache_a").get("ok", true))})
	var gros: PlanboardKit = PlanboardKit.new()
	var i: int = 0
	while i < 100:
		gros.ajoute("e" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
