extends RefCounted

const DIR_ESSAI: String = "user://tmp_scenekit_test/"

func _arbre() -> Node:
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	var n2d: Node2D = Node2D.new()
	n2d.set("name", "Sprite")
	n2d.position = Vector2(3, 4)
	racine.add_child(n2d)
	var n3d: Node3D = Node3D.new()
	n3d.set("name", "Mesh")
	n3d.position = Vector3(1, 2, 3)
	racine.add_child(n3d)
	var ctrl: Control = Control.new()
	ctrl.set("name", "Panneau")
	ctrl.size = Vector2(100, 50)
	n2d.add_child(ctrl)
	return racine

func test_inspect_node2d() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var info: Dictionary = insp.inspect_node(racine.get_child(0))
	if String(info["classe"]) != "Node2D":
		return "classe attendue Node2D"
	var props: Dictionary = info["proprietes"]
	if not String(props["position"]).contains("3"):
		return "position Node2D non extraite"
	racine.free()
	return ""

func test_inspect_bouton() -> String:
	var btn: Button = Button.new()
	btn.set("name", "Bouton")
	var insp: SceneInspector = SceneInspector.new()
	var info: Dictionary = insp.inspect_node(btn)
	var props: Dictionary = info["proprietes"]
	if int(props["focus_mode"]) == 0 and int(props["focus_mode"]) != int(btn.focus_mode):
		return "focus_mode incoherent"
	if bool(info["script"]):
		return "aucun script attendu"
	btn.free()
	return ""

func test_parcours_stats() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var stats: Dictionary = insp.parcours(racine)
	if int(stats["total"]) != 4:
		return "total attendu 4, obtenu " + str(int(stats["total"]))
	if int(stats["profondeur_max"]) != 2:
		return "profondeur max attendue 2"
	racine.free()
	return ""

func test_profondeur_de() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var sprite: Node = racine.get_child(0)
	var panneau: Node = sprite.get_child(0)
	if insp.profondeur_de(racine, racine) != 0:
		return "profondeur racine attendue 0"
	if insp.profondeur_de(racine, panneau) != 2:
		return "profondeur panneau attendue 2"
	var orphelin: Node = Node.new()
	if insp.profondeur_de(racine, orphelin) != -1:
		return "noeud hors arbre devrait renvoyer -1"
	orphelin.free()
	racine.free()
	return ""

func test_noms_dupliques() -> String:
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	var a: Node = Node.new()
	a.set("name", "Twin")
	racine.add_child(a)
	var b: Node = Node.new()
	b.set("name", "Twin")
	racine.add_child(b)
	var c: Node = Node.new()
	c.set("name", "Unique")
	racine.add_child(c)
	var insp: SceneInspector = SceneInspector.new()
	var res: Array = insp.noms_dupliques(racine)
	if res.size() != 1:
		return "un nom duplique attendu, obtenus " + str(res.size())
	if not String(res[0]).contains("Twin"):
		return "duplique attendu Twin"
	racine.free()
	return ""

func test_scripts_attaches() -> String:
	DirAccess.make_dir_recursive_absolute(DIR_ESSAI)
	var f: FileAccess = FileAccess.open(DIR_ESSAI + "scr.gd", FileAccess.WRITE)
	f.store_string("extends Node\n")
	f.close()
	var scr: Resource = load(DIR_ESSAI + "scr.gd")
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	var enfant: Node = Node.new()
	enfant.set("name", "Equipe")
	if scr != null:
		enfant.set_script(scr)
	racine.add_child(enfant)
	var insp: SceneInspector = SceneInspector.new()
	var res: Array = insp.scripts_attaches(racine)
	if scr == null:
		if res.size() != 0:
			return "sans script charge, aucun attendu"
		enfant.free()
		racine.free()
		return ""
	if res.size() != 1:
		return "un script attache attendu, obtenus " + str(res.size())
	if not String(res[0]).contains("Equipe"):
		return "script attache attendu sur Equipe"
	enfant.free()
	racine.free()
	return ""

func test_enfants_nombreux() -> String:
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	for i: int in range(3):
		var e: Node = Node.new()
		e.set("name", "E" + str(i))
		racine.add_child(e)
	var insp: SceneInspector = SceneInspector.new()
	var res: Array = insp.enfants_nombreux(racine, 2)
	if res.size() != 1:
		return "racine devrait etre signalee avec seuil 2"
	var info: Dictionary = res[0]
	if int(info["enfants"]) != 3:
		return "trois enfants attendus"
	racine.free()
	return ""

func test_cherche_par_nom() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var trouves: Array = insp.cherche(racine, "pan", "")
	if trouves.size() != 1:
		return "recherche par nom attendue 1 resultat"
	racine.free()
	return ""

func test_export_json() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var texte: String = insp.export_json(racine)
	var parse: Variant = JSON.parse_string(texte)
	if parse == null:
		return "export json devrait etre parsable"
	var doc: Dictionary = parse
	if not doc.has("stats") or not doc.has("racine"):
		return "sections stats et racine attendues"
	racine.free()
	return ""

func test_racine_nulle() -> String:
	var insp: SceneInspector = SceneInspector.new()
	if insp.profondeur_de(null, null) != -1:
		return "profondeur nulle attendue -1"
	if not insp.noms_dupliques(null).is_empty():
		return "dupliques nuls attendus vides"
	if insp.export_json(null) != "{}":
		return "json nul attendu vide"
	return ""
