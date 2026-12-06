class_name NamegenKit
extends RefCounted

# NameGen : generateur de noms uniques. Chaque prefixe a son
# compteur : prefixe_1, prefixe_2... Unicite garantie dans la
# session, journal plafonne des noms deja donnes.

const PLAFOND_NOMS: int = 200

var _compteurs: Dictionary = {}
var _journal: Array = []

func _init() -> void:
	pass

func suivant(prefixe: String) -> Dictionary:
	if prefixe.length() < 1 or prefixe.length() > 20:
		return {"ok": false, "resultat": {}, "error": "prefixe invalide : " + prefixe}
	if _journal.size() >= PLAFOND_NOMS:
		return {"ok": false, "resultat": {}, "error": "plafond de noms atteint"}
	var n: int = 1
	if _compteurs.has(prefixe):
		n = int(_compteurs[prefixe]) + 1
	_compteurs[prefixe] = n
	var nom: String = prefixe + "_" + str(n)
	_journal.append(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"total": _journal.size(), "noms": _journal}, "error": ""}

func reset(prefixe: String) -> Dictionary:
	if not _compteurs.has(prefixe):
		return {"ok": false, "resultat": {}, "error": "prefixe inconnu : " + prefixe}
	_compteurs.erase(prefixe)
	return {"ok": true, "resultat": {"prefixe": prefixe}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["suivant(prefixe: String) -> Dictionary", "journal() -> Dictionary", "reset(prefixe: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "namegenkit", "version": "1.3", "classe": "NamegenKit", "fichiers": ["addons/mandelkrafter/ai/core/name_gen.gd", "tests/name_gen_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NamegenKit = NamegenKit.new()
	var n1: Dictionary = k.suivant("test")
	resultats.append({"nom": "nom_simple", "ok": str(n1.get("resultat", {}).get("nom", "")) == "test_1"})
	var n2: Dictionary = k.suivant("test")
	resultats.append({"nom": "unicite", "ok": str(n2.get("resultat", {}).get("nom", "")) == "test_2"})
	k.suivant("test")
	resultats.append({"nom": "compteur_par_prefixe", "ok": str(k.suivant("autre").get("resultat", {}).get("nom", "")) == "autre_1"})
	resultats.append({"nom": "journal", "ok": int(k.journal().get("resultat", {}).get("total", 0)) == 4})
	resultats.append({"nom": "prefixe_vide", "ok": not bool(k.suivant("").get("ok", true))})
	resultats.append({"nom": "prefixe_long", "ok": not bool(k.suivant("un_prefixe_beaucoup_trop_long_pour_etre_valide").get("ok", true))})
	var gros: NamegenKit = NamegenKit.new()
	var i: int = 0
	while i < 200:
		gros.suivant("m")
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.suivant("m").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
