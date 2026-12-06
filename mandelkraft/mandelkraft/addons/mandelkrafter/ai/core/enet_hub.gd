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
