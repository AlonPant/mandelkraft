
extends SceneTree

# Harnais headless pour LineWrap (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/line_wrap.gd").new()

func _verifier_replie_aux_espaces() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("un deux trois quatre", 8)
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]) == "un deux" and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_mot_coupe() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("abcdefghij", 4)
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]) == "abcd" and str(lignes[1]) == "efgh" and str(lignes[2]) == "ij"

func _verifier_ligne_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("a\n\nb", 10)
	return int(v.get("resultat", {}).get("total", 0)) == 4

func _verifier_largeur_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("texte", 2)
	return not bool(v.get("ok", true))

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compte("un deux trois quatre", 8)
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_une_seule_ligne() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("court", 10)
	return int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("", 10)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["replie_aux_espaces", _verifier_replie_aux_espaces],
		["mot_coupe", _verifier_mot_coupe],
		["ligne_vide", _verifier_ligne_vide],
		["largeur_invalide", _verifier_largeur_invalide],
		["compte", _verifier_compte],
		["une_seule_ligne", _verifier_une_seule_ligne],
		["texte_vide", _verifier_texte_vide],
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
	print("linewrap_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
