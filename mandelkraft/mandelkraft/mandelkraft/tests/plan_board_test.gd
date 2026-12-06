
extends SceneTree

# Harnais headless pour PlanBoard (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/plan_board.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tache_a")
	var v: Dictionary = r.compte()
	return int(v.get("resultat", {}).get("a_faire", 0)) == 1

func _verifier_transition_valide() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tache_a")
	var a: Dictionary = r.statut("tache_a", "en_cours")
	var b: Dictionary = r.statut("tache_a", "fait")
	return bool(a.get("ok", false)) and bool(b.get("ok", false))

func _verifier_transition_invalide() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tache_a")
	r.statut("tache_a", "fait")
	var v: Dictionary = r.statut("tache_a", "en_cours")
	return not bool(v.get("ok", true))

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.ajoute("b")
	r.ajoute("c")
	r.statut("a", "en_cours")
	r.statut("a", "fait")
	var v: Dictionary = r.compte()
	return int(v.get("resultat", {}).get("fait", 0)) == 1 and int(v.get("resultat", {}).get("a_faire", 0)) == 2

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.statut("fantome", "en_cours")
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	var v: Dictionary = r.ajoute("a")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.ajoute("e" + str(i))
		i += 1
	var v: Dictionary = r.ajoute("de_trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["transition_valide", _verifier_transition_valide],
		["transition_invalide", _verifier_transition_invalide],
		["compte", _verifier_compte],
		["inconnu", _verifier_inconnu],
		["double", _verifier_double],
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
	print("planboard_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
