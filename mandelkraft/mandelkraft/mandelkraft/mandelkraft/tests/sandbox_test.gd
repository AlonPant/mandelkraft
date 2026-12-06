extends RefCounted

## tests headless du module sandboxkit (Sandbox). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/sandbox.gd").new()

func test_workspace_ok() -> String:
	var t: RefCounted = _tool()
	if not t.call("autorise", "res://workspace/subproject_lab/m1/x.gd"):
		return "workspace : autorise attendu"
	return ""

func test_ia_ok() -> String:
	var t: RefCounted = _tool()
	if not t.call("autorise", "user://ia/souvenirs/a.json"):
		return "user://ia : autorise attendu"
	return ""

func test_refus_res() -> String:
	var t: RefCounted = _tool()
	if t.call("autorise", "res://main.gd"):
		return "res:// hors workspace : refus attendu"
	return ""

func test_refus_absolu() -> String:
	var t: RefCounted = _tool()
	if t.call("autorise", "C:/Windows/system32/x.dll"):
		return "chemin absolu : refus attendu"
	if t.call("autorise", "/etc/passwd"):
		return "chemin unix absolu : refus attendu"
	return ""

func test_refus_remontee() -> String:
	var t: RefCounted = _tool()
	if t.call("autorise", "res://workspace/../main.gd"):
		return "remontee .. : refus attendue"
	return ""

func test_normalise() -> String:
	var t: RefCounted = _tool()
	if str(t.call("normalise", "res://workspace//a//b.gd")) != "res://workspace/a/b.gd":
		return "normalise : doubles slashes attendus fondus"
	return ""

func test_mission() -> String:
	var t: RefCounted = _tool()
	var ok: Dictionary = t.call("verifie_mission", "res://workspace/subproject_lab/m7/x.gd", "m7")
	if not bool(ok.get("ok", false)):
		return "mission : autorise attendu"
	var ko: Dictionary = t.call("verifie_mission", "res://workspace/subproject_lab/m8/x.gd", "m7")
	if bool(ko.get("ok", true)):
		return "mission : autre mission refusee attendue"
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var ok: Dictionary = t.call("verifie", "res://workspace/a.gd")
	if not str(t.call("report", ok)).begins_with("sandbox : res://"):
		return "report ok : inattendu"
	var ko: Dictionary = t.call("verifie", "res://main.gd")
	if not str(t.call("report", ko)).begins_with("sandbox : REFUS"):
		return "report refus : inattendu"
	return ""
