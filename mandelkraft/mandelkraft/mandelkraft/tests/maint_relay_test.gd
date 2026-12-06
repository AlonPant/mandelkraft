
extends SceneTree

# Harnais headless pour MaintRelay (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/maint_relay.gd").new()

func _verifier_depose() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.depose("jules", "message")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("taille", 0)) == 1

func _verifier_prend_fifo() -> bool:
	var r: Object = _fabriquer()
	r.depose("a", "premier")
	r.depose("b", "second")
	var v: Dictionary = r.prend()
	return str(v.get("resultat", {}).get("texte", "")) == "premier"

func _verifier_purge_age() -> bool:
	var r: Object = _fabriquer()
	r.depose("a", "vieux")
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.purge(50)
	return int(v.get("resultat", {}).get("supprimes", 0)) == 1

func _verifier_message_recent() -> bool:
	var r: Object = _fabriquer()
	r.depose("a", "vieux")
	var h: Object = r._horloge
	h.avance(100)
	r.depose("b", "recent")
	r.purge(50)
	var v: Dictionary = r.prend()
	return str(v.get("resultat", {}).get("texte", "")) == "recent"

func _verifier_file_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.prend()
	return not bool(v.get("ok", true))

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.depose("", "x")
	var b: Dictionary = r.depose("a", "")
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.depose("a", "m" + str(i))
		i += 1
	var v: Dictionary = r.depose("a", "de trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["depose", _verifier_depose],
		["prend_fifo", _verifier_prend_fifo],
		["purge_age", _verifier_purge_age],
		["message_recent", _verifier_message_recent],
		["file_vide", _verifier_file_vide],
		["invalide", _verifier_invalide],
		["plafond", _verifier_plafond],
		["self_test", _verifier_self_test],
	]
	var echecs: int = 0
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("maintrelay_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
