extends RefCounted

## tests headless de NetPeer.autoriser_outil (liste blanche des TOOLs
## distants cote serveur). aucun reseau reel : simple instance Node.

func _pair() -> Node:
	return load("res://addons/mandelkrafter/ai/net/net_peer.gd").new()

func test_dedup() -> String:
	var n: Node = _pair()
	var a: int = int(n.call("autoriser_outil", "sem_search"))
	var b: int = int(n.call("autoriser_outil", "sem_search"))
	if a != 1 or b != 1:
		return "dedup : le meme outil a ete compte deux fois (" + str(a) + " puis " + str(b) + ")"
	return ""

func test_plafond() -> String:
	var n: Node = _pair()
	for i: int in range(100):
		n.call("autoriser_outil", "outil_%d" % i)
	var max_autorises: int = int(load("res://addons/mandelkrafter/ai/net/net_tools.gd").get("MAX_AUTORISES"))
	if int(n.call("autoriser_outil", "autre")) > max_autorises:
		return "plafond de la liste blanche depasse"
	return ""

func test_liste_synchronisee() -> String:
	var n: Node = _pair()
	n.call("autoriser_outil", "list_files")
	var liste: Array = n.get("outils_autorises")
	if liste == null or not liste.has("list_files"):
		return "liste outils_autorises non synchronisee"
	return ""

func test_norme_nom() -> String:
	var n: Node = _pair()
	n.call("autoriser_outil", "  sem_search  ")
	var liste: Array = n.get("outils_autorises")
	if liste == null or not liste.has("sem_search"):
		return "nom d outil non normalise (espaces)"
	return ""
