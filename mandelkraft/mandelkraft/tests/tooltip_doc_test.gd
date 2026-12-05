extends RefCounted
## tests de TooltipDoc avec un LocalText reel injecte : texte localise,
## bascule de langue, cle inconnue, application sur un controle.

func _make() -> Node:
	var n: Node = load("res://addons/mandelkrafter/ai/ui/tooltip_doc.gd").new()
	n.set("localizer", load("res://addons/mandelkrafter/ai/core/local_text.gd").new())
	return n

func test_tooltip_localise() -> String:
	var n: Node = _make()
	var t: String = str(n.call("tooltip", "undo"))
	n.free()
	if t == "" or t == "undo":
		return "la cle undo devrait avoir une infobulle"
	return ""

func test_bascule_langue() -> String:
	var n: Node = _make()
	var fr: String = str(n.call("tooltip", "undo"))
	n.call("set_langue", "en")
	var en: String = str(n.call("tooltip", "undo"))
	n.free()
	if fr == en:
		return "les deux langues devraient differer pour undo"
	return ""

func test_cle_inconnue() -> String:
	var n: Node = _make()
	var t: String = str(n.call("tooltip", "cle_absente_zzz"))
	n.free()
	if t != "cle_absente_zzz":
		return "une cle inconnue devrait renvoyer la cle elle-meme"
	return ""

func test_apply_controle() -> String:
	var n: Node = _make()
	var c: Control = Control.new()
	n.call("apply", c, "tests")
	var tt: String = c.tooltip_text
	n.free()
	c.free()
	if tt == "":
		return "l infobulle devrait etre posee sur le controle"
	return ""
