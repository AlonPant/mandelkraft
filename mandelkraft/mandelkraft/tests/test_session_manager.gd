extends RefCounted

## tests du gestionnaire de session : aller-retour, etat vide, repli .bak,
## checkpoints (ajout, restauration, hors bornes, rotation), purge.
## ascii pur, dossier user:// isole nettoye en debut et fin de test.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/session_manager.gd").new()

func _wipe() -> void:
	var m: RefCounted = _make()
	m.call("clear_all")

func test_aller_retour() -> String:
	_wipe()
	var m: RefCounted = _make()
	var etat: Dictionary = {"nom": "test", "onglet": 3, "note": "etat de reference"}
	var s: Dictionary = m.call("save_session", etat)
	if not bool(s.get("ok", false)):
		return "la sauvegarde devrait reussir : " + str(s.get("error", ""))
	var l: Dictionary = m.call("load_session")
	if not bool(l.get("ok", false)):
		return "le chargement devrait reussir : " + str(l.get("error", ""))
	var data: Dictionary = l.get("data", {})
	if str(data.get("nom", "")) != "test" or int(data.get("onglet", 0)) != 3:
		return "l etat recharge devrait etre identique"
	return ""

func test_etat_vide() -> String:
	_wipe()
	var m: RefCounted = _make()
	if bool((m.call("save_session", {}) as Dictionary).get("ok", true)):
		return "un etat vide devrait etre refuse"
	return ""

func test_repli_bak() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("save_session", {"version": 1})
	m.call("save_session", {"version": 2})
	var f: FileAccess = FileAccess.open("user://session_state.json", FileAccess.WRITE)
	if f == null:
		return "impossible de corrompre le fichier de session"
	f.store_string("pas du json du tout")
	f.close()
	var l: Dictionary = m.call("load_session")
	if not bool(l.get("ok", false)):
		return "le repli sur la sauvegarde devrait reussir : " + str(l.get("error", ""))
	var data: Dictionary = l.get("data", {})
	if int(data.get("version", 0)) != 1:
		return "le repli devrait restituer l ancien etat"
	return ""

func test_ckpt_ajout() -> String:
	_wipe()
	var m: RefCounted = _make()
	var a: Dictionary = m.call("add_checkpoint", "avant refactor", {"etape": 1})
	var b: Dictionary = m.call("add_checkpoint", "apres refactor", {"etape": 2})
	if not bool(a.get("ok", false)) or not bool(b.get("ok", false)):
		return "les points de reprise devraient s ajouter"
	var lst: Array = m.call("list_checkpoints")
	if (lst as Array).size() != 2:
		return "la liste devrait contenir 2 points de reprise"
	if str((lst[0] as Dictionary).get("label", "")) != "avant refactor":
		return "le premier point devrait garder son label"
	return ""

func test_ckpt_restore() -> String:
	var m: RefCounted = _make()
	var r: Dictionary = m.call("restore_checkpoint", 0)
	if not bool(r.get("ok", false)):
		return "la restauration du point 0 devrait reussir"
	var et: Dictionary = r.get("etat", {})
	if int(et.get("etape", 0)) != 1:
		return "l etat restaure devrait correspondre"
	return ""

func test_ckpt_hors_bornes() -> String:
	var m: RefCounted = _make()
	if bool((m.call("restore_checkpoint", 99) as Dictionary).get("ok", true)):
		return "un index hors bornes devrait etre refuse"
	if bool((m.call("restore_checkpoint", -1) as Dictionary).get("ok", true)):
		return "un index negatif devrait etre refuse"
	return ""

func test_ckpt_rotation() -> String:
	_wipe()
	var m: RefCounted = _make()
	for i in range(0, 12):
		m.call("add_checkpoint", "point " + str(i), {"i": i})
	var lst: Array = m.call("list_checkpoints")
	if (lst as Array).size() != 10:
		return "la liste tournante devrait etre plafonnee a 10"
	if str((lst[9] as Dictionary).get("label", "")) != "point 11":
		return "les plus anciens devraient etre evinces"
	return ""

func test_purge() -> String:
	var m: RefCounted = _make()
	var c: Dictionary = m.call("clear_all")
	if not bool(c.get("ok", false)) or int(c.get("supprimes", 0)) < 1:
		return "la purge devrait supprimer au moins un fichier"
	var l: Dictionary = m.call("load_session")
	if bool(l.get("ok", false)):
		return "apres purge, aucun chargement ne devrait reussir"
	return ""
