extends RefCounted

## tests du DeltaSerializer : instantane + delta complet, tag invalide,
## aller-retour persistance, delta inconnu, rotation du plafond,
## suppression. dossier dedie user://tmp_deltakit_test/, purge a chaque
## test.

const TMP_DIR: String = "user://tmp_deltakit_test"

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/core/delta_serializer.gd").new()
	k.set("deltas_dir", TMP_DIR + "/deltas")
	_purge()
	return k

func _purge() -> void:
	if DirAccess.dir_exists_absolute(TMP_DIR):
		DirAccess.remove_absolute(TMP_DIR)

func _write(nom: String, contenu: String) -> void:
	var chemin: String = TMP_DIR + "/projet/" + nom
	var parent: String = chemin.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f != null:
		f.store_string(contenu)
		f.close()

func test_snapshot_et_delta() -> String:
	var k: RefCounted = _make_kit()
	_write("a.gd", "un")
	_write("b.json", "deux")
	var avant: Dictionary = k.call("snapshot", TMP_DIR + "/projet")
	if avant.size() != 2:
		return "l instantane initial devrait contenir 2 fichiers"
	_write("a.gd", "un modifie")
	_write("c.gd", "trois")
	DirAccess.remove_absolute(TMP_DIR + "/projet/b.json")
	var apres: Dictionary = k.call("snapshot", TMP_DIR + "/projet")
	var del: Dictionary = k.call("delta", avant, apres)
	if (del.get("added", []) as Array).size() != 1:
		return "le delta devrait compter 1 ajout (c.gd)"
	if (del.get("removed", []) as Array).size() != 1:
		return "le delta devrait compter 1 suppression (b.json)"
	if (del.get("changed", []) as Array).size() != 1:
		return "le delta devrait compter 1 modification (a.gd)"
	_purge()
	return ""

func test_tag_invalide() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("save_delta", "", {}, {})
	if bool(r.get("ok", true)):
		return "un tag vide devrait etre refuse"
	var r2: Dictionary = k.call("save_delta", "../sneak", {}, {})
	if bool(r2.get("ok", true)):
		return "un tag avec remontee de chemin devrait etre refuse"
	_purge()
	return ""

func test_aller_retour() -> String:
	var k: RefCounted = _make_kit()
	var snap: Dictionary = {"a.gd": "AAAA"}
	var del: Dictionary = {"added": ["a.gd"], "removed": [], "changed": []}
	var r: Dictionary = k.call("save_delta", "essai", snap, del)
	if not bool(r.get("ok", false)):
		return "la sauvegarde d un delta valide devrait aboutir"
	var l: Dictionary = k.call("load_delta", "essai")
	if not bool(l.get("ok", false)):
		return "le delta enregistre devrait etre rechargeable"
	var d: Dictionary = l.get("delta", {})
	if str(d.get("tag", "")) != "essai":
		return "le delta recharge devrait conserver son tag"
	if (d.get("added", []) as Array).size() != 1:
		return "le delta recharge devrait conserver sa liste added"
	if (d.get("snap", {}) as Dictionary).size() != 1:
		return "le delta recharge devrait conserver son instantane"
	_purge()
	return ""

func test_inconnu() -> String:
	var k: RefCounted = _make_kit()
	var l: Dictionary = k.call("load_delta", "nimporte")
	if bool(l.get("ok", true)):
		return "un delta inconnu devrait rendre une erreur"
	if not str(l.get("error", "")).contains("inconnu"):
		return "l erreur devrait nommer le probleme"
	_purge()
	return ""

func test_rotation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 34:
		var tag: String = "t" + str(i)
		if i < 10:
			tag = "t0" + str(i)
		var r: Dictionary = k.call("save_delta", tag, {}, {})
		if not bool(r.get("ok", false)):
			return "le delta " + tag + " devrait etre enregistre"
		i += 1
	if int(k.call("count")) != 32:
		return "le plafond de 32 deltas devrait etre respecte"
	var tags: Array = k.call("list_deltas")
	if str(tags[0]) != "t02":
		return "la rotation devrait retirer les tags les plus anciens d abord (t02 reste premier)"
	_purge()
	return ""

func test_suppression() -> String:
	var k: RefCounted = _make_kit()
	k.call("save_delta", "cible", {}, {})
	if not bool(k.call("remove_delta", "cible")):
		return "la suppression d un delta existant devrait reussir"
	if bool(k.call("remove_delta", "cible")):
		return "la suppression d un delta deja supprime devrait echouer"
	if int(k.call("count")) != 0:
		return "le dossier devrait etre vide apres suppression"
	_purge()
	return ""
