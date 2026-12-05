class_name TourGuide
extends Control

## visite guidee de l IDE : surbrillance du noeud cible, bulle explicative,
## navigation suivant / precedent / terminer. ascii pur, typage strict.
## usage : setup(root, steps) puis start() ; steps = Array de Dictionary
## {"cible": Control, "titre": String, "texte": String}.

signal tour_finished

const BORDER: Color = Color(1.0, 0.55, 0.15)
const DIM: Color = Color(0.0, 0.0, 0.0, 0.35)
const BOX_SIZE: Vector2i = Vector2i(380, 190)

var _root: Control = null
var _steps: Array = []
var _index: int = -1
var _dim: ColorRect = null
var _box: PanelContainer = null
var _title_lbl: Label = null
var _text_lbl: Label = null
var _pos_lbl: Label = null
var _prev_btn: Button = null
var _next_btn: Button = null
var _fin_btn: Button = null

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var mouse_filter = Control.MOUSE_FILTER_STOP
	_dim = ColorRect.new()
	_dim.color = DIM
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_build_box()

func _build_box() -> void:
	_box = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.11, 0.15, 0.97)
	sb.border_color = BORDER
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12.0)
	_box.add_theme_stylebox_override("panel", sb)
	_box.custom_minimum_size = Vector2(BOX_SIZE.x, 0)
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_box)
	var vbox: VBoxContainer = VBoxContainer.new()
	_box.add_child(vbox)
	_title_lbl = Label.new()
	_title_lbl.add_theme_color_override("font_color", BORDER)
	vbox.add_child(_title_lbl)
	_text_lbl = Label.new()
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.custom_minimum_size = Vector2(BOX_SIZE.x - 40, 80)
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_text_lbl)
	_pos_lbl = Label.new()
	_pos_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.6))
	vbox.add_child(_pos_lbl)
	var row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(row)
	_prev_btn = Button.new()
	_prev_btn.text = "precedent"
	_prev_btn.pressed.connect(_on_prev)
	row.add_child(_prev_btn)
	_next_btn = Button.new()
	_next_btn.text = "suivant"
	_next_btn.pressed.connect(_on_next)
	row.add_child(_next_btn)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_fin_btn = Button.new()
	_fin_btn.text = "terminer"
	_fin_btn.pressed.connect(_on_finish)
	row.add_child(_fin_btn)

# =====================================================================
# api publique
# =====================================================================

func setup(p_root: Control, p_steps: Array) -> Dictionary:
	## valide et enregistre les etapes. renvoie {"ok": bool, "error": String}.
	_root = p_root
	_steps = []
	if p_root == null:
		return {"ok": false, "error": "racine nulle"}
	if p_steps.is_empty():
		return {"ok": false, "error": "aucune etape fournie"}
	for s in p_steps:
		var sd: Dictionary = s
		var cible: Variant = sd.get("cible", null)
		if cible == null or not (cible is Control):
			return {"ok": false, "error": "etape sans noeud cible valide : " + str(sd.get("titre", "?"))}
		if str(sd.get("titre", "")).strip_edges() == "":
			return {"ok": false, "error": "etape sans titre"}
		_steps.append({"cible": cible, "titre": str(sd["titre"]), "texte": str(sd.get("texte", ""))})
	return {"ok": true, "error": ""}

func start() -> void:
	## affiche la premiere etape.
	if _steps.is_empty():
		return
	_index = 0
	_show_step()

func next_step() -> void:
	_on_next()

func prev_step() -> void:
	_on_prev()

func finish() -> void:
	_on_finish()

func step_index() -> int:
	return _index

func step_count() -> int:
	return _steps.size()

func current_target() -> Control:
	if _index < 0 or _index >= _steps.size():
		return null
	var sd: Dictionary = _steps[_index]
	return sd.get("cible", null) as Control

# =====================================================================
# affichage d une etape
# =====================================================================

func _show_step() -> void:
	if _index < 0 or _index >= _steps.size():
		return
	var sd: Dictionary = _steps[_index]
	_title_lbl.text = str(sd["titre"])
	_text_lbl.text = str(sd["texte"])
	_pos_lbl.text = "etape " + str(_index + 1) + " / " + str(_steps.size())
	_prev_btn.disabled = _index <= 0
	if _index >= _steps.size() - 1:
		_next_btn.text = "derniere"
		_next_btn.disabled = true
	else:
		_next_btn.text = "suivant"
		_next_btn.disabled = false
	var cible: Control = sd.get("cible", null) as Control
	if cible != null and cible.is_inside_tree():
		var gr: Rect2 = cible.get_global_rect()
		var local: Rect2 = Rect2(gr.position - global_position, gr.size)
		local = local.grow(6.0)
		_box.position = _place_box(local)
	queue_redraw()

func _place_box(target: Rect2) -> Vector2:
	## place la bulle sous la cible, sinon au-dessus, sinon au centre.
	var below: Vector2 = target.position + Vector2(0.0, target.size.y + 10.0)
	if below.y + 190.0 < size.y:
		return below
	var above: Vector2 = Vector2(target.position.x, target.position.y - 200.0)
	if above.y > 0.0:
		return above
	return (size - _box.size) * 0.5

func _draw() -> void:
	## cadre lumineux autour du noeud cible de l etape courante.
	if _index < 0 or _index >= _steps.size():
		return
	var cible: Control = current_target()
	if cible == null or not cible.is_inside_tree():
		return
	var gr: Rect2 = cible.get_global_rect()
	var local: Rect2 = Rect2(gr.position - global_position, gr.size).grow(6.0)
	draw_rect(local, BORDER, false, 3.0)
	draw_rect(local.grow(3.0), Color(BORDER.r, BORDER.g, BORDER.b, 0.35), false, 1.0)

func _on_next() -> void:
	if _index < _steps.size() - 1:
		_index += 1
		_show_step()

func _on_prev() -> void:
	if _index > 0:
		_index -= 1
		_show_step()

func _on_finish() -> void:
	emit_signal("tour_finished")
	queue_free()
