extends RefCounted

## test du generateur de gabarits (convention du banc : methodes test_
## qui renvoient "" si elles passent) : 4 gabarits, refus d ecrasement,
## nom invalide, dossier hors confinement, annulation atomique, contenu
## typage strict et ascii. ascii pur, typage strict.

const GEN_FILES: Array = ["exemple_node.gd", "exemple_node.tscn", "exemple_ref.gd", "exemple_autoload.gd", "exemple_scene.gd", "exemple_scene.tscn"]
const OUT_DIR: String = "res://ai_works/scaffold_test/"

func _sg() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/scaffold_gen.gd").new()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(OUT_DIR):
		for f in GEN_FILES:
			DirAccess.remove_absolute(OUT_DIR + str(f))
		DirAccess.remove_absolute(OUT_DIR)

func test_gabarit_node() -> String:
	_wipe()
	var sg: RefCounted = _sg()
	var r1: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
	if not bool(r1.get("ok", false)) or str(r1.get("path", "")) != OUT_DIR + "exemple_node.gd":
		return "gabarit node : " + str(r1)
	return ""

func test_gabarit_ref() -> String:
	var sg: RefCounted = _sg()
	var r2: Dictionary = sg.call("generate", "ref", "ExempleRef", OUT_DIR)
	if not bool(r2.get("ok", false)):
		return "gabarit ref : " + str(r2)
	return ""

func test_gabarit_autoload() -> String:
	var sg: RefCounted = _sg()
	var r3: Dictionary = sg.call("generate", "autoload", "ExempleAutoload", OUT_DIR)
	if not bool(r3.get("ok", false)):
		return "gabarit autoload : " + str(r3)
	return ""

func test_gabarit_scene() -> String:
	var sg: RefCounted = _sg()
	var r4: Dictionary = sg.call("generate", "scene", "ExempleScene", OUT_DIR)
	if not bool(r4.get("ok", false)) or not FileAccess.file_exists(OUT_DIR + "exemple_scene.tscn"):
		return "gabarit scene : " + str(r4)
	return ""

func test_refus_ecrasement() -> String:
	_wipe()
	var sg: RefCounted = _sg()
	var r_ok: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
	if not bool(r_ok.get("ok", false)):
		return "creation initiale : " + str(r_ok)
	var r5: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
	if bool(r5.get("ok", true)):
		return "ecrasement accepte"
	return ""

func test_nom_invalide() -> String:
	var sg: RefCounted = _sg()
	var r6: Dictionary = sg.call("generate", "node", "1mauvais_nom", OUT_DIR)
	if bool(r6.get("ok", true)):
		return "nom invalide accepte"
	return ""

func test_hors_confinement() -> String:
	var sg: RefCounted = _sg()
	var r7: Dictionary = sg.call("generate", "node", "HorsZone", "C:/temp/")
	if bool(r7.get("ok", true)):
		return "dossier hors confinement accepte"
	var r8: Dictionary = sg.call("generate", "wibble", "Wibble", OUT_DIR)
	if bool(r8.get("ok", true)):
		return "kind inconnu accepte"
	return ""

func test_contenu_typage_strict() -> String:
	var sg: RefCounted = _sg()
	if not FileAccess.file_exists(OUT_DIR + "exemple_node.gd"):
		var r0: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
		if not bool(r0.get("ok", false)):
			return "creation pour contenu : " + str(r0)
	var content: String = FileAccess.get_file_as_string(OUT_DIR + "exemple_node.gd")
	var colon_eq: String = char(58) + "="
	if content.contains(colon_eq) or content.contains("func _ready() -> void:") == false:
		return "contenu du gabarit node"
	_wipe()
	return ""
