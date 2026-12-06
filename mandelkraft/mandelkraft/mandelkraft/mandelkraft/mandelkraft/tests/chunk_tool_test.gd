extends RefCounted

## tests headless du module chunkkit (ChunkTool). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/chunk_tool.gd").new()

func test_aller_retour() -> String:
	var t: RefCounted = _tool()
	var txt: String = "bonjour le monde " .repeat(100)
	var blocs: Array = t.call("decoupe", txt, 256)
	var r: Dictionary = t.call("reassemble", blocs)
	if not bool(r.get("ok", false)):
		return "aller-retour : echec " + str(r.get("erreur", ""))
	if str(r.get("texte", "")) != txt:
		return "aller-retour : texte different"
	return ""

func test_un_seul_bloc() -> String:
	var t: RefCounted = _tool()
	var blocs: Array = t.call("decoupe", "petit", 49152)
	if blocs.size() != 1:
		return "un seul bloc attendu"
	if int(blocs[0].get("total", 0)) != 1:
		return "total attendu : 1"
	return ""

func test_vide() -> String:
	var t: RefCounted = _tool()
	var blocs: Array = t.call("decoupe", "", 49152)
	if blocs.size() != 1:
		return "chaine vide : 1 bloc attendu"
	var r: Dictionary = t.call("reassemble", blocs)
	if not bool(r.get("ok", false)):
		return "chaine vide : reassemblage attendu"
	return ""

func test_plusieurs_blocs() -> String:
	var t: RefCounted = _tool()
	var blocs: Array = t.call("decoupe", "x".repeat(1000), 256)
	if blocs.size() != 4:
		return "4 blocs attendus, obtenu " + str(blocs.size())
	var indices: Array = []
	for b in blocs:
		indices.append(int(b.get("index", -1)))
	if indices != [0, 1, 2, 3]:
		return "indices 0..3 attendus"
	return ""

func test_bloc_manquant() -> String:
	var t: RefCounted = _tool()
	var blocs: Array = t.call("decoupe", "x".repeat(1000), 256)
	blocs.pop_back()
	var r: Dictionary = t.call("reassemble", blocs)
	if bool(r.get("ok", true)):
		return "bloc manquant : echec attendu"
	return ""

func test_index_double() -> String:
	var t: RefCounted = _tool()
	var blocs: Array = t.call("decoupe", "x".repeat(1000), 256)
	blocs.append(blocs[0])
	var r: Dictionary = t.call("reassemble", blocs)
	if bool(r.get("ok", true)):
		return "index double : echec attendu"
	return ""

func test_integrite() -> String:
	var t: RefCounted = _tool()
	var blocs: Array = t.call("decoupe", "integrite", 49152)
	blocs[0]["donnees"] = Marshalls.raw_to_base64("corrompu".to_utf8_buffer())
	var r: Dictionary = t.call("reassemble", blocs)
	if bool(r.get("ok", true)):
		return "corruption : echec attendu (SHA-256)"
	return ""

func test_bornes_taille() -> String:
	var t: RefCounted = _tool()
	var b1: Array = t.call("decoupe", "y".repeat(1000), 1)
	if b1.size() != 4:
		return "taille 1 : borne basse 256 attendue (4 blocs)"
	var b2: Array = t.call("decoupe", "y".repeat(300000), 999999)
	if b2.size() != 2:
		return "taille haute : borne 262144 attendue (2 blocs)"
	return ""
