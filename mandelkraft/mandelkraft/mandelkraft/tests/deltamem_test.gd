extends SceneTree

# Harnais headless pour DeltaMem (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/delta_mem.gd").new()

func _verifier_pack() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({"a": 1}, {"a": 2, "b": 3})
	return bool(p.get("ok", false))

func _verifier_roundtrip() -> bool:
	var d: Object = _fabriquer()
	var base: Dictionary = {"a": 1, "b": 2}
	var etat: Dictionary = {"a": 1, "b": 3, "c": 4}
	var p: Dictionary = d.pack(base, etat)
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var u: Dictionary = d.unpack(base, delta)
	var recon: Dictionary = (u.get("resultat", {}) as Dictionary).get("etat", {}) as Dictionary
	return recon.get("b", 0) == 3 and recon.get("c", 0) == 4

func _verifier_suppression() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({"a": 1, "b": 2}, {"a": 1})
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var u: Dictionary = d.unpack({"a": 1, "b": 2}, delta)
	var recon: Dictionary = (u.get("resultat", {}) as Dictionary).get("etat", {}) as Dictionary
	return not recon.has("b")

func _verifier_coherence() -> bool:
	var d: Object = _fabriquer()
	var base: Dictionary = {"a": 1}
	var etat: Dictionary = {"a": 2}
	var p: Dictionary = d.pack(base, etat)
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var c: Dictionary = d.verifier_coherence(base, etat, delta)
	return bool(c.get("ok", false))

func _verifier_delta_mal_forme() -> bool:
	var d: Object = _fabriquer()
	var u: Dictionary = d.unpack({"a": 1}, {"rien": true})
	return not bool(u.get("ok", true))

func _verifier_cle_invalide() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({}, {"a b": 1})
	return not bool(p.get("ok", true))

func _verifier_rapport() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({"a": 1, "b": 2}, {"a": 1, "b": 3, "c": 4})
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var r: Dictionary = d.rapport(delta)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 2 and int(res.get("modifies", 0)) == 1

func _verifier_self_test() -> bool:
	var d: Object = _fabriquer()
	var st: Dictionary = d.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["pack", _verifier_pack],
		["roundtrip", _verifier_roundtrip],
		["suppression", _verifier_suppression],
		["coherence", _verifier_coherence],
		["delta_mal_forme", _verifier_delta_mal_forme],
		["cle_invalide", _verifier_cle_invalide],
		["rapport", _verifier_rapport],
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
	print("deltamem_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
