class_name GlanceKit
extends RefCounted

# Glance : panneau coup d oeil. Compteurs declares (nom, valeur,
# priorite), resume trie par priorite decroissante puis par nom,
# horodatage par horloge interne, plafond d entrees.

const PLAFOND: int = 20

var _compteurs: Dictionary = {}
var _horloge: int = 0

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_horloge += secondes

func compteur(nom: String, valeur: int, priorite: int = 0) -> Dictionary:
	if nom.length() < 1 or nom.length() > 24:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if not _compteurs.has(nom) and _compteurs.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond de compteurs atteint"}
	_compteurs[nom] = {"valeur": valeur, "priorite": priorite, "quand": _horloge}
	return {"ok": true, "resultat": {"nom": nom, "valeur": valeur}, "error": ""}

func supprime(nom: String) -> Dictionary:
	if not _compteurs.has(nom):
		return {"ok": false, "resultat": {}, "error": "compteur inconnu : " + nom}
	_compteurs.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func resume() -> Dictionary:
	var entrees: Array = []
	for nom in _compteurs.keys():
		var c: Dictionary = _compteurs[nom] as Dictionary
		entrees.append({"nom": str(nom), "valeur": int(c.get("valeur", 0)), "priorite": int(c.get("priorite", 0)), "quand": int(c.get("quand", 0))})
	var trie: Array = entrees.duplicate(true)
	return {"ok": true, "resultat": {"entrees": _tri_manuel(trie), "total": trie.size()}, "error": ""}

func _tri_manuel(entrees: Array) -> Array:
	var sortie: Array = entrees.duplicate(true)
	var n: int = sortie.size()
	var i: int = 0
	while i < n:
		var j: int = i + 1
		while j < n:
			var a: Dictionary = sortie[i] as Dictionary
			var b: Dictionary = sortie[j] as Dictionary
			var echange: bool = false
			if int(b.get("priorite", 0)) > int(a.get("priorite", 0)):
				echange = true
			elif int(b.get("priorite", 0)) == int(a.get("priorite", 0)) and str(b.get("nom", "")) < str(a.get("nom", "")):
				echange = true
			if echange:
				var tmp = sortie[i]
				sortie[i] = sortie[j]
				sortie[j] = tmp
			j += 1
		i += 1
	return sortie

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "compteur(nom: String, valeur: int, priorite: int = 0) -> Dictionary", "supprime(nom: String) -> Dictionary", "resume() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "glancekit", "version": "1.3", "classe": "GlanceKit", "fichiers": ["addons/mandelkrafter/ai/core/glance.gd", "tests/glance_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: GlanceKit = GlanceKit.new()
	var v1: Dictionary = k.compteur("taches", 5, 1)
	resultats.append({"nom": "compteur_ok", "ok": bool(v1.get("ok", false))})
	k.compteur("taches", 7, 1)
	var v2: Dictionary = k.resume()
	var entrees: Array = v2.get("resultat", {}).get("entrees", []) as Array
	resultats.append({"nom": "mise_a_jour", "ok": entrees.size() == 1 and int((entrees[0] as Dictionary).get("valeur", 0)) == 7})
	k.compteur("alertes", 2, 5)
	var v3: Dictionary = k.resume()
	var entrees3: Array = v3.get("resultat", {}).get("entrees", []) as Array
	resultats.append({"nom": "tri_priorite", "ok": str((entrees3[0] as Dictionary).get("nom", "")) == "alertes"})
	var p: GlanceKit = GlanceKit.new()
	var plein: bool = false
	for i in range(21):
		var v: Dictionary = p.compteur("c" + str(i), i)
		if i == 20 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	k.avancer(30)
	k.compteur("taches", 8, 1)
	var v4: Dictionary = k.resume()
	var entrees4: Array = v4.get("resultat", {}).get("entrees", []) as Array
	var quand: int = 0
	for e in entrees4:
		if str((e as Dictionary).get("nom", "")) == "taches":
			quand = int((e as Dictionary).get("quand", 0))
	resultats.append({"nom": "horodatage", "ok": quand == 30})
	resultats.append({"nom": "nom_invalide", "ok": not bool(k.compteur("", 1).get("ok", true))})
	k.supprime("taches")
	resultats.append({"nom": "suppression", "ok": not bool(k.supprime("taches").get("ok", true)) and int(k.resume().get("resultat", {}).get("total", 9)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
