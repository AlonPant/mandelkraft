extends RefCounted

## tests headless du module contextkit (ContextCompactor). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/context_compactor.gd").new()

func test_objectif_vide() -> String:
	var t: RefCounted = _tool()
	if bool(t.call("compacte", "", []).get("ok", true)):
		return "objectif vide : refus attendu"
	return ""

func test_historique_vide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("compacte", "faire x", [])
	if not bool(r.get("ok", false)):
		return "historique vide : ok attendu"
	if not str(r.get("texte", "")).begins_with("objectif : faire x"):
		return "historique vide : objectif seul attendu"
	return ""

func test_compaction() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["tour 1 : lecture du fichier principal\ndetail", "tour 2 : patch applique\ndetail", "tour 3 : tests ok", "tour 4 : observation recente", "tour 5 : observation finale"]
	var r: Dictionary = t.call("compacte", "objectif de mission", hist)
	if not bool(r.get("ok", false)):
		return "compaction : echec"
	if int(r.get("compacts", 0)) != 2:
		return "compaction : 2 tours compresses attendus"
	var txt: String = str(r.get("texte", ""))
	if not txt.contains("tour 1 : lecture du fichier principal"):
		return "compaction : premiere ligne du tour 1 attendue"
	if txt.contains("detail"):
		return "compaction : les details des tours anciens doivent disparaitre"
	return ""

func test_dernieres_intactes() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["a", "b", "c", "observation recente\navec detail"]
	var txt: String = str(t.call("compacte", "obj", hist).get("texte", ""))
	if not txt.contains("observation recente\navec detail"):
		return "dernieres observations : intactes attendues"
	return ""

func test_plafond() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["x".repeat(3000), "y".repeat(3000), "z".repeat(3000), "w".repeat(3000)]
	var r: Dictionary = t.call("compacte", "obj", hist, 1000)
	if int(r.get("apres", 0)) > 1000:
		return "plafond : depasse"
	return ""

func test_taille_reduite() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["tour long ".repeat(100), "tour long 2 ".repeat(100), "tour long 3 ".repeat(100), "court"]
	var r: Dictionary = t.call("compacte", "obj", hist)
	if int(r.get("apres", 99999)) >= int(r.get("avant", 0)):
		return "taille : reduction attendue"
	return ""

func test_report_ok() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("compacte", "obj", ["a", "b", "c", "d"])
	if not str(t.call("report", r)).contains("tour(s) compact(s)"):
		return "report : format inattendu"
	return ""

func test_report_refus() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("compacte", "", [])
	if not str(t.call("report", r)).begins_with("contexte : REFUS"):
		return "report refus : inattendu"
	return ""
