extends RefCounted

## tests headless du module pointerkit (TourPointer, logique pure).

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/tour_pointer.gd").new()

func test_charger() -> String:
	var t: RefCounted = _tool()
	var n: int = t.call("charger_etapes", [{"chemin": "/root/Main/A", "texte": "a"}, {"chemin": "/root/Main/B", "texte": "b"}])
	if n != 2:
		return "charger : 2 etapes attendues"
	return ""

func test_charger_invalide() -> String:
	var t: RefCounted = _tool()
	if t.call("charger_etapes", ["x", 42]) != 0:
		return "charger : seuls les dictionnaires comptent"
	return ""

func test_navigation() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/a", "texte": "1"}, {"chemin": "/b", "texte": "2"}, {"chemin": "/c", "texte": "3"}])
	t.call("reculer")
	if int(t.get("index")) != 0:
		return "reculer a la premiere etape : index 0 attendu"
	t.call("avancer")
	t.call("avancer")
	if int(t.get("index")) != 2:
		return "avancer : index 2 attendu"
	t.call("avancer")
	if int(t.get("index")) != 2:
		return "avancer a la fin : index bloque attendu"
	return ""

func test_etape_courante() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/x", "texte": "bonjour"}])
	var e: Dictionary = t.call("etape_courante")
	if str(e.get("texte", "")) != "bonjour":
		return "etape courante : texte attendu"
	t.call("charger_etapes", [])
	if not t.call("etape_courante").is_empty():
		return "etape courante sans etapes : dictionnaire vide attendu"
	return ""

func test_repli_centre() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/inexistant", "texte": "?"}])
	var r: Rect2 = t.call("recto_cible")
	if r.size != Vector2(80, 40):
		return "repli : rect central 80x40 attendu"
	return ""

func test_summary() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/a", "texte": "1"}, {"chemin": "/b", "texte": "2"}])
	if t.call("summary") != "tour : etape 1 / 2":
		return "summary : " + str(t.call("summary"))
	return ""

func test_signal_fin() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"chemin": "/a", "texte": "1"}])
	var fini: Array = []
	t.connect("tour_terminee", func() -> void: fini.append(1))
	t.call("avancer")
	if fini.size() != 1:
		return "signal tour_terminee attendu a la fin"
	return ""

func test_dictionnaires_partiels() -> String:
	var t: RefCounted = _tool()
	t.call("charger_etapes", [{"texte": "sans chemin"}])
	var e: Dictionary = t.call("etape_courante")
	if str(e.get("chemin", "")) != "" or str(e.get("texte", "")) != "sans chemin":
		return "etapes partielles : valeurs par defaut attendues"
	return ""
