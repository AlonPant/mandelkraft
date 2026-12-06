extends RefCounted
## tests de SpscQueue : FIFO, enroulement circulaire, refus plein/vide,
## rempissage apres vidage, stats, bornes de capacite.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/spsc_queue.gd").replace("class_name SpscQueue\n", "")
	g.reload()
	return g.new()

func test_fifo() -> String:
	var q: RefCounted = _fresh()
	q.call("push", 10)
	q.call("push", 20)
	q.call("push", 30)
	if int(q.call("pop").get("valeur", 0)) != 10:
		return "le premier pop devrait renvoyer 10"
	if int(q.call("pop").get("valeur", 0)) != 20:
		return "le deuxieme pop devrait renvoyer 20"
	if int(q.call("pop").get("valeur", 0)) != 30:
		return "le troisieme pop devrait renvoyer 30"
	return ""

func test_enroulement() -> String:
	var q: RefCounted = _fresh()
	var i: int = 0
	while i < 10:
		q.call("push", i)
		if int(q.call("pop").get("valeur", -1)) != i:
			return "l enroulement devrait conserver l ordre au tour " + str(i)
		i += 1
	return ""

func test_refus_plein() -> String:
	var q: RefCounted = _fresh()
	if not bool(q.call("push", 1)):
		return "push sur file vide devrait reussir"
	if not bool(q.call("push", 2)):
		return "deuxieme push devrait reussir (capacite min 2)"
	if bool(q.call("push", 3)):
		return "troisieme push devrait echouer (file pleine)"
	if int(q.call("stats").get("refus_plein", 0)) != 1:
		return "refus_plein devrait valoir 1"
	return ""

func test_refus_vide() -> String:
	var q: RefCounted = _fresh()
	if bool(q.call("pop").get("ok", false)):
		return "pop sur file vide devrait echouer"
	q.call("push", 7)
	q.call("pop")
	if bool(q.call("pop").get("ok", false)):
		return "deuxieme pop devrait echouer (file revidee)"
	if int(q.call("stats").get("refus_vide", 0)) != 1:
		return "refus_vide devrait valoir 1"
	return ""

func test_ordre_circulaire() -> String:
	var q: RefCounted = _fresh()
	q.call("push", 1)
	q.call("push", 2)
	if int(q.call("pop").get("valeur", 0)) != 1:
		return "premier pop devrait renvoyer 1"
	q.call("push", 3)
	q.call("push", 4)
	if int(q.call("pop").get("valeur", 0)) != 2:
		return "deuxieme pop devrait renvoyer 2"
	if int(q.call("pop").get("valeur", 0)) != 3:
		return "troisieme pop devrait renvoyer 3"
	if int(q.call("pop").get("valeur", 0)) != 4:
		return "quatrieme pop devrait renvoyer 4"
	return ""

func test_taille_et_capacite() -> String:
	var q: RefCounted = _fresh()
	if int(q.call("capacite")) != 256:
		return "la capacite par defaut devrait valoir 256"
	q.call("push", 5)
	q.call("push", 6)
	if int(q.call("taille")) != 2:
		return "la taille devrait valoir 2"
	q.call("pop")
	if int(q.call("taille")) != 1:
		return "la taille devrait valoir 1 apres un pop"
	return ""

func test_bornes_capacite() -> String:
	var q: RefCounted = _fresh()
	if int(q.call("capacite")) < 2:
		return "la capacite ne devrait jamais etre sous 2"
	return ""

func test_valeurs_negatives() -> String:
	var q: RefCounted = _fresh()
	q.call("push", -42)
	if int(q.call("pop").get("valeur", 0)) != -42:
		return "les valeurs negatives devraient traverser la file"
	return ""

