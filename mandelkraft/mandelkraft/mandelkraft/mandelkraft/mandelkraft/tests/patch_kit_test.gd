extends RefCounted
## tests de PatchKit : application valide, refus sans ecriture si le
## contexte differe, previsualisation sans ecriture, sauvegarde prealable.
## moteur DiffEngine et faux SelfMod injectes (aucun autoload).

const TMP_FILE: String = "user://tmp_patch_kit_test.gd"
const ORIGINAL: String = "var a: int = 1\nvar b: int = 2\nvar c: int = 3\n"
const VALID_PATCH: String = "@@ -1,3 +1,3 @@\n var a: int = 1\n-var b: int = 2\n+var b: int = 20\n var c: int = 3\n"
const BAD_PATCH: String = "@@ -1,3 +1,3 @@\n var a: int = 1\n-var zzz: int = 999\n+var b: int = 20\n var c: int = 3\n"

func _fresh() -> RefCounted:
	var pk: RefCounted = load("res://addons/mandelkrafter/ai/tools/patch_kit.gd").new()
	pk.set("engine", load("res://addons/mandelkrafter/ai/tools/diff_engine.gd").new())
	var wf: FileAccess = FileAccess.open(TMP_FILE, FileAccess.WRITE)
	wf.store_string(ORIGINAL)
	wf.close()
	return pk

func _clean() -> void:
	DirAccess.remove_absolute(TMP_FILE)

func test_apply_unified_valide() -> String:
	var pk: RefCounted = _fresh()
	var r: Dictionary = pk.call("apply_unified", TMP_FILE, VALID_PATCH)
	if not bool(r.get("ok", false)):
		_clean()
		return "patch valide attendu ok : " + str(r.get("error", ""))
	var content: String = FileAccess.get_file_as_string(TMP_FILE)
	_clean()
	if not content.contains("var b: int = 20"):
		return "la ligne modifiee devrait etre ecrite"
	return ""

func test_refus_sans_ecriture() -> String:
	var pk: RefCounted = _fresh()
	var r: Dictionary = pk.call("apply_unified", TMP_FILE, BAD_PATCH)
	if bool(r.get("ok", false)):
		_clean()
		return "un patch au contexte faux devrait etre refuse"
	var content: String = FileAccess.get_file_as_string(TMP_FILE)
	_clean()
	if content != ORIGINAL:
		return "le fichier devrait rester intact apres un refus"
	return ""

func test_preview_sans_ecriture() -> String:
	var pk: RefCounted = _fresh()
	var p: Dictionary = pk.call("preview", TMP_FILE, VALID_PATCH)
	var content: String = FileAccess.get_file_as_string(TMP_FILE)
	_clean()
	if not bool(p.get("ok", false)):
		return "previsualisation attendue ok : " + str(p.get("error", ""))
	if content != ORIGINAL:
		return "la previsualisation ne devrait rien ecrire"
	if int(p.get("added", -1)) != 1 or int(p.get("removed", -1)) != 1:
		return "stats attendues +1/-1, obtenu : " + str(p)
	if not str(p.get("texte", "")).contains("var b: int = 20"):
		return "le texte patche devrait contenir la modification"
	return ""

func test_sauvegarde_prealable() -> String:
	var pk: RefCounted = _fresh()
	var src: String = "extends RefCounted\nvar last_target: String = \"\"\nfunc make_backup(target: String) -> Dictionary:\n\tlast_target = target\n\treturn {\"ok\": true, \"backup\": \"user://fake.bak\"}\n"
	var g: GDScript = GDScript.new()
	g.source_code = src
	g.reload()
	var selfmod: RefCounted = g.new()
	pk.set("selfmod", selfmod)
	var r: Dictionary = pk.call("apply_unified", TMP_FILE, VALID_PATCH)
	_clean()
	if not bool(r.get("ok", false)):
		return "application attendue ok : " + str(r.get("error", ""))
	if str(r.get("backup", "")) != "user://fake.bak":
		return "la sauvegarde prealable devrait etre signalee : " + str(r)
	return ""
