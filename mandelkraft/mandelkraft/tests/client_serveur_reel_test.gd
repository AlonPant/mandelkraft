extends RefCounted

## tests bout en bout du cycle client/serveur reel (ENet local, port 809x).
## deux API Multiplayer separees cohabitent dans le meme processus via des
## racines de sous-arbres distinctes : le serveur et le client dialoguent
## vraiment (poll manuels). couvre : connexion, login par jeton, TOOL distant
## (liste blanche + dispatch), refus hors liste et mauvais jeton, transfert
## de fichier par blocs, deux clients, deconnexion propre.

const TMP: String = "user://tmp_client_serveur_test/"
const INBOX: String = "user://net_inbox/"
const SOURCE: String = "res://tests/m3tmp_cycle.txt"
const BLOCS: int = 30000

var rec_outils: Array = []
var rec_erreurs: Array = []
var rec_fichiers: Array = []
var rec_partis: Array = []

func _init() -> void:
	_nettoie()

func _nettoie() -> void:
	DirAccess.remove_absolute(TMP + "m3tmp_cycle.txt")
	DirAccess.remove_absolute(TMP)
	DirAccess.remove_absolute(INBOX + "m3tmp_cycle.txt")
	DirAccess.remove_absolute(SOURCE)

func _sur_outil(tag: String, ok: bool, charge: String) -> void:
	rec_outils.append({"tag": tag, "ok": ok, "charge": charge})

func _sur_erreur(message: String) -> void:
	rec_erreurs.append(str(message))

func _sur_fichier(chemin: String, destination: String) -> void:
	rec_fichiers.append({"chemin": chemin, "destination": destination})

func _sur_parti(id: int) -> void:
	rec_partis.append(int(id))

func _racine(nom: String) -> Node:
	var ml: Variant = Engine.get_main_loop()
	var tree: SceneTree = ml as SceneTree
	if tree == null:
		return null
	var rac: Node = Node.new()
	rac.name = nom
	tree.root.add_child(rac)
	return rac

func _paire(rac_srv: Node, rac_cli: Node, jeton: String, port: int) -> Dictionary:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var mp_srv: SceneMultiplayer = SceneMultiplayer.new()
	var mp_cli: SceneMultiplayer = SceneMultiplayer.new()
	tree.set_multiplayer(mp_srv, rac_srv.get_path())
	tree.set_multiplayer(mp_cli, rac_cli.get_path())
	var srv: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	srv.name = "NetPeer"
	rac_srv.add_child(srv)
	var cli: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	cli.name = "NetPeer"
	rac_cli.add_child(cli)
	srv.outil_resultat.connect(_sur_outil)
	srv.erreur_net.connect(_sur_erreur)
	srv.peer_parti.connect(_sur_parti)
	cli.outil_resultat.connect(_sur_outil)
	cli.erreur_net.connect(_sur_erreur)
	cli.fichier_recu.connect(_sur_fichier)
	var r1: Dictionary = srv.call("start_server", jeton, port)
	if not bool(r1.get("ok", false)):
		return {"ok": false, "error": "serveur : " + str(r1.get("error", ""))}
	var r2: Dictionary = cli.call("connect_client", jeton, "127.0.0.1", port)
	if not bool(r2.get("ok", false)):
		return {"ok": false, "error": "client : " + str(r2.get("error", ""))}
	return {"ok": true, "srv": srv, "cli": cli, "mp_srv": mp_srv, "mp_cli": mp_cli}

func _poll(p: Dictionary, tours: int) -> void:
	var i: int = 0
	while i < tours:
		(p["mp_srv"] as SceneMultiplayer).poll()
		(p["mp_cli"] as SceneMultiplayer).poll()
		OS.delay_msec(8)
		i += 1

func _attendre_auth(p: Dictionary) -> bool:
	var tours: int = 0
	while tours < 300:
		_poll(p, 1)
		if (p["cli"] as Node).call("is_authentifie", 1):
			return true
		tours += 1
	return false

func _libere(p: Dictionary) -> void:
	(p["srv"] as Node).call("stop")
	(p["cli"] as Node).call("stop")
	(p["srv"] as Node).queue_free()
	(p["cli"] as Node).queue_free()

func _dispatch_test(outil: String, args: Dictionary) -> Variant:
	return {"ok": true, "outil": outil, "recu": str(args.get("requete", ""))}

func test_cycle_outil_distant() -> String:
	rec_outils = []
	rec_erreurs = []
	var srv_rac: Node = _racine("M3Srv1")
	var cli_rac: Node = _racine("M3Cli1")
	var p: Dictionary = _paire(srv_rac, cli_rac, "jeton-m3-a", 8095)
	if not bool(p.get("ok", false)):
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	(p["srv"] as Node).set("outils_autorises", ["sem_search"])
	(p["srv"] as Node).set("dispatch_outils", Callable(self, "_dispatch_test"))
	if not _attendre_auth(p):
		_libere(p)
		_libere_racines(srv_rac, cli_rac)
		return "le client devrait etre authentifie apres login par jeton"
	var d: Dictionary = (p["cli"] as Node).call("request_tool", "t1", "sem_search", {"requete": "m3"})
	if not bool(d.get("ok", false)):
		_libere(p)
		_libere_racines(srv_rac, cli_rac)
		return "request_tool devrait partir : " + str(d.get("error", ""))
	var tours: int = 0
	while tours < 200 and rec_outils.is_empty():
		_poll(p, 1)
		tours += 1
	_libere(p)
	_libere_racines(srv_rac, cli_rac)
	if rec_outils.is_empty():
		return "aucun outil_resultat recu apres 200 tours de poll"
	var r: Dictionary = rec_outils[0]
	if not bool(r.get("ok", false)):
		return "le TOOL distant aurait du reussir : " + str(r.get("charge", ""))
	if not str(r.get("charge", "")).contains("sem_search"):
		return "charge inattendue : " + str(r.get("charge", ""))
	return ""

func test_refus_hors_liste() -> String:
	rec_outils = []
	rec_erreurs = []
	var srv_rac: Node = _racine("M3Srv2")
	var cli_rac: Node = _racine("M3Cli2")
	var p: Dictionary = _paire(srv_rac, cli_rac, "jeton-m3-b", 8096)
	if not bool(p.get("ok", false)):
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	(p["srv"] as Node).set("outils_autorises", ["sem_search"])
	(p["srv"] as Node).set("dispatch_outils", Callable(self, "_dispatch_test"))
	if not _attendre_auth(p):
		_libere(p)
		_libere_racines(srv_rac, cli_rac)
		return "authentification attendue"
	var d: Dictionary = (p["cli"] as Node).call("request_tool", "t2", "write_file", {"path": "res://x.txt"})
	if not bool(d.get("ok", false)):
		_libere(p)
		_libere_racines(srv_rac, cli_rac)
		return "la demande devrait partir (le refus vient du serveur)"
	var tours: int = 0
	while tours < 200 and rec_outils.is_empty():
		_poll(p, 1)
		tours += 1
	_libere(p)
	_libere_racines(srv_rac, cli_rac)
	if rec_outils.is_empty():
		return "aucune reponse pour un TOOL hors liste"
	var r: Dictionary = rec_outils[0]
	if bool(r.get("ok", true)):
		return "un TOOL hors liste aurait du etre refuse"
	var motif: String = ""
	if not rec_erreurs.is_empty():
		motif = str(rec_erreurs[0])
	if not motif.contains("non autorise"):
		return "motif de refus inattendu : " + motif
	return ""

func test_mauvais_jeton() -> String:
	rec_erreurs = []
	var srv_rac: Node = _racine("M3Srv3")
	var cli_rac: Node = _racine("M3Cli3")
	var p: Dictionary = _paire(srv_rac, cli_rac, "vrai-jeton", 8097)
	if not bool(p.get("ok", false)):
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	(p["cli"] as Node).set("token", "faux-jeton")
	var tours: int = 0
	while tours < 300 and rec_erreurs.is_empty():
		_poll(p, 1)
		tours += 1
	var auth: bool = (p["cli"] as Node).call("is_authentifie", 1)
	_libere(p)
	_libere_racines(srv_rac, cli_rac)
	if rec_erreurs.is_empty():
		return "un mauvais jeton devrait provoquer une erreur_net"
	if auth:
		return "le client ne devrait pas etre authentifie avec un mauvais jeton"
	if not str(rec_erreurs[0]).contains("refusee"):
		return "motif inattendu : " + str(rec_erreurs[0])
	return ""

func test_fichier_par_blocs() -> String:
	rec_fichiers = []
	var f: FileAccess = FileAccess.open(SOURCE, FileAccess.WRITE)
	var i: int = 0
	while i < BLOCS:
		f.store_8((i * 31 + 7) % 251)
		i += 1
	f.close()
	var srv_rac: Node = _racine("M3Srv4")
	var cli_rac: Node = _racine("M3Cli4")
	var p: Dictionary = _paire(srv_rac, cli_rac, "jeton-m3-c", 8098)
	if not bool(p.get("ok", false)):
		_nettoie()
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	if not _attendre_auth(p):
		_libere(p)
		_nettoie()
		_libere_racines(srv_rac, cli_rac)
		return "authentification attendue"
	var d: Dictionary = (p["cli"] as Node).call("request_file", SOURCE)
	if not bool(d.get("ok", false)):
		_libere(p)
		_nettoie()
		_libere_racines(srv_rac, cli_rac)
		return "request_file devrait partir : " + str(d.get("error", ""))
	var tours: int = 0
	while tours < 400 and rec_fichiers.is_empty():
		_poll(p, 1)
		tours += 1
	var ok_taille: bool = false
	if FileAccess.file_exists(INBOX + "m3tmp_cycle.txt"):
		ok_taille = FileAccess.open(INBOX + "m3tmp_cycle.txt", FileAccess.READ).get_length() == BLOCS
	_libere(p)
	_libere_racines(srv_rac, cli_rac)
	_nettoie()
	if rec_fichiers.is_empty():
		return "aucun fichier_recu apres 400 tours de poll"
	if not ok_taille:
		return "le fichier reassemble devrait faire " + str(BLOCS) + " octets"
	return ""

func test_deux_clients_et_deconnexion() -> String:
	rec_partis = []
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var srv_rac: Node = _racine("M3Srv5")
	var cli_rac: Node = _racine("M3Cli5a")
	var cli_rac2: Node = _racine("M3Cli5b")
	var mp_srv: SceneMultiplayer = SceneMultiplayer.new()
	var mp_c1: SceneMultiplayer = SceneMultiplayer.new()
	var mp_c2: SceneMultiplayer = SceneMultiplayer.new()
	tree.set_multiplayer(mp_srv, srv_rac.get_path())
	tree.set_multiplayer(mp_c1, cli_rac.get_path())
	tree.set_multiplayer(mp_c2, cli_rac2.get_path())
	var srv: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	srv.name = "NetPeer"
	srv_rac.add_child(srv)
	srv.peer_parti.connect(_sur_parti)
	var c1: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	c1.name = "NetPeer"
	cli_rac.add_child(c1)
	var c2: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	c2.name = "NetPeer"
	cli_rac2.add_child(c2)
	var r: Dictionary = srv.call("start_server", "jeton-m3-d", 8099)
	if not bool(r.get("ok", false)):
		_libere_racines(srv_rac, cli_rac, cli_rac2)
		return "serveur : " + str(r.get("error", ""))
	if not bool((c1.call("connect_client", "jeton-m3-d", "127.0.0.1", 8099) as Dictionary).get("ok", false)):
		_libere_racines(srv_rac, cli_rac, cli_rac2)
		return "client 1 : connexion impossible"
	if not bool((c2.call("connect_client", "jeton-m3-d", "127.0.0.1", 8099) as Dictionary).get("ok", false)):
		_libere_racines(srv_rac, cli_rac, cli_rac2)
		return "client 2 : connexion impossible"
	var tours: int = 0
	var authes: int = 0
	while tours < 400:
		mp_srv.poll()
		mp_c1.poll()
		mp_c2.poll()
		OS.delay_msec(8)
		authes = 0
		if c1.call("is_authentifie", 1):
			authes += 1
		if c2.call("is_authentifie", 1):
			authes += 1
		if authes == 2:
			break
		tours += 1
	if authes != 2:
		_serveur_stop(srv, c1, c2, mp_srv, mp_c1, mp_c2)
		_libere_racines(srv_rac, cli_rac, cli_rac2)
		return "les deux clients devraient etre authentifies (obtenu : " + str(authes) + ")"
	c1.call("stop")
	tours = 0
	while tours < 300 and rec_partis.is_empty():
		mp_srv.poll()
		mp_c1.poll()
		mp_c2.poll()
		OS.delay_msec(8)
		tours += 1
	_serveur_stop(srv, c1, c2, mp_srv, mp_c1, mp_c2)
	_libere_racines(srv_rac, cli_rac, cli_rac2)
	if rec_partis.is_empty():
		return "la deconnexion du client 1 devrait emettre peer_parti cote serveur"
	return ""

func _serveur_stop(srv: Node, c1: Node, c2: Node, mp_srv: SceneMultiplayer, mp_c1: SceneMultiplayer, mp_c2: SceneMultiplayer) -> void:
	srv.call("stop")
	c1.call("stop")
	c2.call("stop")
	srv.queue_free()
	c1.queue_free()
	c2.queue_free()
	mp_srv = null
	mp_c1 = null
	mp_c2 = null

func _libere_racines(a: Node, b: Node, c: Node = null) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.set_multiplayer(null, a.get_path())
	tree.set_multiplayer(null, b.get_path())
	a.queue_free()
	b.queue_free()
	if c != null:
		tree.set_multiplayer(null, c.get_path())
		c.queue_free()
