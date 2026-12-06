# ============================================================================
#  v6.58 : reglages exposables : NetTools.max_debit variable (defaut 20,
#  borne 1-1000) + NetPeer.regler_debit(n) ; commande /net debit <n> et
#  /net max <n> (plafond de clients), /net outils et /net outil <nom>
#  retablies cote UI ; test comptes : jeton refuse quand les comptes sont
#  actives, login par compte ok, mauvais mot de passe refuse (faux store
#  de compte injecte, l AccountStore reel vit dans accountkit).
#  v6.57 : durcissements M3 : NetTools : limite de debit par pair (20
#  demandes / seconde glissante, refus "debit depasse") ; NetPeer : plafond
#  de clients (max_clients, defaut 16, kick avant tout echange) et signal
#  refus_journalise(peer, motif) alimente pour chaque refus (login jeton,
#  login compte, outil sans authentification, erreur d execution, debit,
#  plafond) ; tests : net_tools_test 13 tests, client_serveur_reel_test 7
#  tests (limite de clients, debit + journal serveur).
#  v6.56 : NetPeer : _on_server_lost accepte desormais l identifiant du pair
#  (le signal peer_disconnected passe un argument, l appel etait avorte et
#  l etat client jamais purge) ; NetTools mirroire de l arbre (liste blanche
#  d outils distants, dispatch injectable) ; tous les here-strings remis en
#  miroir de l arbre extrait ; tests renomes/ajoutes : remote_jobs_test
#  (glob du banc), net_tools_test, client_serveur_reel_test (cycle reel
#  client/serveur ENet : login, outil distant, refus, fichier par blocs,
#  deux clients, deconnexion) ; patch project.godot : autoload EnetHub
#  declare en forme quotee (l ancienne forme non quotee cassait le parseur).
#  v6.52 : correction : EnetHub : _on_serveur_perdu() connectee mais non declaree ; remise a zero complete ajoutee.
#  RE-COPIER ce monolithe.
# ============================================================================

#  v6.43 : decoupage de healthkit : net_heartbeat et remote_jobs transferes ici.
#  v6.43 : decoupage de healthkit : net_heartbeat et remote_jobs transferes ici.
#  v6.43 : chunkkit absorbe (transfert de fichiers).
#  v6.43 : enethubkit absorbe (reseau ENet).
# ============================================================================
#  build_mandelkraft_netkit.ps1 - MONOLITHE NETKIT v6.31 (HUB ENET
#  CLIENT / SERVEUR + TACHES LOURDES DISTANTES)
#  v6.31 : decoupage (accord de Jules) : AccountStore et ses tests sont
#  deplaces dans build_mandelkraft_accountkit.ps1 (l authentification va
#  encore grossir, le coeur reseau est stable). Chemin du fichier inchange
#  (addons/mandelkrafter/ai/net/account_store.gd) : NetPeer.comptes et les
#  TOOLs account_register / account_login continuent de fonctionner.
#  Mandelkraft : execute par build_mandelkraft_base.ps1 (liste blanche).
#  n ecrase jamais un fichier existant.
#  Feuille de route (architecture reseau) :
#   - separation stricte client / serveur : le serveur centralise la logique
#     lourde et les modeles IA, le client leger dialogue par ENet ;
#   - authentification obligatoire par jeton (rpc_login / rpc_login_ok) :
#     aucune requete de fichier sans jeton valide ;
#   - transfert de fichiers par blocs base64 avec empreinte sha256 :
#     assemblage integre refuse si un fragment manque ou si l empreinte
#     differe ; ecriture client confinee a user://net_inbox/ ;
#   - battement de coeur ping / pong pour detecter une rupture.
#  Apporte (aucun fichier existant reecrit ici) :
#   - addons/mandelkrafter/ai/net/net_chunker.gd : class_name NetChunker (RefCounted pur) :
#     encode_file, assemble, write_assembled (fonctions pures testables) ;
#   - addons/mandelkrafter/ai/net/net_peer.gd : class_name NetPeer (Node, un script pour
#     les deux roles) : start_server, connect_client, stop, rpcs
#     authentifies, rpc_file_request, rpc_file_part, ping / pong ;
#   - tests/net_chunker_test.gd : 5 tests headless (aller-retour complet,
#     corruption detectee, fragment manquant, serveur ENet cree et arrete,
#     gardes de soumission de taches distantes).
#  Port par defaut : 8080. Confinement serveur : lecture res:// seule,
#  chemins proteges refuses (module liveops si present).
#  v6.20 (tout le contenu v6.18 conserve, aucune regression) :
#   - battement de coeur reel : var heartbeat injectable (module heartkit),
#     ping periodique (ping_interval 5 s) vers tous les pairs authentifies,
#     rpc_pong note la vivance sur l instance partagee, enregistrement et
#     retrait automatiques des pairs a l authentification et a la deconnexion ;
#  v6.28 (tout le contenu v6.20 conserve, aucune regression) :
#   - authentification multi-comptes (v6.28 ; desormais livre par
#     build_mandelkraft_accountkit.ps1, voir note v6.31 ci-dessus) :
#     addons/mandelkrafter/ai/net/
#     account_store.gd : AccountStore (class_name, RefCounted) : comptes
#     {nom, sel aleatoire 16 octets, empreinte sha256(sel + mot de passe)}
#     persistes user://ia/accounts.json (atomique tmp/rename, corrompu =
#     vide) ; register_account (nom [a-z0-9_] 32 car, mot de passe 4 a 128
#     caracteres, doublon refuse, plafond 64 comptes), verify, has_account,
#     remove_account, list_accounts triee, count, reload, chemin_fichier
#     surchargeable ; JAMAIS de mot de passe ni d empreinte pre-hash sans
#     sel sur disque ;
#   - NetPeer : var comptes (AccountStore injectable) ; quand le serveur a
#     des comptes actives, le login par jeton SEUL est refuse (login par
#     compte obligatoire) ; nouveau rpc_login_account(nom, mot de passe)
#     cote serveur (verify sur AccountStore) et nouveau
#     connect_client_compte(nom, mot de passe, hote, port) cote client
#     (envoi automatique a la connexion) ; le mode jeton reste disponible
#     quand aucun compte n est active ;
#  v6.18 (tout le contenu v6.8.1 conserve, aucune regression) :
#   - taches lourdes distantes : un client authentifie soumet un script
#     res:// + une methode (request_job -> rpc_job_submit) ; le serveur
#     charge le script sur le fil appelant (JAMAIS dans un thread) puis
#     delegue au courtier RemoteJobs du monolithe remotekit (pool
#     HeavyRunner partage, repli synchrone sinon) ; les resultats prets
#     sont pollues dans _process et renvoyes au demandeur
#     (rpc_job_result -> signal job_resultat). charge utile serialisee
#     en JSON (dictionnaires et tableaux) ou str() sinon.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[NETKIT] Generation du hub ENet (serveur, client, blocs, empreintes, comptes multi-utilisateurs v6.28)..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# 1. NetChunker (addons/mandelkrafter/ai/net/net_chunker.gd) : class_name RefCounted pur.
#    typage strict, ascii, tabs. aucune dependance reseau : testable headless.
# ---------------------------------------------------------------------------
$NetChunker = @'
class_name NetChunker
extends RefCounted
## NetChunker : decoupage et reassemblage integre des fichiers transferes
## par le hub ENet.
##  - encode_file(chemin, taille_bloc) : lit le fichier, renvoie les blocs
##    base64, leur nombre et l empreinte sha256 du contenu complet ;
##  - assemble(fragments, total, empreinte) : reassemble et VERIFIE :
##    fragment manquant ou empreinte differente = refus sans ecriture ;
##  - write_assembled(chemin, fragments, total, empreinte) : assemble puis
##    ecrit (dossiers parents crees).
## typage strict, ascii.

const DEFAULT_CHUNK: int = 16384

func _sha256_hex(donnees: PackedByteArray) -> String:
	## empreinte sha256 hexadecimale d un tableau d octets.
	## PIEGE v6.24 : PackedByteArray n a PAS de sha256_text() (methode de
	## String uniquement) : passage obligatoire par HashingContext.
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(donnees)
	return ctx.finish().hex_encode()

func encode_file(path: String, chunk_size: int = DEFAULT_CHUNK) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "chunks": PackedStringArray(), "total": 0, "hash": ""}
	if not FileAccess.file_exists(path):
		out["error"] = "fichier introuvable : " + path
		return out
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if bytes.size() == 0:
		out["error"] = "fichier vide ou illisible : " + path
		return out
	var cs: int = clampi(chunk_size, 1024, 262144)
	out["hash"] = _sha256_hex(bytes)
	var chunks: PackedStringArray = PackedStringArray()
	var i: int = 0
	while i < bytes.size():
		var end: int = mini(i + cs, bytes.size())
		chunks.append(Marshalls.raw_to_base64(bytes.slice(i, end)))
		i += cs
	out["chunks"] = chunks
	out["total"] = chunks.size()
	out["ok"] = true
	return out

func assemble(parts: Dictionary, total: int, expected_hash: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "bytes": PackedByteArray()}
	if total <= 0:
		out["error"] = "total de fragments invalide"
		return out
	if parts.size() != total:
		out["error"] = "fragments manquants (" + str(parts.size()) + "/" + str(total) + ")"
		return out
	var all: PackedByteArray = PackedByteArray()
	var i: int = 0
	while i < total:
		if not parts.has(i):
			out["error"] = "fragment manquant : " + str(i)
			return out
		var raw: PackedByteArray = Marshalls.base64_to_raw(str(parts[i]))
		if raw.is_empty():
			out["error"] = "fragment illisible : " + str(i)
			return out
		all.append_array(raw)
		i += 1
	if expected_hash != "" and _sha256_hex(all) != expected_hash:
		out["error"] = "empreinte invalide : transfert corrompu"
		return out
	out["bytes"] = all
	out["ok"] = true
	return out

func write_assembled(path: String, parts: Dictionary, total: int, expected_hash: String) -> Dictionary:
	var a: Dictionary = assemble(parts, total, expected_hash)
	if not bool(a.get("ok", false)):
		return {"ok": false, "error": str(a.get("error", "")), "size": 0}
	var bytes: PackedByteArray = a.get("bytes", PackedByteArray())
	var parent: String = path.get_base_dir()
	if parent != "" and not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + path, "size": 0}
	f.store_buffer(bytes)
	f.close()
	return {"ok": true, "error": "", "size": bytes.size()}
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/net_chunker.gd" $NetChunker

# ---------------------------------------------------------------------------
# 2. NetPeer (addons/mandelkrafter/ai/net/net_peer.gd) : class_name Node, un script pour
#    les deux roles. typage strict, ascii, tabs.
# ---------------------------------------------------------------------------
$NetPeer = @'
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
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/net_peer.gd" $NetPeer
# ---------------------------------------------------------------------------
# 1.b NetTools (addons/mandelkrafter/ai/net/net_tools.gd) : class_name
#     RefCounted pur : liste blanche d outils distants (dedup, plafond 64),
#     dispatch injectable, charge bornee. le serveur execute les TOOLs
#     demandes par les clients authentifies (rpc_tool_request).
# ---------------------------------------------------------------------------
$NetTools = @'
class_name NetTools
extends RefCounted

## NetTools : execution de TOOLs du serveur pour les clients authentifies.
## le serveur declare une liste blanche d outils (vide = tout refuser) et un
## dispatch injectable (le _execute_tool de AIAgentManager en production,
## faux dispatch dans les tests). le client soumet {tag, outil, args} ; le
## serveur valide, execute sur son fil principal (JAMAIS dans un thread),
## borne la charge reponse (12000 caracteres) et renvoie le resultat au
## demandeur seul. aucune ecriture disque ici : le confinement d ecriture
## reste la responsabilite des TOOLs appeles (PathGuard).
## typage strict, ascii pur, aucun walrus.

const MAX_TAG: int = 64
const MAX_OUTIL: int = 48
const MAX_AUTORISES: int = 64
const MAX_CHARGE: int = 12000
## v6.57 : limite de debit par pair : MAX_DEBIT demandes par fenetre de
## FENETRE_DEBIT millisecondes (glissante). protege le fil principal du
## serveur contre un pair qui inonde rpc_tool_request.
const MAX_DEBIT: int = 20
const FENETRE_DEBIT: int = 1000

## liste blanche des outils executables a distance (vide = tout refuser).
var autorises: Array = []
## dispatch injectable : func(outil: String, args: Dictionary) -> Variant.
var dispatch: Callable = Callable()
## v6.57 : historique d estampilles (msec) par pair pour la fenetre glissante.
var debit: Dictionary = {}
## v6.58 : plafond reglable (const MAX_DEBIT = valeur par defaut).
var max_debit: int = MAX_DEBIT

func autorise_debit(peer: int) -> bool:
	## v6.57 : vrai si le pair n a pas depasse MAX_DEBIT demandes pendant
	## la fenetre glissante. enregistre la demande courante si autorisee.
	var maintenant: int = Time.get_ticks_msec()
	var historique: Array = debit.get(peer, [])
	var fenetre: Array = []
	for estampille in historique:
		if int(estampille) > maintenant - FENETRE_DEBIT:
			fenetre.append(int(estampille))
	if fenetre.size() >= max_debit:
		debit[peer] = fenetre
		return false
	fenetre.append(maintenant)
	debit[peer] = fenetre
	return true

func reinitialiser_debit() -> void:
	## v6.57 : vide l historique de debit (usage : tests, reprise apres
	## incident). ne touche ni a la liste blanche ni au dispatch.
	debit = {}

func autoriser(nom: String) -> int:
	## ajoute un outil a la liste blanche (deduplique, plafond 64).
	## rend le nombre d outils autorises.
	var n: String = nom.strip_edges()
	if n == "" or n.length() > MAX_OUTIL:
		return autorises.size()
	if not autorises.has(n) and autorises.size() < MAX_AUTORISES:
		autorises.append(n)
	return autorises.size()

func executer(peer: int, tag: String, outil: String, args: Dictionary) -> Dictionary:
	## valide la demande puis execute l outil via le dispatch. rend
	## {ok, charge, error} ; la charge ne part que vers le demandeur (peer).
	var out: Dictionary = {"ok": false, "charge": "", "error": ""}
	if int(peer) <= 0:
		out["error"] = "pair invalide"
		return out
	var t: String = str(tag).strip_edges()
	if t == "" or t.length() > MAX_TAG:
		out["error"] = "tag invalide"
		return out
	var o: String = str(outil).strip_edges()
	if o == "" or o.length() > MAX_OUTIL:
		out["error"] = "nom d outil invalide"
		return out
	if not autorise_debit(int(peer)):
		out["error"] = "debit depasse"
		return out
	if not autorises.has(o):
		out["error"] = "outil non autorise : " + o
		return out
	if not dispatch.is_valid():
		out["error"] = "dispatch absent"
		return out
	var res: Variant = dispatch.call(o, args)
	var charge: String = ""
	if typeof(res) == TYPE_DICTIONARY or typeof(res) == TYPE_ARRAY:
		charge = JSON.stringify(res)
	else:
		charge = str(res)
	if charge.length() > MAX_CHARGE:
		charge = charge.substr(0, MAX_CHARGE)
	if typeof(res) == TYPE_DICTIONARY and not bool(res.get("ok", true)):
		out["error"] = str(res.get("error", "outil en echec"))
		out["charge"] = charge
		return out
	out["ok"] = true
	out["charge"] = charge
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/net_tools.gd" $NetTools

# ---------------------------------------------------------------------------
# 3. tests/net_chunker_test.gd : 5 tests headless (aucun reseau reel).
# ---------------------------------------------------------------------------
$NetChunkerTest = @'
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
'@
Write-FileUtf8 "$TargetDir/tests/net_chunker_test.gd" $NetChunkerTest

Write-Host "[NETKIT] Module pret v6.31 (net_chunker + net_peer + 5 tests ; port 8080, authentification par jeton OU par compte multi-utilisateurs v6.28, transfert par blocs verifie, taches lourdes distantes branchees sur RemoteJobs, battement de coeur v6.20 ; comptes deplaces dans accountkit v6.31)." -ForegroundColor Green


# ============================================================================
#  build_mandelkraft_enethubkit.ps1 - MONOLITHE RESEAU ENET v6.41 (NOUVEAU)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/enet_hub.gd : EnetHub (AUTOLOAD sans
#     class_name, Node) : hub client / serveur ENet (port 8080 par defaut).
#     Cote serveur : ENetMultiplayerPeer.create_server, signaux
#     peer_connected / peer_disconnected, authentification client_login ->
#     server_login_ok (compte refuse sinon), heartbeat ping / pong toutes
#     les 5 s, deconnexion des pairs muets apres 3 battements manques.
#     Cote client : create_client, client_login envoye a la connexion,
#     pong repondu au ping. Aucune logique lourde dans les callbacks reseau
#     (deleguee aux files de l appelant) : jamais de blocage du fil reseau.
#   - tests/enet_hub_test.gd : 8 tests headless (sans reseau reel : machine
#     a etats testee par methodes pures).
#   - patch idempotent project.godot : autoload EnetHub ajoute apres
#     MissionControl si absent.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[ENETHUBKIT] installation du monolithe reseau ENet v6.41..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

$EnetHub = @'
extends Node

## EnetHub : hub client / serveur ENet pour mandelkraft.
## serveur : logique lourde et modeles IA ; client : leger.
## port 8080 par defaut, authentification client_login / server_login_ok,
## heartbeat ping / pong 5 s, deconnexion apres 3 battements manques.
## typage strict, ascii sans accents. AUCUN traitement lourd dans les
## callbacks reseau (delegue a l appelant).

signal peer_authentifie(peer_id: int)
signal peer_perdu(peer_id: int)
signal message_recu(canal: String, donnees: Dictionary)

const PORT_DEFAUT: int = 8080
const INTERVALLE_BATTEMENT: float = 5.0
const MAX_MANQUES: int = 3

var est_serveur: bool = false
var actif: bool = false
var comptes: Dictionary = {}
var manques: Dictionary = {}

func demarrer_serveur(port: int, comptes_fournis: Dictionary) -> String:
	if actif:
		return "deja actif"
	if port < 1024 or port > 65535:
		return "port hors bornes"
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = peer.create_server(port, 16)
	if err != OK:
		return "create_server : code " + str(err)
	multiplayer.multiplayer_peer = peer
	est_serveur = true
	actif = true
	comptes = comptes_fournis.duplicate()
	manques.clear()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	return "serveur actif sur le port " + str(port)

func demarrer_client(hote: String, port: int) -> String:
	if actif:
		return "deja actif"
	if hote.is_empty() or port < 1024 or port > 65535:
		return "hote ou port invalide"
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: int = peer.create_client(hote, port)
	if err != OK:
		return "create_client : code " + str(err)
	multiplayer.multiplayer_peer = peer
	est_serveur = false
	actif = true
	multiplayer.connected_to_server.connect(_envoyer_login)
	multiplayer.server_disconnected.connect(_on_serveur_perdu)
	return "client actif vers " + hote + ":" + str(port)

func _envoyer_login() -> void:
	rpc_id(1, "client_login", OS.get_environment("MK_USER"), OS.get_environment("MK_PASS"))

func _on_serveur_perdu() -> void:
	## la connexion au serveur est perdue : remise a zero complete du hub.
	actif = false
	est_serveur = false
	manques.clear()
	multiplayer.multiplayer_peer = null

func _on_peer_connected(id: int) -> void:
	manques[id] = 0

func _on_peer_disconnected(id: int) -> void:
	manques.erase(id)
	peer_perdu.emit(id)

@rpc("any_peer", "call_remote", "reliable")
func client_login(utilisateur: String, mot_de_passe: String) -> void:
	if not est_serveur:
		return
	var id: int = multiplayer.get_remote_sender_id()
	if comptes.get(utilisateur, "") == mot_de_passe and not str(mot_de_passe).is_empty():
		rpc_id(id, "server_login_ok", true)
		peer_authentifie.emit(id)
	else:
		rpc_id(id, "server_login_ok", false)
		multiplayer.multiplayer_peer.disconnect_peer(id)

@rpc("authority", "call_remote", "reliable")
func server_login_ok(accepte: bool) -> void:
	message_recu.emit("login_ok", {"accepte": accepte})

func battement_serveur() -> void:
	if not (actif and est_serveur):
		return
	for id in manques.keys():
		manques[id] = int(manques[id]) + 1
		if int(manques[id]) > MAX_MANQUES:
			multiplayer.multiplayer_peer.disconnect_peer(int(id))
			manques.erase(int(id))
			peer_perdu.emit(int(id))

func battement_client() -> void:
	if actif and not est_serveur:
		rpc_id(1, "client_pong")

@rpc("any_peer", "call_remote", "reliable")
func client_pong() -> void:
	if est_serveur:
		var id: int = multiplayer.get_remote_sender_id()
		manques[id] = 0

func arreter() -> void:
	if multiplayer != null and multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	actif = false
	est_serveur = false
	manques.clear()

func etat() -> Dictionary:
	return {"actif": actif, "serveur": est_serveur, "pairs": manques.size()}
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/enet_hub.gd" $EnetHub

$EnetHubTest = @'
extends RefCounted

## tests headless du module enethubkit (EnetHub, sans reseau reel :
## methodes pures et machine a etats).

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/enet_hub.gd").new()

func test_port_hors_bornes() -> String:
	var t: RefCounted = _tool()
	var r: String = t.call("demarrer_serveur", 80, {})
	if r != "port hors bornes":
		return "port bas : " + r
	var r2: String = t.call("demarrer_serveur", 70000, {})
	if r2 != "port hors bornes":
		return "port haut : " + r2
	return ""

func test_port_defaut() -> String:
	var t: RefCounted = _tool()
	if int(t.get("PORT_DEFAUT")) != 8080:
		return "port par defaut attendu : 8080"
	return ""

func test_client_invalide() -> String:
	var t: RefCounted = _tool()
	if t.call("demarrer_client", "", 8080) != "hote ou port invalide":
		return "hote vide accepte"
	if t.call("demarrer_client", "127.0.0.1", 1) != "hote ou port invalide":
		return "port bas accepte"
	return ""

func test_etat_initial() -> String:
	var t: RefCounted = _tool()
	var e: Dictionary = t.call("etat")
	if bool(e.get("actif", true)):
		return "etat initial : inactif attendu"
	if bool(e.get("serveur", true)):
		return "etat initial : ni serveur ni client"
	return ""

func test_arret_sans_peer() -> String:
	var t: RefCounted = _tool()
	t.call("arreter")
	var e: Dictionary = t.call("etat")
	if bool(e.get("actif", true)):
		return "arreter : actif devrait etre faux"
	return ""

func test_battements_serveur_inactif() -> String:
	var t: RefCounted = _tool()
	t.call("battement_serveur")
	t.call("battement_client")
	return ""

func test_max_manques() -> String:
	var t: RefCounted = _tool()
	if int(t.get("MAX_MANQUES")) != 3:
		return "MAX_MANQUES attendu : 3"
	if float(t.get("INTERVALLE_BATTEMENT")) != 5.0:
		return "intervalle attendu : 5.0"
	return ""

func test_comptes_copies() -> String:
	var t: RefCounted = _tool()
	var src: Dictionary = {"jules": "secret"}
	t.set("comptes", src.duplicate())
	src["intrus"] = "x"
	if t.get("comptes").has("intrus"):
		return "comptes : copie attendue, pas de reference"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/enet_hub_test.gd" $EnetHubTest

# patch idempotent project.godot : autoload EnetHub apres MissionControl
$ProjPath = "$TargetDir/project.godot"
if (Test-Path -LiteralPath $ProjPath) {
    $Proj = [System.IO.File]::ReadAllText($ProjPath)
    if ($Proj -notmatch "EnetHub") {
        $Proj = $Proj -replace "(MissionControl=\*res://[^\r\n]+)", "`$1`r`nEnetHub=`"*res://addons/mandelkrafter/ai/core/enet_hub.gd`""
        $__DirE = Split-Path -Parent $ProjPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Proj -and -not $Proj.EndsWith("`n")) { $Proj = $Proj + "`n" }; [System.IO.File]::WriteAllText($ProjPath, $Proj, $Utf8NoBom)
        Write-Host "autoload EnetHub ajoute a project.godot" -ForegroundColor Green
    } else {
        Write-Host "autoload EnetHub deja declare" -ForegroundColor DarkGray
    }
}


# ============================================================================
#  build_mandelkraft_chunkkit.ps1 - MONOLITHE TRANSFERT PAR BLOCS v6.41
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/chunk_tool.gd : ChunkTool (class_name,
#     RefCounted) : decoupage d un texte en blocs base64 indexes (taille de
#     bloc reglable, defaut 48 Ko) et reassemblage avec controle d integrite
#     SHA-256. Pur calcul, aucun reseau, aucun fichier : les blocs produits
#     transitent par les canaux de l appelant (EnetHub, console, export).
#   - tests/chunk_tool_test.gd : 8 tests headless.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[CHUNKKIT] installation du monolithe transfert par blocs v6.41..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

$ChunkTool = @'
class_name ChunkTool
extends RefCounted

## decoupage et reassemblage de textes en blocs base64 indexes avec
## controle d integrite SHA-256. pur calcul, aucun reseau, aucun fichier.
## typage strict, ascii sans accents.

const TAILLE_DEFAUT: int = 49152

func decoupe(texte: String, taille_bloc: int) -> Array:
	if taille_bloc < 256:
		taille_bloc = 256
	if taille_bloc > 262144:
		taille_bloc = 262144
	var octets: PackedByteArray = texte.to_utf8_buffer()
	var empreinte: String = texte.sha256_text()
	var blocs: Array = []
	var total: int = 0
	if octets.size() == 0:
		total = 1
	else:
		total = int(ceil(float(octets.size()) / float(taille_bloc)))
	for i in range(total):
		var debut: int = i * taille_bloc
		var fin: int = mini(debut + taille_bloc, octets.size())
		var morceau: PackedByteArray = octets.slice(debut, fin)
		blocs.append({
			"index": i,
			"total": total,
			"donnees": Marshalls.raw_to_base64(morceau),
			"empreinte": empreinte
		})
	return blocs

func reassemble(blocs: Array) -> Dictionary:
	if blocs.is_empty():
		return {"ok": false, "erreur": "aucun bloc"}
	var total: int = int(blocs[0].get("total", 0))
	if total <= 0 or blocs.size() != total:
		return {"ok": false, "erreur": "total incoherent"}
	var par_index: Dictionary = {}
	for b in blocs:
		var d: Dictionary = b
		var i: int = int(d.get("index", -1))
		if i < 0 or i >= total or par_index.has(i):
			return {"ok": false, "erreur": "index invalide ou double"}
		par_index[i] = str(d.get("donnees", ""))
	var octets: PackedByteArray = PackedByteArray()
	for i in range(total):
		var morceau: PackedByteArray = Marshalls.base64_to_raw(str(par_index[i]))
		if morceau.is_empty() and not str(par_index[i]).is_empty():
			return {"ok": false, "erreur": "bloc " + str(i) + " illisible"}
		octets.append_array(morceau)
	var texte: String = octets.get_string_from_utf8()
	var empreinte: String = str(blocs[0].get("empreinte", ""))
	if not empreinte.is_empty() and texte.sha256_text() != empreinte:
		return {"ok": false, "erreur": "empreinte SHA-256 differente"}
	return {"ok": true, "texte": texte, "blocs": total}

func report(r: Dictionary) -> String:
	if bool(r.get("ok", false)):
		return "chunk : " + str(int(r.get("blocs", 0))) + " bloc(s) reassembles"
	return "chunk : echec - " + str(r.get("erreur", "?"))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/chunk_tool.gd" $ChunkTool

$ChunkToolTest = @'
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
'@
Write-FileUtf8 "$TargetDir/tests/chunk_tool_test.gd" $ChunkToolTest

# 3. net_heartbeat.gd : ping / pong et detection de rupture (class_name NetHeartbeat)
# ---------------------------------------------------------------------------
$NetHeartbeat = @'
class_name NetHeartbeat
extends RefCounted

## battement de coeur du hub ENet : ping / pong periodiques, detection de
## rupture par delai d inactivite, purge des pairs muets. horloge injectable
## (Callable rendant des millisecondes) pour des tests deterministes, temps
## reel par defaut. aucun reseau propre, aucun arbre de scene.
## typage strict, ascii pur.

const DEFAULT_TIMEOUT_MS: int = 15000
const MAX_PEERS: int = 64

static var _shared_inst: NetHeartbeat = null

static func shared() -> NetHeartbeat:
	## instance unique partagee (motif telemetry) : l interface, le TOOL
	## heart_status et la couche reseau voient le MEME etat de surveillance.
	if _shared_inst == null:
		_shared_inst = NetHeartbeat.new()
	return _shared_inst

var timeout_ms: int = DEFAULT_TIMEOUT_MS:
	set(value):
		## delai borne (clampi 1000-120000) : une valeur absurde ne desactive
		## jamais la detection de rupture.
		timeout_ms = clampi(value, 1000, 120000)
var clock: Callable = Callable()

var _peers: Dictionary = {}

func _now() -> int:
	if clock.is_valid():
		return int(clock.call())
	return Time.get_ticks_msec()

func register_peer(id: String) -> Dictionary:
	## enregistre un pair surveille. doublon refuse, plafond 64.
	var out: Dictionary = {"ok": false, "error": ""}
	if id == "":
		out["error"] = "identifiant de pair vide"
		return out
	if _peers.has(id):
		out["error"] = "pair deja enregistre : " + id
		return out
	if _peers.size() >= MAX_PEERS:
		out["error"] = "plafond de pairs atteint (" + str(MAX_PEERS) + ")"
		return out
	var t: int = _now()
	_peers[id] = {"ping": t, "pong": -1}
	out["ok"] = true
	return out

func unregister_peer(id: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _peers.has(id):
		out["error"] = "pair inconnu : " + id
		return out
	_peers.erase(id)
	out["ok"] = true
	return out

func peer_count() -> int:
	return _peers.size()

func mark_ping(id: String) -> Dictionary:
	## note l envoi d un ping vers le pair.
	return _mark(id, "ping")

func mark_pong(id: String) -> Dictionary:
	## note la reception d un pong du pair.
	return _mark(id, "pong")

func mark_ping_all() -> int:
	## note un ping vers TOUS les pairs surveilles (envoi periodique de la
	## couche reseau) ; rend le nombre de pairs marques.
	var n: int = 0
	for id in _peers.keys():
		var p: Dictionary = _peers[id]
		p["ping"] = _now()
		n += 1
	return n

func is_alive(id: String) -> bool:
	## vivant si le dernier signal du pair date de moins de timeout_ms.
	## un pair jamais repondu reste vivant pendant le delai apres son
	## dernier ping (grace du demarrage).
	if not _peers.has(id):
		return false
	var p: Dictionary = _peers[id]
	var t: int = _now()
	var dernier: int = int(p.get("ping", t))
	var pong: int = int(p.get("pong", -1))
	if pong >= 0:
		dernier = maxi(dernier, pong)
	return (t - dernier) <= timeout_ms

func dead_peers() -> Array:
	## identifiants des pairs muets depuis plus de timeout_ms.
	var morts: Array = []
	for id in _peers.keys():
		if not is_alive(str(id)):
			morts.append(str(id))
	morts.sort()
	return morts

func purge_dead() -> Array:
	## retire tous les pairs muets et rend la liste de leurs identifiants.
	var morts: Array = dead_peers()
	for id in morts:
		_peers.erase(id)
	return morts

func stats() -> Dictionary:
	## {pairs, vivants, morts, timeout_ms}.
	var vivants: int = 0
	for id in _peers.keys():
		if is_alive(str(id)):
			vivants += 1
	return {"pairs": _peers.size(), "vivants": vivants, "morts": _peers.size() - vivants, "timeout_ms": timeout_ms}

func _mark(id: String, champ: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _peers.has(id):
		out["error"] = "pair inconnu : " + id
		return out
	var p: Dictionary = _peers[id]
	p[champ] = _now()
	out["ok"] = true
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/net_heartbeat.gd" $NetHeartbeat

# ---------------------------------------------------------------------------
# 4. tests/net_heartbeat_test.gd : 8 tests headless (horloge injectee).
# ---------------------------------------------------------------------------
$NetHeartbeatTest = @'
extends RefCounted
## tests du NetHeartbeat : vivance, rupture par horloge injectee, purge,
## plafond, doublon, pair inconnu, borne du delai, pairs independants.
## aucune horloge reelle : Callable deterministe.

var _t: int = 1000

func _clock() -> int:
	return _t

func _hb() -> RefCounted:
	var h: RefCounted = load("res://addons/mandelkrafter/ai/net/net_heartbeat.gd").new()
	h.set("timeout_ms", 15000)
	h.set("clock", Callable(self, "_clock"))
	return h

func test_enregistrement() -> String:
	var h: RefCounted = _hb()
	var r: Dictionary = h.call("register_peer", "client_a")
	if not bool(r.get("ok", false)):
		return "enregistrement attendu ok : " + str(r.get("error", ""))
	if int(h.call("peer_count")) != 1:
		return "un pair attendu"
	return ""

func test_doublon() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "client_a")
	var r: Dictionary = h.call("register_peer", "client_a")
	if bool(r.get("ok", true)):
		return "un doublon devrait etre refuse"
	return ""

func test_vivant_puis_rupture() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "client_a")
	if not bool(h.call("is_alive", "client_a")):
		return "un pair fraichement enregistre devrait etre vivant"
	_t += 10000
	if not bool(h.call("is_alive", "client_a")):
		return "vivant attendu a 10 s sans reponse (delai 15 s)"
	_t += 6000
	if bool(h.call("is_alive", "client_a")):
		return "rupture attendue a 16 s sans reponse"
	return ""

func test_pong_maintient_la_vivance() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "client_a")
	_t += 10000
	h.call("mark_pong", "client_a")
	_t += 14000
	if not bool(h.call("is_alive", "client_a")):
		return "vivant attendu 14 s apres le pong"
	_t += 2000
	if bool(h.call("is_alive", "client_a")):
		return "rupture attendue 16 s apres le pong"
	return ""

func test_purge_dead() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "vivant")
	h.call("register_peer", "mort")
	_t += 20000
	h.call("mark_pong", "vivant")
	var morts: Array = h.call("purge_dead")
	if morts.size() != 1 or str(morts[0]) != "mort":
		return "purge attendue du seul pair mort, obtenu : " + str(morts)
	if int(h.call("peer_count")) != 1:
		return "un seul pair devrait rester"
	if not bool(h.call("is_alive", "vivant")):
		return "le pair vivant devrait rester"
	return ""

func test_plafond() -> String:
	var h: RefCounted = _hb()
	var i: int = 0
	while i < 64:
		var r: Dictionary = h.call("register_peer", "pair_" + str(i))
		if not bool(r.get("ok", false)):
			return "enregistrement " + str(i) + " attendu ok"
		i += 1
	var r2: Dictionary = h.call("register_peer", "en_trop")
	if bool(r2.get("ok", true)):
		return "le 65e pair devrait etre refuse (plafond 64)"
	return ""

func test_pair_inconnu() -> String:
	var h: RefCounted = _hb()
	if bool(h.call("is_alive", "fantome")):
		return "un pair inconnu ne devrait pas etre vivant"
	var r: Dictionary = h.call("mark_pong", "fantome")
	if bool(r.get("ok", true)):
		return "un pong d un pair inconnu devrait etre refuse"
	var r2: Dictionary = h.call("unregister_peer", "fantome")
	if bool(r2.get("ok", true)):
		return "le retrait d un pair inconnu devrait echouer"
	return ""

func test_borne_delai_et_independance() -> String:
	var h: RefCounted = _hb()
	h.set("timeout_ms", -5)
	if int(h.get("timeout_ms")) != 1000:
		return "un delai negatif devrait etre borne au minimum 1000"
	h.set("timeout_ms", 5000)
	h.call("register_peer", "a")
	h.call("register_peer", "b")
	_t += 3000
	h.call("mark_pong", "b")
	_t += 3000
	if bool(h.call("is_alive", "a")):
		return "le pair a (6 s sans signal, delai 5 s) devrait etre mort"
	if not bool(h.call("is_alive", "b")):
		return "le pair b (pong il y a 3 s) devrait etre vivant"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/net_heartbeat_test.gd" $NetHeartbeatTest
# ---------------------------------------------------------------------------
# 5. remote_jobs.gd : courtier de taches lourdes (class_name RemoteJobs)
# ---------------------------------------------------------------------------
$RemoteJobs = @'
class_name RemoteJobs
extends RefCounted

## courtier de taches lourdes distantes pour le hub ENet : un client
## authentifie soumet une tache (script res:// + methode), le serveur la
## delegue au pool de threads partage (HeavyRunner) ou l execute en repli
## synchrone explicite. JAMAIS de load dans un thread : le script est
## charge par l appelant AVANT la soumission. les resultats prets sont
## recuperes sur le fil principal (poll + take_results) puis renvoyes au
## demandeur. plafond 64 taches en attente, tag unique.

const MAX_PENDING: int = 64

## force_sync : vrai = jamais de pool (repli synchrone force, usage test).
var force_sync: bool = false
var _pending: Dictionary = {}
var _done: Array = []

func submit(tag: String, callable: Callable, dest: int = 0) -> Dictionary:
	## soumet une tache : pool de threads partage si present, repli
	## synchrone sinon. rend {ok, mode, job} ou {ok: false, error}.
	var t: String = tag.strip_edges()
	if t == "":
		return {"ok": false, "error": "tag manquant"}
	if not callable.is_valid():
		return {"ok": false, "error": "callable invalide"}
	if _pending.has(t):
		return {"ok": false, "error": "tag deja en cours : " + t}
	if _pending.size() >= MAX_PENDING:
		return {"ok": false, "error": "file pleine (64 taches en attente)"}
	if not force_sync:
		var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
		if ResourceLoader.exists(hr_path):
			var hr: RefCounted = load(hr_path).call("shared")
			var job: int = int(hr.call("run", "remote_" + t, callable))
			if job >= 0:
				_pending[t] = dest
				return {"ok": true, "mode": "pool", "job": job}
	var res: Variant = callable.call()
	_done.append({"tag": t, "ok": true, "resultat": res, "dest": dest})
	return {"ok": true, "mode": "sync"}

func poll() -> int:
	## recupere les resultats du pool termines (fil principal uniquement).
	## rend le nombre de resultats prets.
	if not force_sync:
		var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
		if ResourceLoader.exists(hr_path):
			var hr: RefCounted = load(hr_path).call("shared")
			hr.call("poll")
			var results: Dictionary = hr.call("results")
			for cle in results.keys():
				var tag: String = str(cle)
				if not tag.begins_with("remote_"):
					continue
				tag = tag.trim_prefix("remote_")
				if not _pending.has(tag):
					continue
				var dest: int = int(_pending[tag])
				_pending.erase(tag)
				var r: Variant = results[cle]
				if typeof(r) == TYPE_DICTIONARY and (r as Dictionary).has("error"):
					_done.append({"tag": tag, "ok": false, "error": str((r as Dictionary).get("error", "")), "dest": dest})
				else:
					_done.append({"tag": tag, "ok": true, "resultat": r, "dest": dest})
	return _done.size()

func take_results() -> Array:
	## rend les resultats prets et vide la file (le serveur ENet les
	## renvoie ensuite au demandeur).
	var out: Array = _done
	var vide: Array = []
	_done = vide
	return out

func pending_count() -> int:
	## nombre de taches en attente dans le pool.
	return _pending.size()

func done_count() -> int:
	## nombre de resultats prets non encore recuperes.
	return _done.size()

func has_tag(tag: String) -> bool:
	## vrai si la tache est encore en attente.
	return _pending.has(tag.strip_edges())
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/remote_jobs.gd" $RemoteJobs

# ---------------------------------------------------------------------------
# 6. test_remote_jobs.gd : 7 tests headless
# ---------------------------------------------------------------------------
$TestRemote = @'
extends RefCounted

## tests du RemoteJobs : soumission synchrone (repli force), tag vide,
## callable invalide, vidage de file, plusieurs taches, resultat
## dictionnaire, dest transporte. aucun reseau, aucun pool (force_sync).

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/net/remote_jobs.gd").new()
	k.set("force_sync", true)
	return k

func _fabrique_chaine() -> String:
	return "valeur"

func _fabrique_dict() -> Dictionary:
	return {"a": 1}

func test_submit_sync() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("submit", "tache-a", Callable(self, "_fabrique_chaine"))
	if not bool(r.get("ok", false)):
		return "la soumission valide devrait aboutir : " + str(r.get("error", ""))
	if str(r.get("mode", "")) != "sync":
		return "sans pool (repli force), le mode devrait etre sync"
	if int(k.call("done_count")) != 1:
		return "un resultat devrait etre pret"
	var resultats: Array = k.call("take_results")
	var e: Dictionary = resultats[0]
	if str(e.get("tag", "")) != "tache-a" or str(e.get("resultat", "")) != "valeur":
		return "le resultat devrait porter le tag et la valeur"
	return ""

func test_tag_vide() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("submit", "  ", Callable(self, "_fabrique_chaine"))
	if bool(r.get("ok", true)):
		return "un tag vide devrait etre refuse"
	if not str(r.get("error", "")).contains("tag"):
		return "l erreur devrait nommer le tag"
	return ""

func test_callable_invalide() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("submit", "tache-b", Callable())
	if bool(r.get("ok", true)):
		return "un callable invalide devrait etre refuse"
	if not str(r.get("error", "")).contains("callable"):
		return "l erreur devrait nommer le callable"
	return ""

func test_take_results_vide() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "tache-c", Callable(self, "_fabrique_chaine"))
	k.call("take_results")
	if int(k.call("done_count")) != 0:
		return "la file devrait etre vide apres take_results"
	var second: Array = k.call("take_results")
	if second.size() != 0:
		return "un second take_results devrait rendre une liste vide"
	return ""

func test_plusieurs() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "un", Callable(self, "_fabrique_chaine"))
	k.call("submit", "deux", Callable(self, "_fabrique_chaine"))
	k.call("submit", "trois", Callable(self, "_fabrique_chaine"))
	var resultats: Array = k.call("take_results")
	if resultats.size() != 3:
		return "3 taches devraient rendre 3 resultats"
	if str(resultats[0].get("tag", "")) != "un" or str(resultats[2].get("tag", "")) != "trois":
		return "l ordre des resultats devrait etre conserve"
	return ""

func test_resultat_dictionnaire() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "dict", Callable(self, "_fabrique_dict"))
	var resultats: Array = k.call("take_results")
	var e: Dictionary = resultats[0]
	if (e.get("resultat", {}) as Dictionary).size() != 1:
		return "un resultat de type dictionnaire devrait etre conserve tel quel"
	return ""

func test_dest() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "tache-d", Callable(self, "_fabrique_chaine"), 7)
	var resultats: Array = k.call("take_results")
	var e: Dictionary = resultats[0]
	if int(e.get("dest", 0)) != 7:
		return "le destinataire devrait etre transporte dans le resultat"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/remote_jobs_test.gd" $TestRemote
# ---------------------------------------------------------------------------
# 5.b NetToolsTest (tests/net_tools_test.gd) : 10 tests headless de la
#     liste blanche et du dispatch injectable.
# ---------------------------------------------------------------------------
$NetToolsTest = @'
extends RefCounted

## tests unitaires de NetTools : liste blanche (dedup, plafond, vide),
## validation des demandes (pair, tag, outil, dispatch) et execution
## via dispatch injectable (charge JSON, troncature, echec remonte).
## aucun reseau, aucun fichier : testable headless.

func _make_kit() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/net/net_tools.gd").new()

func _dispatch_ok(outil: String, args: Dictionary) -> Variant:
	return {"ok": true, "outil": outil, "recu": str(args.get("a", ""))}

func test_autoriser_dedup() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "memoire_lire")
	k.call("autoriser", "memoire_lire")
	if int(k.get("autorises").size()) != 1:
		return "un doublon ne devrait pas etre ajoute deux fois"
	return ""

func test_autoriser_plafond() -> String:
	var k: RefCounted = _make_kit()
	for i: int in range(70):
		k.call("autoriser", "outil_" + str(i))
	if int(k.get("autorises").size()) != 64:
		return "la liste blanche devrait etre plafonnee a 64, elle vaut " + str(k.get("autorises").size())
	return ""

func test_autoriser_nom_invalide() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "  ")
	if int(k.get("autorises").size()) != 0:
		return "un nom vide devrait etre refuse"
	var long_nom: String = ""
	for i: int in range(60):
		long_nom += "a"
	k.call("autoriser", long_nom)
	if int(k.get("autorises").size()) != 0:
		return "un nom de plus de 48 caracteres devrait etre refuse"
	return ""

func test_executer_liste_vide_refuse() -> String:
	var k: RefCounted = _make_kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	var r: Dictionary = k.call("executer", 3, "t1", "memoire_lire", {})
	if bool(r.get("ok", true)):
		return "liste blanche vide devrait tout refuser"
	if not str(r.get("error", "")).contains("non autorise"):
		return "l erreur devrait nommer le refus de liste blanche"
	return ""

func test_executer_validation() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("executer", 0, "t", "o", {})
	if not str(r.get("error", "")).contains("pair"):
		return "un pair invalide devrait etre refuse"
	r = k.call("executer", 3, "  ", "o", {})
	if not str(r.get("error", "")).contains("tag"):
		return "un tag vide devrait etre refuse"
	r = k.call("executer", 3, "t", "", {})
	if not str(r.get("error", "")).contains("outil"):
		return "un nom d outil vide devrait etre refuse"
	return ""

func test_executer_dispatch_absent() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "memoire_lire")
	var r: Dictionary = k.call("executer", 3, "t", "memoire_lire", {})
	if bool(r.get("ok", true)):
		return "sans dispatch la demande devrait etre refusee"
	if not str(r.get("error", "")).contains("dispatch"):
		return "l erreur devrait nommer le dispatch absent"
	return ""

func test_executer_succes() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "memoire_lire")
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	var r: Dictionary = k.call("executer", 3, "t1", "memoire_lire", {"a": "b"})
	if not bool(r.get("ok", false)):
		return "la demande valide devrait aboutir : " + str(r.get("error", ""))
	if not str(r.get("charge", "")).contains("memoire_lire"):
		return "la charge devrait contenir le nom d outil"
	return ""

func test_executer_charge_tronquee() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "gros")
	k.set("dispatch", Callable(self, "_dispatch_gros"))
	var r: Dictionary = k.call("executer", 3, "t", "gros", {})
	if not bool(r.get("ok", false)):
		return "le dispatch devrait aboutir : " + str(r.get("error", ""))
	if str(r.get("charge", "")).length() > 12000:
		return "la charge devrait etre tronquee a 12000 caracteres"
	return ""

func _dispatch_gros(outil: String, args: Dictionary) -> Variant:
	var gros: String = ""
	for i: int in range(20000):
		gros += "x"
	return {"ok": true, "data": gros}

func test_executer_echec_dispatch() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "rate")
	k.set("dispatch", Callable(self, "_dispatch_rate"))
	var r: Dictionary = k.call("executer", 3, "t", "rate", {})
	if bool(r.get("ok", true)):
		return "un dispatch en echec devrait rendre ok=false"
	if not str(r.get("error", "")).contains("cible introuvable"):
		return "l erreur du dispatch devrait etre remontee"
	return ""

func _dispatch_rate(outil: String, args: Dictionary) -> Variant:
	return {"ok": false, "error": "cible introuvable"}
func test_debit_limite() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 20:
		if not bool(k.call("autorise_debit", 5)):
			return "la demande " + str(i) + " devrait passer dans le plafond"
		i += 1
	if bool(k.call("autorise_debit", 5)):
		return "la 21e demande d affilee devrait etre refusee"
	return ""

func test_debit_par_pair() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 20:
		if not bool(k.call("autorise_debit", 7)):
			return "le pair 7 devrait avoir son propre plafond"
		i += 1
	if not bool(k.call("autorise_debit", 8)):
		return "le pair 8 ne devrait pas etre penalise par le pair 7"
	if bool(k.call("autorise_debit", 7)):
		return "le pair 7 devrait etre limite"
	return ""

func test_debit_reinitialisation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 25:
		k.call("autorise_debit", 9)
		i += 1
	if bool(k.call("autorise_debit", 9)):
		return "le pair devrait etre limite"
	k.call("reinitialiser_debit")
	if not bool(k.call("autorise_debit", 9)):
		return "apres reinitialisation la demande devrait passer"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/net_tools_test.gd" $NetToolsTest
# ---------------------------------------------------------------------------
# 5.c ClientServeurTest (tests/client_serveur_reel_test.gd) : 5 tests bout
#     en bout d un vrai cycle client/serveur ENet local (ports 809x) : deux
#     API Multiplayer cohabitent dans le meme processus via des racines de
#     sous-arbres distinctes, polls manuels synchrones.
# ---------------------------------------------------------------------------
$ClientServeurTest = @'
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
var rec_refus: Array = []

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

func _sur_refus(peer: int, motif: String) -> void:
	rec_refus.append({"peer": int(peer), "motif": str(motif)})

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
	srv.refus_journalise.connect(_sur_refus)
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

func test_limite_clients() -> String:
	rec_partis = []
	rec_refus = []
	var srv_rac: Node = _racine("M3Srv6")
	var cli_rac: Node = _racine("M3Cli6")
	var p: Dictionary = _paire(srv_rac, cli_rac, "jeton-m3-f", 8097)
	if not bool(p.get("ok", false)):
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	var srv: Node = p["srv"]
	srv.set("max_clients", 1)
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var mp_cli2: SceneMultiplayer = SceneMultiplayer.new()
	var cli2_rac: Node = _racine("M3Cli6b")
	tree.set_multiplayer(mp_cli2, cli2_rac.get_path())
	var cli2: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	cli2.name = "NetPeer"
	cli2_rac.add_child(cli2)
	cli2.erreur_net.connect(_sur_erreur)
	var r: Dictionary = cli2.call("connect_client", "jeton-m3-f", "127.0.0.1", 8097)
	if not bool(r.get("ok", false)):
		cli2.call("stop")
		cli2.queue_free()
		_libere(p)
		_libere_racines(srv_rac, cli_rac, cli2_rac)
		return "la 3e connexion devrait partir : " + str(r.get("error", ""))
	var tours: int = 0
	while tours < 150 and rec_partis.is_empty():
		(p["mp_srv"] as SceneMultiplayer).poll()
		(p["mp_cli"] as SceneMultiplayer).poll()
		mp_cli2.poll()
		OS.delay_msec(8)
		tours += 1
	var auth2: bool = bool(cli2.call("is_authentifie", 1))
	cli2.call("stop")
	cli2.queue_free()
	_libere(p)
	_libere_racines(srv_rac, cli_rac, cli2_rac)
	if rec_partis.is_empty():
		return "le client au-dela du plafond aurait du etre deconnecte"
	if auth2:
		return "le client rejete ne devrait jamais etre authentifie"
	if rec_refus.is_empty() or not str(rec_refus[0].get("motif", "")).contains("plafond"):
		return "le refus de plafond devrait etre journalise : " + str(rec_refus)
	return ""

func test_debit_et_journal() -> String:
	rec_outils = []
	rec_erreurs = []
	rec_refus = []
	var srv_rac: Node = _racine("M3Srv7")
	var cli_rac: Node = _racine("M3Cli7")
	var p: Dictionary = _paire(srv_rac, cli_rac, "jeton-m3-g", 8098)
	if not bool(p.get("ok", false)):
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	(p["srv"] as Node).set("outils_autorises", ["sem_search"])
	(p["srv"] as Node).set("dispatch_outils", Callable(self, "_dispatch_test"))
	if not _attendre_auth(p):
		_libere(p)
		_libere_racines(srv_rac, cli_rac)
		return "authentification attendue"
	var envois: int = 0
	while envois < 25:
		(p["cli"] as Node).call("request_tool", "d" + str(envois), "sem_search", {"requete": str(envois)})
		envois += 1
	var tours: int = 0
	while tours < 400 and (_compte_outils_ok() < 20 or _compte_erreurs_debit() < 5):
		_poll(p, 1)
		tours += 1
	_libere(p)
	_libere_racines(srv_rac, cli_rac)
	if _compte_outils_ok() != 20:
		return "20 outils auraient du passer, recus : " + str(_compte_outils_ok())
	if _compte_erreurs_debit() < 5:
		return "5 refus de debit attendus, recus : " + str(_compte_erreurs_debit())
	if rec_refus.size() < 5:
		return "les refus de debit devraient etre journalises cote serveur : " + str(rec_refus.size())
	return ""

func _compte_outils_ok() -> int:
	var n: int = 0
	for r in rec_outils:
		if bool((r as Dictionary).get("ok", false)):
			n += 1
	return n

func _compte_erreurs_debit() -> int:
	var n: int = 0
	for e in rec_erreurs:
		if str(e).contains("debit depasse"):
			n += 1
	return n

func test_comptes_jeton_refuse() -> String:
	## v6.28/v6.58 : quand des comptes sont actives, le login par jeton seul
	## est refuse ; le login par compte (connect_client_compte) fonctionne,
	## un mauvais mot de passe est refuse. l AccountStore reel vit dans le
	## monolithe accountkit ; le test injecte un faux store (meme contrat
	## verify(nom, motdepasse) -> bool).
	rec_erreurs = []
	var srv_rac: Node = _racine("M3Srv9")
	var cli_rac: Node = _racine("M3Cli9")
	var p: Dictionary = _paire(srv_rac, cli_rac, "jeton-m3-h", 8099)
	if not bool(p.get("ok", false)):
		_libere_racines(srv_rac, cli_rac)
		return p.get("error", "paire impossible")
	(p["srv"] as Node).set("comptes", FauxComptes.new())
	var tours: int = 0
	while tours < 100 and rec_erreurs.is_empty():
		_poll(p, 1)
		tours += 1
	var jeton_refuse: bool = not bool((p["cli"] as Node).call("is_authentifie", 1))
	var jeton_motif: String = ""
	for e in rec_erreurs:
		if str(e).contains("comptes actives"):
			jeton_motif = str(e)
	if not jeton_refuse:
		_libere_racines(srv_rac, cli_rac)
		return "le login par jeton devrait etre refuse quand les comptes sont actives"
	if jeton_motif == "":
		_libere_racines(srv_rac, cli_rac)
		return "le refus de login jeton devrait nommer les comptes actives : " + str(rec_erreurs)
	var ok_compte: Dictionary = _connexion_compte(8099, "alice", "bon-mot-de-passe", true, srv_rac)
	var ko_compte: Dictionary = _connexion_compte(8099, "alice", "mauvais", false, srv_rac)
	_libere(p)
	_libere_racines(srv_rac, cli_rac)
	if not ok_compte.get("ok", false):
		return str(ok_compte.get("error", ""))
	if not ko_compte.get("ok", false):
		return str(ko_compte.get("error", ""))
	return ""

func _connexion_compte(port: int, nom: String, mdp: String, doit_reussir: bool, srv_rac: Node) -> Dictionary:
	## connecte un client de compte (racine et API Multiplayer dediees),
	## attend le verdict et libere. rend {"ok": true} si le verdict correspond.
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var cli_rac: Node = _racine("M3Compte" + str(nom.length()) + str(int(doit_reussir)))
	var mp_cli: SceneMultiplayer = SceneMultiplayer.new()
	tree.set_multiplayer(mp_cli, cli_rac.get_path())
	var cli: Node = load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()
	cli.name = "NetPeer"
	cli_rac.add_child(cli)
	cli.erreur_net.connect(_sur_erreur)
	var r: Dictionary = cli.call("connect_client_compte", nom, mdp, "127.0.0.1", port)
	if not bool(r.get("ok", false)):
		cli.call("stop")
		cli.queue_free()
		tree.set_multiplayer(null, cli_rac.get_path())
		cli_rac.queue_free()
		return {"ok": false, "error": "connexion compte : " + str(r.get("error", ""))}
	var tours: int = 0
	var auth: bool = false
	while tours < 300:
		(tree.get_multiplayer(srv_rac.get_path()) as SceneMultiplayer).poll()
		mp_cli.poll()
		OS.delay_msec(8)
		tours += 1
		auth = bool(cli.call("is_authentifie", 1))
		if auth:
			break
	cli.call("stop")
	cli.queue_free()
	tree.set_multiplayer(null, cli_rac.get_path())
	cli_rac.queue_free()
	if auth != doit_reussir:
		return {"ok": false, "error": "verdict inattendu pour " + nom + " (authentifie=" + str(auth) + ", attendu=" + str(doit_reussir) + ")"}
	return {"ok": true}

class FauxComptes extends RefCounted:
	## contrat minimal de l AccountStore injecte dans NetPeer.comptes.
	func verify(nom: String, motdepasse: String) -> bool:
		return str(nom) == "alice" and str(motdepasse) == "bon-mot-de-passe"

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
'@
Write-FileUtf8 "$TargetDir/tests/client_serveur_reel_test.gd" $ClientServeurTest
# ---------------------------------------------------------------------------
# --- sections fusionnees depuis build_mandelkraft_notifykit.ps1 (contenu byte-exact, v6.42) ---
# 4. verification du monolithe
$AllScripts = @($NetChunker, $NetChunkerTest, $NetPeer, $NetTools, $EnetHub, $EnetHubTest, $ChunkTool, $ChunkToolTest, $NetHeartbeat, $NetHeartbeatTest, $RemoteJobs, $TestRemote, $NetToolsTest, $ClientServeurTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[NETKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[NETKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[NETKIT] verification du monolithe OK" -ForegroundColor Green
