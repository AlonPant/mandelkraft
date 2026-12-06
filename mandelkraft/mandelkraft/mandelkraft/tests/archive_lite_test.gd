
extends SceneTree

# Harnais headless pour ArchiveLite (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/archive_lite.gd").new()

func _verifier_range() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.range("rapport", "contenu")
	return bool(v.get("ok", false))

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.range("rapport", "contenu")
	var v: Dictionary = r.lit("rapport")
	return str(v.get("resultat", {}).get("contenu", "")) == "contenu"

func _verifier_purge_age() -> bool:
	var r: Object = _fabriquer()
	r.range("vieux", "a")
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.purge(50)
	return int(v.get("resultat", {}).get("supprimes", 0)) == 1

func _verifier_purge_recent() -> bool:
	var r: Object = _fabriquer()
	r.range("vieux", "a")
	var h: Object = r._horloge
	h.avance(100)
	r.range("recent", "b")
	r.purge(50)
	var v: Dictionary = r.lit("recent")
	return bool(v.get("ok", false))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.range("e" + str(i), "x")
		i += 1
	var v: Dictionary = r.range("de_trop", "x")
	return not bool(v.get("ok", true))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_taille() -> bool:
	var r: Object = _fabriquer()
	var longue: String = ""
	var i: int = 0
	while i <= 500:
		longue += "x"
		i += 1
	var v: Dictionary = r.range("longue", longue)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["range", _verifier_range],
		["lit", _verifier_lit],
		["purge_age", _verifier_purge_age],
		["purge_recent", _verifier_purge_recent],
		["plafond", _verifier_plafond],
		["inconnu", _verifier_inconnu],
		["taille", _verifier_taille],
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
	print("archivelite_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
