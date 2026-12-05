extends RefCounted
## tests de PathGuard : confinement simple, remontee refusee, hors racines,
## protection de project.godot. aucun disque, aucun reseau.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/path_guard.gd").new()

func test_confinement_ok() -> String:
	var m: RefCounted = _make()
	if not bool(m.call("is_confined", "res://workspace/x.gd", PackedStringArray(["res://"]))):
		return "un chemin sous res:// devrait etre confine"
	return ""

func test_remontee_refusee() -> String:
	var m: RefCounted = _make()
	if bool(m.call("is_confined", "res://../secret.txt", PackedStringArray(["res://"]))):
		return "une remontee par .. devrait etre refusee"
	if bool(m.call("is_confined", "res://a/../../secret.txt", PackedStringArray(["res://"]))):
		return "une double remontee devrait etre refusee"
	return ""

func test_hors_racines() -> String:
	var m: RefCounted = _make()
	if bool(m.call("is_confined", "user://autre/x.txt", PackedStringArray(["res://", "user://ia/"]))):
		return "un chemin hors des racines devrait etre refuse"
	if not bool(m.call("is_confined", "user://ia/souvenirs/x.json", PackedStringArray(["res://", "user://ia/"]))):
		return "un chemin sous user://ia/ devrait etre confine"
	return ""

func test_protection_project() -> String:
	var m: RefCounted = _make()
	var roots: PackedStringArray = PackedStringArray(["res://"])
	var r1: Dictionary = m.call("check_write", "res://project.godot", roots)
	if bool(r1.get("ok", true)):
		return "project.godot devrait etre protege"
	var r2: Dictionary = m.call("check_write", "res://.godot/cache.txt", roots)
	if bool(r2.get("ok", true)):
		return "le dossier .godot devrait etre protege"
	var r3: Dictionary = m.call("check_write", "res://scripts/x.gd", roots)
	if not bool(r3.get("ok", false)):
		return "un script ordinaire devrait passer : " + str(r3.get("error", ""))
	return ""
