class_name NetPeer
extends Node
## NetPeer : hub ENet, serveur OU client leger (un seul script, role choisi
## par la variable mode). authentification par jeton obligatoire, transfert
## de fichiers par blocs base64 avec empreinte sha256, ping / pong, taches
## lourdes distantes (RemoteJobs du monolithe remotekit si present).
## signaux : peer_authentifie(id), peer_parti(id), fichier_recu(chemin,
## destination), job_resultat(tag, ok, charge), outil_resultat(tag, ok,
## charge), erreur_net(message).
## securite : cote serveur, lecture confinee a res:// (chemins proteges
## .godot/ et project.godot refuses, module liveops si present) ; cote
## client, ecriture confinee a user://net_inbox/. taches : script res://
## seul, charge sur le fil appelant avant toute soumission au pool.
## outils distants : liste blanche explicite cote serveur (vide = tout
## refuser), execution sur le fil principal, charge bornee a 12000.
## typage strict, ascii.

signal peer_authentifie(id: int)
signal peer_parti(id: int)
signal fichier_recu(chemin: String, destination: String)
signal job_resultat(tag: String, ok: bool, charge: String)
signal erreur_net(message: String)
signal outil_resultat(tag: String, ok: bool, charge: String)
## v6.57 : journal serveur des refus (login, outil, debit, plafond) :
## observable par l interface pour afficher une trace de securite.
signal refus_journalise(peer: int, motif: String)

## v6.20 : battement de coeur optionnel (monolithe heartkit, injecte par
## l interface) : pings periodiques vers tous les pairs authentifies,
## pongs notes sur l instance partagee, detection de rupture par delai.
var heartbeat: RefCounted = null
var ping_interval: float = 5.0
var _ping_clock: float = 0.0

## v6.28 : comptes multi-utilisateurs (AccountStore injectable). quand le
## serveur a des comptes actives, le login par jeton seul est refuse :
## le login par compte (rpc_login_account) devient obligatoire.
var comptes: RefCounted = null
var _compte_nom: String = ""
var _compte_mdp: String = ""

const PORT_DEFAUT: int = 8080
const INBOX: String = "user://net_inbox/"
const SERVER_ID: int = 1
## v6.57 : plafond de clients simultanes acceptes par le serveur.
const MAX_CLIENTS: int = 16

var mode: String = "client"
var port: int = PORT_DEFAUT
var token: String = ""
## v6.57 : plafond de clients, reglable avant start_server (0 = illimite,
## deconseille hors banc).
var max_clients: int = MAX_CLIENTS
var _peer: ENetMultiplayerPeer = null
var _auth: Dictionary = {}
var _parts: Dictionary = {}
var _meta: Dictionary = {}
var _jobs: RefCounted = null

## v6.54 : outils distants (NetTools du monolithe netkit). cote serveur,
## outils_autorises = liste blanche explicite (vide = tout refuser) et
## dispatch_outils = callable d execution (injecte par l interface).
var _outils: RefCounted = null
var outils_autorises: Array = []
var dispatch_outils: Callable = Callable()

func start_server(jeton: String, p_port: int = PORT_DEFAUT) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if mode == "server":
		out["error"] = "serveur deja lance"
		return out
	if jeton.strip_edges() == "":
		out["error"] = "jeton d authentification obligatoire"
		return out
	var p: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = p.create_server(clampi(p_port, 1024, 65535), 8)
	if err != OK:
		out["error"] = "creation du serveur impossible (" + str(err) + ") : port occupe ?"
		return out
	_peer = p
	mode = "server"
	port = clampi(p_port, 1024, 65535)
	token = jeton.strip_edges()
	_auth = {}
	multiplayer.multiplayer_peer = _peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	out["ok"] = true
	return out

func connect_client(jeton: String, hote: String = "127.0.0.1", p_port: int = PORT_DEFAUT) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if mode == "server":
		out["error"] = "ce pair est un serveur"
		return out
	if jeton.strip_edges() == "":
		out["error"] = "jeton d authentification obligatoire"
		return out
	var p: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = p.create_client(hote.strip_edges(), clampi(p_port, 1024, 65535))
	if err != OK:
		out["error"] = "creation du client impossible (" + str(err) + ")"
		return out
	_peer = p
	mode = "client"
	port = clampi(p_port, 1024, 65535)
	token = jeton.strip_edges()
	multiplayer.multiplayer_peer = _peer
	multiplayer.peer_connected.connect(_on_client_ready)
	multiplayer.peer_disconnected.connect(_on_server_lost)
	multiplayer.connection_failed.connect(_on_connect_failed)
	out["ok"] = true
	return out

func connect_client_compte(nom: String, motdepasse: String, hote: String = "127.0.0.1", p_port: int = PORT_DEFAUT) -> Dictionary:
	## v6.28 : connexion client par compte (login automatique a la
	## connexion via rpc_login_account). le serveur doit avoir des comptes
	## actives (AccountStore injecte avant start_server).
	var out: Dictionary = {"ok": false, "error": ""}
	if mode == "server":
		out["error"] = "ce pair est un serveur"
		return out
	if nom.strip_edges() == "" or motdepasse == "":
		out["error"] = "nom de compte et mot de passe obligatoires"
		return out
	var p: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = p.create_client(hote.strip_edges(), clampi(p_port, 1024, 65535))
	if err != OK:
		out["error"] = "creation du client impossible (" + str(err) + ")"
		return out
	_peer = p
	mode = "client"
	port = clampi(p_port, 1024, 65535)
	_compte_nom = nom.strip_edges()
	_compte_mdp = motdepasse
	multiplayer.multiplayer_peer = _peer
	multiplayer.peer_connected.connect(_on_client_ready)
	multiplayer.peer_disconnected.connect(_on_server_lost)
	multiplayer.connection_failed.connect(_on_connect_failed)
	out["ok"] = true
	return out

func stop() -> Dictionary:
	var out: Dictionary = {"ok": true, "error": ""}
	if _peer != null:
		_peer.close()
		_peer = null
	multiplayer.multiplayer_peer = null
	_auth = {}
	_parts = {}
	_meta = {}
	_jobs = null
	mode = "client"
	return out

func is_authentifie(id: int) -> bool:
	return bool(_auth.get(id, false))

func request_file(chemin: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if mode != "client":
		out["error"] = "seul un client peut demander un fichier"
		return out
	if not bool(_auth.get(SERVER_ID, false)):
		out["error"] = "authentification requise avant toute demande"
		return out
	var c: String = chemin.strip_edges()
	if c == "":
		out["error"] = "chemin vide"
		return out
	rpc_id(SERVER_ID, "rpc_file_request", c)
	out["ok"] = true
	return out

func request_job(tag: String, chemin_script: String, methode: String, argument: String = "") -> Dictionary:
	## cote client : soumet une tache lourde au serveur (script res:// +
	## methode + argument texte). le resultat arrivera par le signal
	## job_resultat. rend {ok, error}.
	var out: Dictionary = {"ok": false, "error": ""}
	if mode != "client":
		out["error"] = "seul un client peut soumettre une tache"
		return out
	if not bool(_auth.get(SERVER_ID, false)):
		out["error"] = "authentification requise avant toute soumission"
		return out
	var t: String = tag.strip_edges()
	var c: String = chemin_script.strip_edges()
	var m: String = methode.strip_edges()
	if t == "" or c == "" or m == "":
		out["error"] = "tag, chemin de script et methode obligatoires"
		return out
	if not c.begins_with("res://") or c.contains(".."):
		out["error"] = "chemin de script refuse : res:// seul, sans remontee"
		return out
	rpc_id(SERVER_ID, "rpc_job_submit", t, c, m, argument)
	out["ok"] = true
	return out

func request_tool(tag: String, outil: String, args: Dictionary) -> Dictionary:
	## cote client : demande l execution d un TOOL du serveur (liste
	## blanche declaree cote serveur). le resultat arrivera par le signal
	## outil_resultat. rend {ok, error}.
	var out: Dictionary = {"ok": false, "error": ""}
	if mode != "client":
		out["error"] = "seul un client peut demander un outil"
		return out
	if not bool(_auth.get(SERVER_ID, false)):
		out["error"] = "authentification requise avant toute demande"
		return out
	var t: String = tag.strip_edges()
	var o: String = outil.strip_edges()
	if t == "" or o == "":
		out["error"] = "tag et nom d outil obligatoires"
		return out
	rpc_id(SERVER_ID, "rpc_tool_request", t, o, args)
	out["ok"] = true
	return out

func autoriser_outil(nom: String) -> int:
	## cote serveur : ajoute un outil a la liste blanche (deduplique,
	## plafond 64) et resynchronise outils_autorises. rend le nombre
	## d outils autorises. l interface appelle cette methode (commande
	## /net outil <nom>), jamais la liste directement.
	if _outils == null:
		_outils = load("res://addons/mandelkrafter/ai/net/net_tools.gd").new()
		_outils.set("autorises", outils_autorises)
	var n: int = int(_outils.call("autoriser", str(nom)))
	outils_autorises = _outils.get("autorises")
	return n

func regler_debit(n: int) -> int:
	## v6.58 : regle la limite de debit par pair de NetTools (demandes /
	## seconde glissante). l interface appelle cette methode (commande
	## /net debit <n>), jamais la variable directement. rend la valeur
	## appliquee (bornee 1-1000).
	if _outils == null:
		_outils = load("res://addons/mandelkrafter/ai/net/net_tools.gd").new()
		_outils.set("autorises", outils_autorises)
	var v: int = clampi(n, 1, 1000)
	_outils.set("max_debit", v)
	return v

# --- connexions -------------------------------------------------------------

func _on_peer_connected(id: int) -> void:
	if mode == "server" and max_clients > 0 and _auth.size() >= max_clients:
		## v6.57 : au-dela du plafond, le pair est deconnecte avant tout
		## echange : ni authentification, ni rpc ne lui sera accessible.
		multiplayer.multiplayer_peer.disconnect_peer(id)
		refus_journalise.emit(id, "plafond de clients atteint")
		return
	_auth[id] = false

func _on_peer_disconnected(id: int) -> void:
	_auth.erase(id)
	if heartbeat != null and heartbeat.has_method("unregister_peer"):
		heartbeat.call("unregister_peer", str(id))
	peer_parti.emit(id)

func _on_client_ready(id: int) -> void:
	if id == SERVER_ID:
		if _compte_nom != "":
			rpc_id(SERVER_ID, "rpc_login_account", _compte_nom, _compte_mdp)
		else:
			rpc_id(SERVER_ID, "rpc_login", token)

func _on_server_lost(_id: int) -> void:
	_auth = {}
	erreur_net.emit("connexion au serveur perdue")

func _on_connect_failed() -> void:
	erreur_net.emit("connexion impossible : serveur injoignable")

# --- rpcs -------------------------------------------------------------------

@rpc("any_peer", "reliable")
func rpc_login(jeton: String) -> void:
	if mode != "server":
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if comptes != null:
		## v6.28 : comptes actives -> le jeton seul ne suffit plus.
		rpc_id(sender, "rpc_login_ko", "comptes actives : login par compte obligatoire")
		refus_journalise.emit(sender, "login jeton : comptes actives")
		return
	if token == "" or str(jeton) != token:
		rpc_id(sender, "rpc_login_ko", "jeton refuse")
		refus_journalise.emit(sender, "login : jeton refuse")
		return
	_auth[sender] = true
	peer_authentifie.emit(sender)
	if heartbeat != null and heartbeat.has_method("register_peer"):
		heartbeat.call("register_peer", str(sender))
	rpc_id(sender, "rpc_login_ok")

@rpc("any_peer", "reliable")
func rpc_login_account(nom: String, motdepasse: String) -> void:
	## v6.28 : authentification multi-comptes cote serveur. le mot de passe
	## ne transite PAS en clair sur disque ; sur le reseau local ENet il
	## transite dans le paquet de login (hub prive, port local).
	if mode != "server":
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if comptes == null:
		rpc_id(sender, "rpc_login_ko", "comptes non actives sur ce serveur")
		return
	var ok: bool = false
	if comptes.has_method("verify"):
		ok = bool(comptes.call("verify", str(nom), str(motdepasse)))
	if not ok:
		rpc_id(sender, "rpc_login_ko", "compte inconnu ou mot de passe refuse")
		refus_journalise.emit(sender, "login compte refuse : " + str(nom))
		return
	_auth[sender] = true
	peer_authentifie.emit(sender)
	if heartbeat != null and heartbeat.has_method("register_peer"):
		heartbeat.call("register_peer", str(sender))
	rpc_id(sender, "rpc_login_ok")

@rpc("authority", "reliable")
func rpc_login_ok() -> void:
	_auth[SERVER_ID] = true
	if heartbeat != null and heartbeat.has_method("register_peer"):
		heartbeat.call("register_peer", str(SERVER_ID))

@rpc("authority", "reliable")
func rpc_login_ko(motif: String) -> void:
	erreur_net.emit("authentification refusee : " + str(motif))

@rpc("any_peer", "reliable")
func rpc_file_request(chemin: String) -> void:
	if mode != "server":
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if not bool(_auth.get(sender, false)):
		rpc_id(sender, "rpc_erreur", "fichier refuse : authentification requise")
		return
	var c: String = str(chemin).strip_edges()
	# confinement serveur : lecture res:// seule, proteges exclus.
	var guard_path: String = "res://addons/mandelkrafter/ai/tools/path_guard.gd"
	if ResourceLoader.exists(guard_path):
		var guard: RefCounted = load(guard_path).new()
		var g_res: Dictionary = guard.call("check_write", c, PackedStringArray(["res://"]), [".godot/", "project.godot"])
		if not bool(g_res.get("ok", false)):
			rpc_id(sender, "rpc_erreur", "fichier refuse : " + str(g_res.get("error", "")))
			return
	elif c.contains("..") or c.begins_with("user://") or c.contains(".godot/") or c.contains("project.godot"):
		rpc_id(sender, "rpc_erreur", "fichier refuse : hors du projet")
		return
	if not FileAccess.file_exists(c):
		rpc_id(sender, "rpc_erreur", "fichier introuvable : " + c)
		return
	var chunker: RefCounted = load("res://addons/mandelkrafter/ai/net/net_chunker.gd").new()
	var enc: Dictionary = chunker.call("encode_file", c, 16384)
	if not bool(enc.get("ok", false)):
		rpc_id(sender, "rpc_erreur", "lecture impossible : " + str(enc.get("error", "")))
		return
	var chunks: PackedStringArray = enc.get("chunks", PackedStringArray())
	var total: int = int(enc.get("total", 0))
	var empreinte: String = str(enc.get("hash", ""))
	var i: int = 0
	while i < total:
		rpc_id(sender, "rpc_file_part", c, i, total, chunks[i], empreinte)
		i += 1

@rpc("authority", "reliable")
func rpc_file_part(chemin: String, index: int, total: int, bloc: String, empreinte: String) -> void:
	if mode != "client":
		return
	var c: String = str(chemin)
	if not _parts.has(c):
		_parts[c] = {}
		_meta[c] = {"total": int(total), "hash": str(empreinte)}
	(_parts[c] as Dictionary)[int(index)] = str(bloc)
	var meta: Dictionary = _meta[c]
	if (_parts[c] as Dictionary).size() < int(meta["total"]):
		return
	var chunker: RefCounted = load("res://addons/mandelkrafter/ai/net/net_chunker.gd").new()
	var nom: String = c.get_file()
	var dest: String = INBOX + nom
	var w: Dictionary = chunker.call("write_assembled", dest, _parts[c], int(meta["total"]), str(meta["hash"]))
	_parts.erase(c)
	_meta.erase(c)
	if not bool(w.get("ok", false)):
		erreur_net.emit("reassemblage refuse : " + str(w.get("error", "")))
		return
	fichier_recu.emit(c, dest)

@rpc("any_peer", "reliable")
func rpc_job_submit(tag: String, chemin_script: String, methode: String, argument: String) -> void:
	## cote serveur : charge le script sur le fil appelant (JAMAIS dans un
	## thread), delegue au courtier RemoteJobs (pool HeavyRunner partage,
	## repli synchrone sinon). le tag voyage prefixe "net_".
	if mode != "server":
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if not bool(_auth.get(sender, false)):
		rpc_id(sender, "rpc_erreur", "tache refusee : authentification requise")
		return
	var t: String = str(tag).strip_edges()
	var c: String = str(chemin_script).strip_edges()
	var m: String = str(methode).strip_edges()
	if t == "" or c == "" or m == "" or c.contains("..") or not c.begins_with("res://"):
		rpc_id(sender, "rpc_erreur", "tache refusee : parametres invalides")
		return
	if c.contains(".godot/") or c.contains("project.godot"):
		rpc_id(sender, "rpc_erreur", "tache refusee : chemin protege")
		return
	if not ResourceLoader.exists(c):
		rpc_id(sender, "rpc_erreur", "tache refusee : script introuvable : " + c)
		return
	var script: GDScript = load(c) as GDScript
	if script == null:
		rpc_id(sender, "rpc_erreur", "tache refusee : script non chargeable : " + c)
		return
	var callable: Callable = Callable(script.new(), m)
	if not callable.is_valid():
		rpc_id(sender, "rpc_erreur", "tache refusee : methode absente : " + m)
		return
	if _jobs == null:
		_jobs = load("res://addons/mandelkrafter/ai/net/remote_jobs.gd").new()
	var sub: Dictionary = _jobs.call("submit", "net_" + t, callable.bind(str(argument)), sender)
	if not bool(sub.get("ok", false)):
		rpc_id(sender, "rpc_erreur", "tache refusee : " + str(sub.get("error", "")))

@rpc("authority", "reliable")
func rpc_job_result(tag: String, ok: bool, charge: String) -> void:
	## cote client : resultat d une tache distante (charge = JSON pour les
	## dictionnaires et tableaux, str() sinon ; tag prefixe "net_").
	job_resultat.emit(str(tag), bool(ok), str(charge))

@rpc("any_peer", "reliable")
func rpc_tool_request(tag: String, outil: String, args: Dictionary) -> void:
	## cote serveur : execute un TOOL de la liste blanche pour un pair
	## authentifie, sur le fil principal (jamais dans un thread), puis
	## renvoie la charge au demandeur seul. liste blanche vide = tout
	## refuser : les capacites du client sont un sous-ensemble explicite
	## de celles du serveur.
	if mode != "server":
		return
	var sender: int = multiplayer.get_remote_sender_id()
	if not bool(_auth.get(sender, false)):
		rpc_id(sender, "rpc_erreur", "outil refuse : authentification requise")
		refus_journalise.emit(sender, "outil sans authentification")
		return
	if _outils == null:
		_outils = load("res://addons/mandelkrafter/ai/net/net_tools.gd").new()
	_outils.set("autorises", outils_autorises)
	if dispatch_outils.is_valid():
		_outils.set("dispatch", dispatch_outils)
	var res: Dictionary = _outils.call("executer", sender, str(tag), str(outil), args)
	rpc_id(sender, "rpc_tool_result", str(tag), bool(res.get("ok", false)), str(res.get("charge", "")))
	if not bool(res.get("ok", false)) and str(res.get("error", "")) != "":
		rpc_id(sender, "rpc_erreur", "outil refuse : " + str(res.get("error", "")))
		refus_journalise.emit(sender, str(res.get("error", "")))

@rpc("authority", "reliable")
func rpc_tool_result(tag: String, ok: bool, charge: String) -> void:
	## cote client : resultat d un TOOL execute par le serveur (charge =
	## JSON pour les dictionnaires et tableaux, str() sinon).
	outil_resultat.emit(str(tag), bool(ok), str(charge))

@rpc("authority", "reliable")
func rpc_erreur(message: String) -> void:
	erreur_net.emit(str(message))

@rpc("any_peer", "reliable")
func rpc_ping(estampille: int) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	rpc_id(sender, "rpc_pong", int(estampille))

@rpc("authority", "reliable")
func rpc_pong(_estampille: int) -> void:
	## v6.20 : le pong confirme la vivance de l emetteur sur le module
	## partage de battement de coeur (s'il est injecte).
	if heartbeat != null and heartbeat.has_method("mark_pong"):
		heartbeat.call("mark_pong", str(multiplayer.get_remote_sender_id()))

func _send_pings() -> void:
	## v6.20 : ping periodique vers tous les pairs authentifies (serveur)
	## ou vers le serveur (client) ; le module de battement de coeur note
	## l envoi (dernier signal = ping jusqu au pong suivant).
	if mode == "":
		return
	if heartbeat != null and heartbeat.has_method("mark_ping_all"):
		heartbeat.call("mark_ping_all")
	if mode == "server":
		for id in _auth.keys():
			if bool(_auth[id]):
				rpc_id(int(id), "rpc_ping", Time.get_ticks_msec())
	elif bool(_auth.get(SERVER_ID, false)):
		rpc_id(SERVER_ID, "rpc_ping", Time.get_ticks_msec())

func _process(_delta: float) -> void:
	## fil principal uniquement : battement de coeur periodique (v6.20),
	## recuperation des resultats de taches prets et renvoi a chaque
	## demandeur (aucune attente bloquante).
	if mode != "":
		_ping_clock += _delta
		if _ping_clock >= ping_interval:
			_ping_clock = 0.0
			_send_pings()
	if mode != "server" or _jobs == null:
		return
	var n: int = int(_jobs.call("poll"))
	if n <= 0:
		return
	var results: Array = _jobs.call("take_results")
	for r in results:
		var d: Dictionary = r as Dictionary
		var tag: String = str(d.get("tag", ""))
		var ok: bool = bool(d.get("ok", false))
		var charge: String = ""
		if ok:
			var res: Variant = d.get("resultat", null)
			if typeof(res) == TYPE_DICTIONARY or typeof(res) == TYPE_ARRAY:
				charge = JSON.stringify(res)
			else:
				charge = str(res)
		else:
			charge = str(d.get("error", ""))
		var dest: int = int(d.get("dest", 0))
		if dest > 0:
			rpc_id(dest, "rpc_job_result", tag, ok, charge)
