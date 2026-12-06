class_name ExemplarKit
extends RefCounted

# Exemplar : banque d'exemples few-shot. Les exemples sont
# ajoutes par tache avec leur succes passe ; la selection prie
# les exemples a succes puis les plus similaires (mots communs)
# a la demande ; plafond d'exemples injectes par appel.

const PLAFOND_PAR_TACHE: int = 32
const PLAFOND_INJECTES: int = 3
const TEXTE_MAX: int = 500

var _banque: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func add(tache: String, texte: String, succes: bool) -> Dictionary:
	if not _est_nom_valide(tache):
		return {"ok": false, "resultat": {}, "error": "tache invalide"}
	if texte.length() < 1 or texte.length() > TEXTE_MAX:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	if not _banque.has(tache):
		_banque[tache] = []
	var liste: Array = _banque[tache] as Array
	if liste.size() >= PLAFOND_PAR_TACHE:
		return {"ok": false, "resultat": {}, "error": "plafond d'exemples atteint pour la tache"}
	var score: int = 1
	if succes:
		score = 2
	liste.append({"texte": texte, "succes": succes, "score": score})
	return {"ok": true, "resultat": {"tache": tache, "total": liste.size()}, "error": ""}

func _mots_communs(a: String, b: String) -> int:
	var mots_a: Array = a.to_lower().split(" ")
	var mots_b: Array = b.to_lower().split(" ")
	var n: int = 0
	for m in mots_a:
		var mot: String = m as String
		if mot.length() > 2 and mots_b.has(mot):
			n += 1
	return n

func pick(tache: String, demande: String, n: int) -> Dictionary:
	if not _banque.has(tache):
		return {"ok": false, "resultat": {}, "error": "aucun exemple pour la tache : " + tache}
	if n < 1 or n > PLAFOND_INJECTES:
		return {"ok": false, "resultat": {}, "error": "nombre hors bornes"}
	if demande.length() < 1 or demande.length() > TEXTE_MAX:
		return {"ok": false, "resultat": {}, "error": "demande invalide"}
	var liste: Array = _banque[tache] as Array
	var scores: Array = []
	for i in range(liste.size()):
		var ex: Dictionary = liste[i] as Dictionary
		var sc: int = int(ex.get("score", 0)) * 10 + _mots_communs(demande, ex.get("texte", "") as String)
		scores.append({"i": i, "sc": sc})
	var choisis: Array = []
	var restants: Array = scores.duplicate()
	while choisis.size() < n and not restants.is_empty():
		var meilleur: int = 0
		for j in range(restants.size()):
			if int((restants[j] as Dictionary).get("sc", 0)) > int((restants[meilleur] as Dictionary).get("sc", 0)):
				meilleur = j
		var elu: Dictionary = restants[meilleur] as Dictionary
		var idx: int = int(elu.get("i", 0))
		choisis.append((liste[idx] as Dictionary).get("texte", ""))
		restants.remove_at(meilleur)
	return {"ok": true, "resultat": {"exemples": choisis, "total": choisis.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(tache: String, texte: String, succes: bool) -> Dictionary", "pick(tache: String, demande: String, n: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "exemplarkit", "version": "1.3", "classe": "ExemplarKit", "fichiers": ["addons/mandelkrafter/ai/core/exemplar.gd", "tests/exemplar_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var e: ExemplarKit = ExemplarKit.new()
	var v1: Dictionary = e.add("resume", "un resume clair du module", true)
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = e.add("resume", "", true)
	resultats.append({"nom": "texte_vide_refuse", "ok": not bool(v2.get("ok", true))})
	e.add("resume", "autre texte sans rapport", false)
	var v3: Dictionary = e.pick("resume", "un resume clair", 1)
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	var exemples: Array = v3_res.get("exemples", []) as Array
	resultats.append({"nom": "pick_ok", "ok": exemples.size() == 1 and (exemples[0] as String) == "un resume clair du module"})
	var v4: Dictionary = e.pick("resume", "x", 4)
	resultats.append({"nom": "plafond_injectes_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = e.pick("resume", "n importe quoi", 2)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	var ex5: Array = v5_res.get("exemples", []) as Array
	resultats.append({"nom": "succes_prio", "ok": ex5.size() == 2 and (ex5[0] as String) == "un resume clair du module"})
	var v6: Dictionary = e.pick("inconnu", "x", 1)
	resultats.append({"nom": "tache_inconnue_refusee", "ok": not bool(v6.get("ok", true))})
	e.add("traduction", "exemple traduction", true)
	var v7: Dictionary = e.pick("traduction", "traduction", 1)
	resultats.append({"nom": "similarite_prio", "ok": bool(v7.get("ok", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
