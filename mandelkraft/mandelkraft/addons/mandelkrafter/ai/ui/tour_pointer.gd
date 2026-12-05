class_name TourPointer
extends Control

## pointeur lumineux de la visite guidee de mandelkraft.
## halo clignotant autour du composant cible (draw, sans shader),
## avance etape par etape, signal tour_terminee. repli au centre
## de la fenetre si la cible est absente. typage strict, ascii.

signal tour_terminee

var etapes: Array = []
var index: int = 0
var racine: Node = null
var _phase: float = 0.0

func _process(delta: float) -> void:
	_phase += delta * 4.0
	if _phase > 1.0:
		_phase = 0.0
	queue_redraw()

func definir_racine(n: Node) -> void:
	racine = n

func charger_etapes(etapes_fournies: Array) -> int:
	etapes = []
	for e in etapes_fournies:
		if e is Dictionary:
			var d: Dictionary = e
			etapes.append({"chemin": str(d.get("chemin", "")), "texte": str(d.get("texte", ""))})
	index = 0
	return etapes.size()

func etape_courante() -> Dictionary:
	if index < 0 or index >= etapes.size():
		return {}
	return etapes[index]

func avancer() -> void:
	if index < etapes.size() - 1:
		index += 1
	else:
		tour_terminee.emit()

func reculer() -> void:
	if index > 0:
		index -= 1

func recto_cible() -> Rect2:
	var e: Dictionary = etape_courante()
	var chemin: String = str(e.get("chemin", ""))
	if racine != null and chemin != "":
		var n: Node = racine.get_node_or_null(chemin)
		if n != null and n is Control:
			var c: Control = n
			return c.get_global_rect()
	return Rect2(get_viewport_rect().size * 0.5 - Vector2(40, 20), Vector2(80, 40))

func _draw() -> void:
	var r: Rect2 = recto_cible()
	var centre: Vector2 = r.get_center()
	var rayon: float = maxf(r.size.x, r.size.y) * 0.5 + 14.0 + 6.0 * sin(_phase * 3.14159)
	draw_arc(centre, rayon, 0.0, 6.28318, 48, Color(0.3, 0.8, 1.0, 0.9), 3.0)
	draw_arc(centre, rayon + 8.0, 0.0, 6.28318, 48, Color(0.3, 0.8, 1.0, 0.35), 2.0)

func summary() -> String:
	return "tour : etape " + str(index + 1) + " / " + str(etapes.size())
