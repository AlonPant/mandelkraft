extends RefCounted
## tests de NetChunker et du cycle serveur ENet : aller-retour complet,
## corruption detectee, fragment manquant, creation/arret du serveur,
## gardes de soumission de taches distantes (aucun reseau reel).

const TMP: String = "user://tmp_netkit_test/"

func _init() -> void:
	_clean()

func _clean() -> void:
	DirAccess.remove_absolute(TMP + "source.txt")
	DirAccess.remove_absolute(TMP + "inbox.txt")
	DirAccess.remove_absolute(TMP)

func _write_source(size: int) -> String:
	DirAccess.make_dir_recursive_absolute(TMP)
	var path: String = TMP + "source.txt"
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var i: int = 0
	while i < size:
		f.store_8((i % 251))
		i += 1
	f.close()
	return path

func test_aller_retour() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/net/net_chunker.gd").new()
	var src: String = _write_source(50000)
	var enc: Dictionary = m.call("encode_file", src, 16384)
	if not bool(enc.get("ok", false)):
		return "encodage attendu ok : " + str(enc.get("error", ""))
	if int(enc.get("total", 0)) != 4:
		return "4 blocs attendus pour 50000 octets, obtenu : " + str(int(enc.get("total", 0)))
	var parts: Dictionary = {0: enc["chunks"][0], 1: enc["chunks"][1], 2: enc["chunks"][2], 3: enc["chunks"][3]}
	var w: Dictionary = m.call("write_assembled", TMP + "inbox.txt", parts, 4, str(enc.get("hash", "")))
	if not bool(w.get("ok", false)):
		return "reassemblage attendu ok : " + str(w.get("error", ""))
	if int(w.get("size", 0)) != 50000:
		return "taille reassemblee inattendue : " + str(int(w.get("size", 0)))
	return ""

func test_corruption() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/net/net_chunker.gd").new()
	var src: String = _write_source(2000)
	var enc: Dictionary = m.call("encode_file", src, 1024)
	if not bool(enc.get("ok", false)):
		return "encodage attendu ok"
	var parts: Dictionary = {0: enc["chunks"][0], 1: enc["chunks"][1]}
	var a: Dictionary = m.call("assemble", parts, 2, "empreinte_fausse")
	if bool(a.get("ok", true)):
		return "une empreinte fausse devrait etre refusee"
	if not str(a.get("error", "")).contains("empreinte"):
		return "l erreur devrait mentionner l empreinte"
	return ""

func test_fragment_manquant() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/net/net_chunker.gd").new()
	var src: String = _write_source(3000)
	var enc: Dictionary = m.call("encode_file", src, 1024)
	var parts: Dictionary = {0: enc["chunks"][0], 1: enc["chunks"][1]}
	var a: Dictionary = m.call("assemble", parts, 3, "")
	if bool(a.get("ok", true)):
		return "un fragment manquant devrait etre refuse"
	if not str(a.get("error", "")).contains("manquant"):
		return "l erreur devrait mentionner le fragment manquant"
	return ""

func test_serveur_enet() -> String:
	var ml: Variant = Engine.get_main_loop()
	var tree: SceneTree = ml as SceneTree
	if tree == null:
		return "arbre de scene introuvable pour le test serveur"
	var n: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	tree.root.add_child(n)
	var r1: Dictionary = n.call("start_server", "jeton-essai", 8091)
	if not bool(r1.get("ok", false)):
		n.call("stop")
		n.queue_free()
		return "creation du serveur attendue ok : " + str(r1.get("error", ""))
	var r2: Dictionary = n.call("start_server", "autre", 8092)
	if bool(r2.get("ok", true)):
		n.call("stop")
		n.queue_free()
		return "un second demarrage devrait etre refuse"
	var r3: Dictionary = n.call("stop")
	n.queue_free()
	if not bool(r3.get("ok", false)):
		return "l arret du serveur devrait reussir"
	return ""

func test_job_gardes() -> String:
	## gardes de request_job sans aucun reseau : mode serveur refuse,
	## client non authentifie refuse, parametres invalides refuses.
	var n: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	n.set("mode", "server")
	var r1: Dictionary = n.call("request_job", "t1", "res://addons/mandelkrafter/ai/net/remote_jobs.gd", "run_test")
	if bool(r1.get("ok", true)):
		n.free()
		return "une soumission en mode serveur devrait etre refusee"
	n.set("mode", "client")
	var r2: Dictionary = n.call("request_job", "t1", "res://addons/mandelkrafter/ai/net/remote_jobs.gd", "run_test")
	if bool(r2.get("ok", true)):
		n.free()
		return "une soumission sans authentification devrait etre refusee"
	var r3: Dictionary = n.call("request_job", "", "res://x.gd", "run")
	if bool(r3.get("ok", true)):
		n.free()
		return "une soumission sans tag devrait etre refusee"
	var r4: Dictionary = n.call("request_job", "t2", "res://../montee.gd", "run")
	if bool(r4.get("ok", true)):
		n.free()
		return "une soumission avec remontee de chemin devrait etre refusee"
	n.free()
	return ""
