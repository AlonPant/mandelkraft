class_name TimeSliceKit
extends RefCounted

# TimeSlice : tranches de travail plafonnees.
# Une tache longue est decoupee en tranches de budget declare.
# Chaque tranche est demarree puis terminee (faite ou non),
# le point de reprise est la premiere tranche non faite.
# Horloge injectable, jamais d attente active.

const PLAFOND_TRANCHES: int = 256
const PLAFOND_BUDGET_S: float = 86400.0

var _horloge: Object
var _tache: String = ""
var _tranches: Array = []
var _courante: int = -1

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func planifier(tache: String, duree_totale_s: float, budget_tranche_s: float) -> Dictionary:
	if not _est_nom_valide(tache):
		return {"ok": false, "resultat": {}, "error": "nom de tache invalide"}
	if duree_totale_s <= 0.0 or duree_totale_s > PLAFOND_BUDGET_S:
		return {"ok": false, "resultat": {}, "error": "duree totale hors bornes"}
	if budget_tranche_s <= 0.0 or budget_tranche_s > duree_totale_s:
		return {"ok": false, "resultat": {}, "error": "budget de tranche hors bornes"}
	var nombre: int = int(duree_totale_s / budget_tranche_s)
	if duree_totale_s - float(nombre) * budget_tranche_s > 0.0:
		nombre += 1
	if nombre < 1 or nombre > PLAFOND_TRANCHES:
		return {"ok": false, "resultat": {}, "error": "nombre de tranches hors bornes"}
	_tache = tache
	_tranches = []
	_courante = -1
	for i in range(nombre):
		_tranches.append({"index": i, "budget_s": budget_tranche_s, "fait": false, "demarre": false, "horodatage_debut": "", "horodatage_fin": ""})
	return {"ok": true, "resultat": {"tache": tache, "tranches": nombre, "budget_s": budget_tranche_s}, "error": ""}

func demarrer_tranche() -> Dictionary:
	if _tranches.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun plan"}
	if _courante >= 0:
		return {"ok": false, "resultat": {}, "error": "une tranche est deja en cours"}
	for t in _tranches:
		var tranche: Dictionary = t as Dictionary
		if not bool(tranche.get("fait", true)) and not bool(tranche.get("demarre", true)):
			_courante = int(tranche.get("index", -1))
			tranche["demarre"] = true
			tranche["horodatage_debut"] = str(_maintenant())
			return {"ok": true, "resultat": {"index": _courante}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "aucune tranche disponible"}

func terminer_tranche(faite: bool) -> Dictionary:
	if _courante < 0:
		return {"ok": false, "resultat": {}, "error": "aucune tranche en cours"}
	var tranche: Dictionary = _tranches[_courante] as Dictionary
	tranche["fait"] = faite
	tranche["horodatage_fin"] = str(_maintenant())
	_courante = -1
	return {"ok": true, "resultat": {"index": int(tranche.get("index", -1)), "fait": faite}, "error": ""}

func point_reprise() -> Dictionary:
	for t in _tranches:
		var tranche: Dictionary = t as Dictionary
		if not bool(tranche.get("fait", true)):
			return {"ok": true, "resultat": {"index": int(tranche.get("index", -1)), "tache": _tache}, "error": ""}
	return {"ok": true, "resultat": {"index": -1, "tache": _tache}, "error": ""}

func status() -> Dictionary:
	var faites: int = 0
	for t in _tranches:
		if bool((t as Dictionary).get("fait", false)):
			faites += 1
	var taux: float = 0.0
	if _tranches.size() > 0:
		taux = float(faites) / float(_tranches.size())
	return {"ok": true, "resultat": {"tache": _tache, "faites": faites, "total": _tranches.size(), "taux": taux, "en_cours": _courante}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["planifier(tache: String, duree_totale_s: float, budget_tranche_s: float) -> Dictionary", "demarrer_tranche() -> Dictionary", "terminer_tranche(faite: bool) -> Dictionary", "point_reprise() -> Dictionary", "status() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "timeslicekit", "version": "1.3", "classe": "TimeSliceKit", "fichiers": ["addons/mandelkrafter/ai/core/time_slice.gd", "tests/timeslice_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var t: TimeSliceKit = TimeSliceKit.new()
	var v1: Dictionary = t.planifier("gros_travail", 10.0, 3.0)
	var v1_res: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "plan_ok", "ok": bool(v1.get("ok", false)) and int(v1_res.get("tranches", 0)) == 4})
	var v2: Dictionary = t.planifier("mauvais nom", 10.0, 3.0)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = t.planifier("x", 10.0, 20.0)
	resultats.append({"nom": "budget_superieur_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = t.terminer_tranche(true)
	resultats.append({"nom": "terminer_sans_demarrage_refuse", "ok": not bool(v4.get("ok", true))})
	t.demarrer_tranche()
	var v5: Dictionary = t.terminer_tranche(true)
	resultats.append({"nom": "cycle_tranche", "ok": bool(v5.get("ok", false))})
	var pr: Dictionary = t.point_reprise()
	var pr_res: Dictionary = pr.get("resultat", {}) as Dictionary
	resultats.append({"nom": "point_reprise", "ok": int(pr_res.get("index", -1)) == 1})
	var st: Dictionary = t.status()
	var st_res: Dictionary = st.get("resultat", {}) as Dictionary
	resultats.append({"nom": "status_taux", "ok": float(st_res.get("taux", -1.0)) > 0.0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
