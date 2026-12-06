class_name SemCacheKit
extends RefCounted

# SemCache : cache semantique de reponses. Une question est
# rapprochee des questions en cache par similarite de mots
# (Jaccard simplifie) ; au-dessus du seuil declare, la reponse
# en cache est reutilisee (hit). Eviction FIFO plafonnee,
# rapport de gains (hits / misses).

const PLAFOND_ENTREES: int = 64
const SEUIL_DEFAUT: float = 0.8
const SEUIL_MIN: float = 0.5
const SEUIL_MAX: float = 1.0
const MOTS_MAX: int = 64

var _seuil: float = SEUIL_DEFAUT
var _entrees: Array = []
var _hits: int = 0
var _misses: int = 0

func set_seuil(s: float) -> Dictionary:
	if s < SEUIL_MIN or s > SEUIL_MAX:
		return {"ok": false, "resultat": {}, "error": "seuil hors bornes"}
	_seuil = s
	return {"ok": true, "resultat": {"seuil": s}, "error": ""}

func _mots(texte: String) -> Array:
	var mots: Array = texte.to_lower().split(" ")
	var utiles: Array = []
	for m in mots:
		var mot: String = m as String
		if mot.length() > 2 and utiles.size() < MOTS_MAX:
			utiles.append(mot)
	return utiles

func _jaccard(a: Array, b: Array) -> float:
	if a.is_empty() or b.is_empty():
		return 0.0
	var communs: int = 0
	for m in a:
		if b.has(m):
			communs += 1
	var union: int = a.size() + b.size() - communs
	if union <= 0:
		return 0.0
	return float(communs) / float(union)

func definir(question: String, reponse: String) -> Dictionary:
	if question.length() < 1 or question.length() > 500:
		return {"ok": false, "resultat": {}, "error": "question invalide"}
	if reponse.length() < 1 or reponse.length() > 4000:
		return {"ok": false, "resultat": {}, "error": "reponse invalide"}
	if _entrees.size() >= PLAFOND_ENTREES:
		_entrees.pop_front()
	_entrees.append({"question": question, "reponse": reponse, "mots": _mots(question)})
	return {"ok": true, "resultat": {"total": _entrees.size()}, "error": ""}

func lire(question: String) -> Dictionary:
	if question.length() < 1 or question.length() > 500:
		return {"ok": false, "resultat": {}, "error": "question invalide"}
	var mots: Array = _mots(question)
	var meilleure: float = 0.0
	var reponse: String = ""
	for e in _entrees:
		var entree: Dictionary = e as Dictionary
		var sim: float = _jaccard(mots, entree.get("mots", []) as Array)
		if sim > meilleure:
			meilleure = sim
			reponse = entree.get("reponse", "") as String
	if meilleure >= _seuil:
		_hits += 1
		return {"ok": true, "resultat": {"hit": true, "reponse": reponse, "similarite": meilleure}, "error": ""}
	_misses += 1
	return {"ok": true, "resultat": {"hit": false, "reponse": "", "similarite": meilleure}, "error": ""}

func rapport() -> Dictionary:
	var total: int = _hits + _misses
	var taux: float = 0.0
	if total > 0:
		taux = float(_hits) / float(total)
	return {"ok": true, "resultat": {"hits": _hits, "misses": _misses, "taux": taux}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_seuil(s: float) -> Dictionary", "definir(question: String, reponse: String) -> Dictionary", "lire(question: String) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "semcachekit", "version": "1.3", "classe": "SemCacheKit", "fichiers": ["addons/mandelkrafter/ai/core/sem_cache.gd", "tests/sem_cache_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var c: SemCacheKit = SemCacheKit.new()
	var v1: Dictionary = c.definir("comment compiler le projet", "lancer install_mandelkraft.ps1")
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = c.set_seuil(0.3)
	resultats.append({"nom": "seuil_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var vide: SemCacheKit = SemCacheKit.new()
	var v3: Dictionary = vide.lire("question quelconque")
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "get_vide_miss", "ok": not bool(v3_res.get("hit", true))})
	var v4: Dictionary = c.get("comment compiler le projet")
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "get_exact_hit", "ok": bool(v4_res.get("hit", false))})
	var v5: Dictionary = c.get("comment compiler le projet entier")
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "get_proche_hit", "ok": bool(v5_res.get("hit", false))})
	var v6: Dictionary = c.get("quelle heure est il")
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "get_loin_miss", "ok": not bool(v6_res.get("hit", true))})
	var plein: SemCacheKit = SemCacheKit.new()
	for i in range(70):
		plein.definir("question " + str(i), "reponse " + str(i))
	var v_evict: Dictionary = plein.get("question 0")
	var v_evict_res: Dictionary = v_evict.get("resultat", {}) as Dictionary
	resultats.append({"nom": "evict_fifo", "ok": not bool(v_evict_res.get("hit", true))})
	var r: Dictionary = c.rapport()
	var r_res: Dictionary = r.get("resultat", {}) as Dictionary
	resultats.append({"nom": "rapport_gains", "ok": int(r_res.get("hits", 0)) == 2 and int(r_res.get("misses", 0)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
