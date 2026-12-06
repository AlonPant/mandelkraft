
extends SceneTree

# Harnais headless pour SafeBoot (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/safeboot.gd").new()

func _verifier_go() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 100})
	return bool(v.get("resultat", {}).get("go", false))

func _verifier_fichier_absent() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": [], "version": "4.7", "quota": 100})
	return not bool(v.get("resultat", {}).get("go", true))

func _verifier_version_incompatible() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.6", "quota": 100})
	return not bool(v.get("resultat", {}).get("go", true))

func _verifier_quota_depasse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 2000})
	return not bool(v.get("resultat", {}).get("go", true))

func _verifier_motifs_cumules() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": [], "version": "4.0", "quota": 2000})
	return int((v.get("resultat", {}).get("motifs", []) as Array).size()) == 3

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 100})
	var v: Dictionary = r.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_entree_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.7.1", "quota": 1000})
	return bool(v.get("resultat", {}).get("go", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["go", _verifier_go],
		["fichier_absent", _verifier_fichier_absent],
		["version_incompatible", _verifier_version_incompatible],
		["quota_depasse", _verifier_quota_depasse],
		["motifs_cumules", _verifier_motifs_cumules],
		["journal", _verifier_journal],
		["entree_invalide", _verifier_entree_invalide],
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
	print("safeboot_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
