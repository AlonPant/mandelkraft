extends RefCounted
## tests de PrefsKit : valeurs par defaut, aller-retour de sauvegarde,
## bornage des valeurs, estimations min / max / moyenne. aucun reseau.

const TMP_CFG: String = "user://tmp_prefs_test.cfg"

func _fresh() -> RefCounted:
	var p: RefCounted = load("res://addons/mandelkrafter/ai/core/prefs_kit.gd").new()
	p.set("cfg_path", TMP_CFG)
	return p

func _clean() -> void:
	DirAccess.remove_absolute(TMP_CFG)

func test_defauts_sans_fichier() -> String:
	_clean()
	var p: RefCounted = _fresh()
	var r: Dictionary = p.call("load_prefs")
	_clean()
	if int(r.get("taille_police", 0)) != 14:
		return "taille de police par defaut attendue : 14"
	if int(r.get("tours_defaut", 0)) != 60:
		return "tours par defaut attendus : 60"
	if str(r.get("mode_perf", "")) != "equilibre":
		return "mode perf par defaut attendu : equilibre"
	if bool(r.get("tts_active", true)):
		return "tts desactive par defaut"
	if str(r.get("theme", "")) != "sombre":
		return "theme par defaut attendu : sombre"
	return ""

func test_sauvegarde_lecture() -> String:
	_clean()
	var p: RefCounted = _fresh()
	var s: Dictionary = p.call("save_prefs", {"taille_police": 18, "tours_defaut": 120, "mode_perf": "eco", "tts_active": true})
	if not bool(s.get("ok", false)):
		_clean()
		return "sauvegarde attendue ok : " + str(s.get("error", ""))
	var p2: RefCounted = _fresh()
	var r: Dictionary = p2.call("load_prefs")
	_clean()
	if int(r.get("taille_police", 0)) != 18 or int(r.get("tours_defaut", 0)) != 120:
		return "les valeurs sauvegardees devraient etre relues"
	if str(r.get("mode_perf", "")) != "eco" or not bool(r.get("tts_active", false)):
		return "mode perf et tts sauvegardes devraient etre relus"
	return ""

func test_bornage_valeurs() -> String:
	var p: RefCounted = _fresh()
	var r: Dictionary = p.call("_validated", {"taille_police": 99, "tours_defaut": 99999, "mode_perf": "inconnu", "theme": "arc-en-ciel"})
	if int(r.get("taille_police", 0)) != 28:
		return "la taille de police devrait etre bornee a 28"
	if int(r.get("tours_defaut", 0)) != 15250:
		return "les tours devraient etre bornes a 15250"
	if str(r.get("mode_perf", "")) != "equilibre":
		return "un mode perf inconnu devrait retomber sur equilibre"
	if str(r.get("theme", "")) != "sombre":
		return "un theme inconnu devrait retomber sur sombre"
	return ""

func test_estimations() -> String:
	var p: RefCounted = _fresh()
	var vide: Dictionary = p.call("estimate")
	if int(vide.get("echantillons", 1)) != 0:
		return "aucun echantillon attendu au depart"
	p.call("record_turn", 10.0)
	p.call("record_turn", 30.0)
	p.call("record_turn", 20.0)
	var e: Dictionary = p.call("estimate")
	_clean()
	if float(e.get("min", -1.0)) != 10.0 or float(e.get("max", -1.0)) != 30.0:
		return "min 10 et max 30 attendus, obtenu : " + str(e)
	if float(e.get("moyenne", -1.0)) != 20.0:
		return "moyenne 20 attendue, obtenu : " + str(e)
	return ""
