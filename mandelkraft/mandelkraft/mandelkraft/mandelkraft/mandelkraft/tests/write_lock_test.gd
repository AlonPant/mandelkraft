extends RefCounted

## tests headless du module writelockkit (WriteLock). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/write_lock.gd").new()

func test_acquire_release() -> String:
	var t: RefCounted = _tool()
	if t.call("acquire", "res://workspace/a.gd", "agent1") != "OK":
		return "acquire : OK attendu"
	if t.call("release", "res://workspace/a.gd", "agent1") != "OK":
		return "release : OK attendu"
	return ""

func test_double_acquire() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/b.gd", "agent1")
	var r: String = t.call("acquire", "res://workspace/b.gd", "agent1")
	if not r.begins_with("REFUS deja detenu"):
		return "double acquire : refus attendu"
	return ""

func test_conflit() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/c.gd", "agent1")
	var r: String = t.call("acquire", "res://workspace/c.gd", "agent2")
	if not r.begins_with("REFUS detenu par agent1"):
		return "conflit : refus attendu"
	return ""

func test_release_autrui() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/d.gd", "agent1")
	var r: String = t.call("release", "res://workspace/d.gd", "agent2")
	if not r.begins_with("REFUS detenu par agent1"):
		return "release autrui : refus attendu"
	return ""

func test_release_non_verrouille() -> String:
	var t: RefCounted = _tool()
	if not t.call("release", "res://workspace/e.gd", "agent1").begins_with("REFUS non verrouille"):
		return "release sans verrou : refus attendu"
	return ""

func test_release_tout() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/f1.gd", "agent9")

	t.call("acquire", "res://workspace/f2.gd", "agent9")
		t.call("acquire", "res://workspace/f3.gd", "agent8")
		var n: int = t.call("release_tout", "agent9")
		if n != 2:
			return "release_tout : 2 attendus, obtenu " + str(n)
		if str(t.call("titulaire", "res://workspace/f3.gd")) != "agent8":
			return "release_tout : verrou d autrui conserve attendu"
		return ""

func test_titulaire() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/g.gd", "agent3")
	if str(t.call("titulaire", "res://workspace/g.gd")) != "agent3":
		return "titulaire : agent3 attendu"
	if t.call("titulaire", "res://workspace/h.gd") != "":
		return "titulaire : chaine vide attendue"
	return ""

func test_args_vides() -> String:
	var t: RefCounted = _tool()
	if not t.call("acquire", "", "agent1").begins_with("REFUS"):
		return "chemin vide : refus attendu"
	if not t.call("acquire", "res://workspace/i.gd", "").begins_with("REFUS"):
		return "proprietaire vide : refus attendu"
	return ""
