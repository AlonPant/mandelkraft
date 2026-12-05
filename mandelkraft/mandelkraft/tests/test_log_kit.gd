extends RefCounted

## tests du LogKit : ecriture, niveaux, filtre, rotation, lecture,
## persistance. fichier de journal dedie, supprime a chaque test.

const TMP_LOG: String = "user://tmp_logkit_test_journal.log"

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/core/log_kit.gd").new()
	k.set("log_path", TMP_LOG)
	k.call("clear")
	return k

func test_write_et_ring() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("write", "info", "demarrage du banc")
	if not bool(r.get("ok", false)) or bool(r.get("filtre", true)):
		return "l ecriture info devrait aboutir sans filtre"
	if int(k.call("entry_count")) != 1:
		return "le tampon devrait contenir 1 entree"
	var e: Dictionary = r.get("entree", {})
	if str(e.get("niveau", "")) != "info" or str(e.get("msg", "")) != "demarrage du banc":
		return "l entree devrait conserver le niveau et le message"
	if int(e.get("thread", -1)) < 0:
		return "l entree devrait porter un identifiant de thread"
	k.call("clear")
	return ""

func test_niveau_inconnu() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("write", "critique", "test")
	if bool(r.get("ok", true)):
		return "un niveau inconnu devrait etre refuse"
	if not str(r.get("error", "")).contains("niveau inconnu"):
		return "l erreur devrait nommer le probleme"
	k.call("clear")
	return ""

func test_filtre_niveau() -> String:
	var k: RefCounted = _make_kit()
	k.set("min_level", 2)
	var r: Dictionary = k.call("write", "debug", "bruit")
	if not bool(r.get("ok", false)) or not bool(r.get("filtre", false)):
		return "un debug sous le niveau minimal devrait etre filtre"
	if int(k.call("entry_count")) != 0:
		return "une entree filtree ne devrait pas entrer dans le tampon"
	var r2: Dictionary = k.call("write", "warning", "alerte")
	if bool(r2.get("filtre", true)):
		return "un warning au niveau minimal devrait passer"
	k.call("clear")
	return ""

func test_rotation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 505:
		k.call("write", "info", "ligne " + str(i))
		i += 1
	if int(k.call("entry_count")) != 500:
		return "le tampon circulaire devrait plafonner a 500"
	var dernieres: Array = k.call("read", "info", 1)
	if dernieres.size() != 1 or not str((dernieres[0] as Dictionary).get("msg", "")).contains("ligne 504"):
		return "la derniere entree devrait etre conservee"
	k.call("clear")
	return ""

func test_lecture() -> String:
	var k: RefCounted = _make_kit()
	k.call("write", "debug", "un")
	k.call("write", "warning", "deux")
	k.call("write", "error", "trois")
	var tous: Array = k.call("read", "debug", 10)
	if tous.size() != 3:
		return "la lecture debug devrait rendre 3 entrees"
	var graves: Array = k.call("read", "warning", 10)
	if graves.size() != 2:
		return "la lecture warning devrait rendre 2 entrees"
	var une: Array = k.call("read", "error", 10)
	if une.size() != 1 or str((une[0] as Dictionary).get("msg", "")) != "trois":
		return "la lecture error devrait rendre la bonne entree"
	k.call("clear")
	return ""

func test_persistance() -> String:
	var k: RefCounted = _make_kit()
	k.call("write", "info", "premiere")
	k.call("write", "info", "seconde")
	if not FileAccess.file_exists(TMP_LOG):
		return "le fichier de journal devrait exister apres ecriture"
	var f: FileAccess = FileAccess.open(TMP_LOG, FileAccess.READ)
	if f == null:
		return "le fichier de journal devrait etre lisible"
	var contenu: String = f.get_as_text()
	f.close()
	if not contenu.contains("premiere") or not contenu.contains("seconde"):
		return "les deux entrees devraient etre persistees en append"
	if not contenu.contains("niveau"):
		return "chaque ligne devrait etre un objet JSON structure"
	k.call("clear")
	if FileAccess.file_exists(TMP_LOG):
		return "clear devrait supprimer le fichier de journal"
	return ""
