extends RefCounted

const DIR_ESSAI: String = "user://tmp_tscnkit_test/"

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR_ESSAI):
		var dir: DirAccess = DirAccess.open(DIR_ESSAI)
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir():
				DirAccess.remove_absolute(DIR_ESSAI + nom)
			nom = dir.get_next()
		dir.list_dir_end()
		DirAccess.remove_absolute(DIR_ESSAI)

func test_gen_scene_valide() -> String:
	_wipe()
	var g: TscnGen = TscnGen.new()
	var texte: String = g.gen_scene("Node2D", "MaScene", "")
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene simple devrait etre valide : " + str(v.get("erreurs", []))
	_wipe()
	return ""

func test_gen_avec_script() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = g.gen_scene("Control", "UiScene", "res://ui/main_ctrl.gd")
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene avec script devrait etre valide"
	if int(v["ext"]) != 1:
		return "un ext_resource attendu"
	return ""

func test_gen_avec_enfant() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = g.gen_avec_enfant("Node2D", "MaScene", "Sprite2D", "Poussin")
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene avec enfant devrait etre valide"
	if int(v["nodes"]) != 2:
		return "deux noeuds attendus"
	return ""

func test_gen_spec() -> String:
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Sprite2D", "nom": "Un"}, {"type": "Timer", "nom": "Horloge"}]}
	var texte: String = g.gen_spec(spec)
	if texte == "":
		return "spec simple devrait produire une scene"
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "spec devrait etre valide : " + str(v.get("erreurs", []))
	if int(v["nodes"]) != 3:
		return "trois noeuds attendus"
	return ""

func test_gen_spec_script() -> String:
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Control", "nom": "Ui", "script": "res://ui/ctrl.gd"}
	var texte: String = g.gen_spec(spec)
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "spec avec script devrait etre valide"
	if not texte.contains("ExtResource"):
		return "script non attache"
	return ""

func test_gen_spec_invalide() -> String:
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Truc", "nom": "Un"}]}
	if g.gen_spec(spec) != "":
		return "type enfant inconnu devrait etre refuse"
	var spec2: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Timer", "nom": "A B"}]}
	if g.gen_spec(spec2) != "":
		return "nom enfant avec espace devrait etre refuse"
	return ""

func test_gen_sub() -> String:
	var g: TscnGen = TscnGen.new()
	var props: Dictionary = {"size": "Vector2(10, 20)"}
	var texte: String = g.gen_avec_sub("RigidBody2D", "Boite", "shape", "RectangleShape2D", props)
	if texte == "":
		return "sub_resource valide devrait produire une scene"
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene avec sub devrait etre valide : " + str(v.get("erreurs", []))
	if int(v["sub"]) != 1:
		return "une sub_resource attendue"
	if not texte.contains("SubResource(\"1_sub\")"):
		return "reference SubResource attendue"
	return ""

func test_gen_sub_invalide() -> String:
	var g: TscnGen = TscnGen.new()
	var props: Dictionary = {}
	if g.gen_avec_sub("Node2D", "S", "shape", "TrucShape", props) != "":
		return "type sub inconnu devrait etre refuse"
	if g.gen_avec_sub("Node2D", "S", "ma prop", "Curve", props) != "":
		return "propriete avec espace devrait etre refusee"
	return ""

func test_validate_sub_inconnu() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = "[gd_scene load_steps=2 format=3]\n\n[sub_resource type=\"Truc\" id=\"1\"]\n\n[node name=\"S\" type=\"Node2D\"]\n\n"
	var v: Dictionary = g.validate(texte)
	if bool(v.get("ok", true)):
		return "sub_resource de type inconnu devrait etre signalee"
	return ""

func test_validate_racine_avec_parent() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = "[gd_scene load_steps=1 format=3]\n\n[node name=\"S\" type=\"Node2D\" parent=\".\"]\n\n"
	var v: Dictionary = g.validate(texte)
	if bool(v.get("ok", true)):
		return "racine avec parent devrait etre signalee"
	return ""

func test_write_roundtrip() -> String:
	_wipe()
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Timer", "nom": "Horloge"}]}
	var texte: String = g.gen_spec(spec)
	var r: Dictionary = g.write_scene(DIR_ESSAI + "s.tscn", texte)
	if not bool(r.get("ok", false)):
		return "write_scene devrait reussir : " + String(r.get("error", ""))
	var f: FileAccess = FileAccess.open(DIR_ESSAI + "s.tscn", FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if lu != texte:
		return "contenu relu different"
	var r2: Dictionary = g.write_scene(DIR_ESSAI + "s.tscn", texte)
	if bool(r2.get("ok", true)):
		return "ecrasement devrait etre refuse"
	_wipe()
	return ""
