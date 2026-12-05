extends RefCounted

## test du module visite guidee (convention du banc : methodes test_ qui
## renvoient "" si elles passent) : setup valide/invalide, navigation,
## surbrillance, terminaison par signal. ascii pur, typage strict,
## arbre resolu via Engine.get_main_loop() (le harnais -s n instancie
## pas les autoloads), aucune lambda multi-lignes.

var _fini: int = 0

func _on_tour_finished() -> void:
	_fini += 1

func _tg_nu() -> Control:
	return load("res://addons/mandelkrafter/ai/ui/tour_guide.gd").new() as Control

func _mk_tour() -> Dictionary:
	var root_ctl: Control = Control.new()
	root_ctl.size = Vector2(800, 600)
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		tree.root.add_child(root_ctl)
	var b1: Button = Button.new()
	b1.text = "cible 1"
	root_ctl.add_child(b1)
	var b2: Button = Button.new()
	b2.text = "cible 2"
	b2.position = Vector2(300, 200)
	root_ctl.add_child(b2)
	var tg: Control = _tg_nu()
	var steps: Array = [
		{"cible": b1, "titre": "etape un", "texte": "premiere cible"},
		{"cible": b2, "titre": "etape deux", "texte": "seconde cible"}
	]
	return {"root": root_ctl, "tg": tg, "steps": steps}

func _teardown(d: Dictionary) -> void:
	var root_ctl: Control = d.get("root") as Control
	if root_ctl != null:
		root_ctl.free()

func test_setup_racine_nulle() -> String:
	var tg: Control = _tg_nu()
	var bad: Dictionary = tg.call("setup", null, [])
	tg.free()
	if bool(bad.get("ok", true)):
		return "setup racine nulle acceptee"
	return ""

func test_setup_valide() -> String:
	var d: Dictionary = _mk_tour()
	var tg: Control = d.get("tg") as Control
	var setup_res: Dictionary = tg.call("setup", d.get("root"), d.get("steps"))
	_teardown(d)
	if not bool(setup_res.get("ok", false)):
		return "setup valide refuse : " + str(setup_res.get("error", ""))
	return ""

func test_etape_sans_cible() -> String:
	var d: Dictionary = _mk_tour()
	var tg: Control = d.get("tg") as Control
	var bad_steps: Array = [{"cible": null, "titre": "x", "texte": "y"}]
	var bad2: Dictionary = tg.call("setup", d.get("root"), bad_steps)
	_teardown(d)
	if bool(bad2.get("ok", true)):
		return "etape sans cible acceptee"
	return ""

func test_depart_etape_0() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 0:
		return "depart hors etape 0"
	return ""

func test_precedent_sous_zero() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("prev_step")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 0:
		return "precedent sous 0"
	return ""

func test_avancement() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("next_step")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 1:
		return "avancement vers 1"
	return ""

func test_depassement_derniere() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("next_step")
	tg.call("next_step")
	var idx: int = int(tg.call("step_index"))
	_teardown(d)
	if idx != 1:
		return "depassement de la derniere etape"
	return ""

func test_cible_courante() -> String:
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.call("next_step")
	var tgt: Control = tg.call("current_target") as Control
	var texte: String = "" if tgt == null else str(tgt.get("text"))
	_teardown(d)
	if tgt == null or texte != "cible 2":
		return "cible courante erronee"
	return ""

func test_signal_fin() -> String:
	_fini = 0
	var d: Dictionary = _mk_tour()
	var root_ctl: Control = d.get("root") as Control
	var tg: Control = d.get("tg") as Control
	tg.call("setup", root_ctl, d.get("steps"))
	root_ctl.add_child(tg)
	tg.call("start")
	tg.connect("tour_finished", Callable(self, "_on_tour_finished"))
	tg.call("finish")
	var compte: int = _fini
	_teardown(d)
	if compte == 0:
		return "signal tour_finished non emis"
	return ""
