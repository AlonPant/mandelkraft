extends RefCounted
## tests de MemArena : allocation, alignement, allers-retours, arene
## pleine, tailles invalides, reset, stats, bornes de lecture.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/mem_arena.gd")
	g.reload()
	return g.new()

func test_allocation_simple() -> String:
	var a: RefCounted = _fresh()
	var r: Dictionary = a.call("allouer", 16)
	if not bool(r.get("ok", false)) or int(r.get("offset", -1)) != 0:
		return "la premiere allocation devrait renvoyer l offset 0 : " + str(r)
	return ""

func test_alignement() -> String:
	var a: RefCounted = _fresh()
	a.call("allouer", 3)
	var r: Dictionary = a.call("allouer", 1)
	if not bool(r.get("ok", false)) or int(r.get("offset", -1)) != 8:
		return "la deuxieme allocation devrait etre alignee sur 8 : " + str(r)
	return ""

func test_aller_retour() -> String:
	var a: RefCounted = _fresh()
	var r: Dictionary = a.call("allouer", 4)
	var offset: int = int(r.get("offset", -1))
	var donnees: PackedByteArray = PackedByteArray([1, 2, 3, 4])
	if not bool(a.call("ecrire", offset, donnees)):
		return "ecrire devrait reussir dans les bornes"
	var lu: PackedByteArray = a.call("lire", offset, 4)
	if lu != donnees:
		return "lire devrait restituer les octets ecrits : " + str(lu)
	return ""

func test_arene_pleine() -> String:
	var a: RefCounted = _fresh()
	var i: int = 0
	while i < 64:
		a.call("allouer", 1024)
		i += 1
	var r: Dictionary = a.call("allouer", 1024)
	if bool(r.get("ok", false)):
		return "la 65e allocation de 1024 devrait echouer (arene pleine)"
	return ""

func test_taille_invalide() -> String:
	var a: RefCounted = _fresh()
	if bool(a.call("allouer", 0).get("ok", false)):
		return "allouer(0) devrait echouer"
	if bool(a.call("allouer", -5).get("ok", false)):
		return "allouer(-5) devrait echouer"
	if bool(a.call("allouer", 999999).get("ok", false)):
		return "allouer(999999) devrait echouer (hors capacite)"
	return ""

func test_hors_bornes() -> String:
	var a: RefCounted = _fresh()
	if bool(a.call("ecrire", 65530, PackedByteArray([1, 2, 3, 4, 5, 6, 7, 8]))):
		return "ecrire hors bornes devrait echouer"
	if (a.call("lire", -1, 4) as PackedByteArray).size() != 0:
		return "lire a offset negatif devrait renvoyer vide"
	if (a.call("lire", 0, 0) as PackedByteArray).size() != 0:
		return "lire de taille 0 devrait renvoyer vide"
	return ""

func test_reinitialiser() -> String:
	var a: RefCounted = _fresh()
	a.call("allouer", 100)
	a.call("reinitialiser")
	var r: Dictionary = a.call("allouer", 100)
	if int(r.get("offset", -1)) != 0:
		return "apres reset l allocation devrait repartir de 0 : " + str(r)
	return ""

func test_stats() -> String:
	var a: RefCounted = _fresh()
	a.call("allouer", 16)
	a.call("allouer", 16)
	a.call("reinitialiser")
	var s: Dictionary = a.call("stats")
	if int(s.get("allocations", 0)) != 2 or int(s.get("reinitialisations", 0)) != 1:
		return "stats devrait compter 2 allocations et 1 reset : " + str(s)
	if int(s.get("utilise", -1)) != 0 or int(s.get("libre", -1)) != 65536:
		return "apres reset, utilise devrait valoir 0 : " + str(s)
	return ""
