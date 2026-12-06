class_name EstimKit
extends RefCounted

# Estim : estimation d effort par tache.
# Plage declaree (optimiste, pessimiste), reel mesure ajoute
# apres coup, facteur de correction appris (moyenne des rapports
# reel / milieu de plage), rapport plafonne.

const PLAFOND_TACHES: int = 256
const PLAFOND_HEURES: float = 10000.0

var _taches: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func add(nom: String, optimiste: float, pessimiste: float) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de tache invalide"}
	if _taches.size() >= PLAFOND_TACHES and not _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond de taches atteint"}
	if optimiste <= 0.0 or pessimiste <= 0.0:
		return {"ok": false, "resultat": {}, "error": "valeurs negatives ou nulles"}
	if optimiste > pessimiste:
		return {"ok": false, "resultat": {}, "error": "optimiste superieur au pessimiste"}
	if pessimiste > PLAFOND_HEURES:
		return {"ok": false, "resultat": {}, "error": "valeur hors bornes"}
	_taches[nom] = {"optimiste": optimiste, "pessimiste": pessimiste, "reel": -1.0}
	return {"ok": true, "resultat": {"nom": nom, "milieu": (optimiste + pessimiste) / 2.0}, "error": ""}

func record_reel(nom: String, reel: float) -> Dictionary:
	if not _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "tache inconnue : " + nom}
	if reel <= 0.0 or reel > PLAFOND_HEURES:
		return {"ok": false, "resultat": {}, "error": "valeur reelle hors bornes"}
	var tache: Dictionary = _taches[nom] as Dictionary
	if float(tache.get("reel", -1.0)) > 0.0:
		return {"ok": false, "resultat": {}, "error": "reel deja enregistre"}
	tache["reel"] = reel
	return {"ok": true, "resultat": {"nom": nom, "reel": reel}, "error": ""}

func facteur_correction() -> Dictionary:
	var total: float = 0.0
	var compteur: int = 0
	for nom in _taches.keys():
		var tache: Dictionary = _taches[nom] as Dictionary
		var reel: float = float(tache.get("reel", -1.0))
		if reel > 0.0:
			var milieu: float = (float(tache.get("optimiste", 0.0)) + float(tache.get("pessimiste", 0.0))) / 2.0
			if milieu > 0.0:
				total += reel / milieu
				compteur += 1
	if compteur == 0:
		return {"ok": true, "resultat": {"facteur": 1.0, "echantillon": 0}, "error": ""}
	return {"ok": true, "resultat": {"facteur": total / float(compteur), "echantillon": compteur}, "error": ""}

func rapport() -> Dictionary:
	var lignes: Array = []
	for nom in _taches.keys():
		var tache: Dictionary = _taches[nom] as Dictionary
		var reel_texte: String = "non mesure"
		var reel: float = float(tache.get("reel", -1.0))
		if reel > 0.0:
			reel_texte = str(reel)
		lignes.append(str(nom) + " : [" + str(float(tache.get("optimiste", 0.0))) + " ; " + str(float(tache.get("pessimiste", 0.0))) + "] reel " + reel_texte)
	return {"ok": true, "resultat": {"taches": _taches.size(), "lignes": lignes}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(nom: String, optimiste: float, pessimiste: float) -> Dictionary", "record_reel(nom: String, reel: float) -> Dictionary", "facteur_correction() -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "estimkit", "version": "1.3", "classe": "EstimKit", "fichiers": ["addons/mandelkrafter/ai/core/estim.gd", "tests/estim_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var e: EstimKit = EstimKit.new()
	var v1: Dictionary = e.add("tache_a", 1.0, 3.0)
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = e.add("nom invalide", 1.0, 3.0)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = e.add("tache_b", 5.0, 2.0)
	resultats.append({"nom": "plage_inversee_refusee", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = e.record_reel("inconnue", 1.0)
	resultats.append({"nom": "tache_inconnue_refusee", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = e.record_reel("tache_a", 4.0)
	resultats.append({"nom": "record_ok", "ok": bool(v5.get("ok", false))})
	var v6: Dictionary = e.record_reel("tache_a", 5.0)
	resultats.append({"nom": "double_record_refuse", "ok": not bool(v6.get("ok", true))})
	var f: Dictionary = e.facteur_correction()
	var f_res: Dictionary = f.get("resultat", {}) as Dictionary
	resultats.append({"nom": "facteur_appris", "ok": int(f_res.get("echantillon", 0)) == 1 and float(f_res.get("facteur", 0.0)) == 2.0})
	var rp: Dictionary = e.rapport()
	var rp_res: Dictionary = rp.get("resultat", {}) as Dictionary
	resultats.append({"nom": "rapport_lignes", "ok": int(rp_res.get("taches", 0)) == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
