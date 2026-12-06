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
