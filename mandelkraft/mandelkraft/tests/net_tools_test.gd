extends RefCounted

## tests headless du module net_tools (NetTools). pur calcul, aucun reseau.

func _kit() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/net/net_tools.gd").new()

func _dispatch_ok(outil: String, _args: Dictionary) -> Variant:
	return {"ok": true, "outil": outil}

func _dispatch_ko(_outil: String, _args: Dictionary) -> Variant:
	return {"ok": false, "error": "interdit"}

func test_nominal() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	k.call("autoriser", "sem_search")
	var r: Dictionary = k.call("executer", 7, "t1", "sem_search", {"requete": "net"})
	if not bool(r.get("ok", false)):
		return "nominal : echec " + String(r.get("error", ""))
	if not String(r.get("charge", "")).contains("sem_search"):
		return "nominal : charge inattendue"
	return ""

func test_liste_vide_refuse() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	var r: Dictionary = k.call("executer", 7, "t1", "sem_search", {})
	if bool(r.get("ok", false)):
		return "liste blanche vide : outil aurait du etre refuse"
	if not String(r.get("error", "")).contains("non autorise"):
		return "liste blanche vide : motif inattendu"
	return ""

func test_hors_liste_refuse() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	k.call("autoriser", "sem_search")
	var r: Dictionary = k.call("executer", 7, "t1", "write_file", {})
	if bool(r.get("ok", false)):
		return "hors liste : outil aurait du etre refuse"
	return ""

func test_dispatch_ko_transmis() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_ko"))
	k.call("autoriser", "sem_search")
	var r: Dictionary = k.call("executer", 7, "t1", "sem_search", {})
	if bool(r.get("ok", false)):
		return "dispatch en echec : ok aurait du etre faux"
	if String(r.get("error", "")) != "interdit":
		return "dispatch en echec : motif perdu"
	return ""

func test_tag_invalide() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	k.call("autoriser", "sem_search")
	if bool(k.call("executer", 7, "", "sem_search", {}).get("ok", true)):
		return "tag vide accepte"
	if bool(k.call("executer", 7, "x".repeat(65), "sem_search", {}).get("ok", true)):
		return "tag trop long accepte"
	return ""

func test_pair_invalide() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	k.call("autoriser", "sem_search")
	if bool(k.call("executer", 0, "t1", "sem_search", {}).get("ok", true)):
		return "pair 0 accepte"
	return ""

func test_charge_bornee() -> String:
	var k: RefCounted = _kit()
	k.set("dispatch", Callable(self, "_dispatch_gros"))
	k.call("autoriser", "sem_search")
	var r: Dictionary = k.call("executer", 7, "t1", "sem_search", {})
	if int(String(r.get("charge", "")).length()) > int(k.get("MAX_CHARGE")):
		return "charge non bornee"
	return ""

func _dispatch_gros(_outil: String, _args: Dictionary) -> Variant:
	return {"ok": true, "data": "y".repeat(50000)}

func test_autoriser_dedup_plafond() -> String:
	var k: RefCounted = _kit()
	var n1: int = int(k.call("autoriser", "sem_search"))
	var n2: int = int(k.call("autoriser", "sem_search"))
	if n1 != n2:
		return "deduplication de la liste blanche attendue"
	for i: int in range(100):
		k.call("autoriser", "outil_%d" % i)
	if int(k.call("autoriser", "autre")) > int(k.get("MAX_AUTORISES")):
		return "plafond de la liste blanche depasse"
	return ""
