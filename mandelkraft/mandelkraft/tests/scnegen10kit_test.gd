# tests/scnegen10kit_test.gd - tests ScnGen10 - scnegen10kit - v18c-1000
extends RefCounted

func test_couvre_inclus() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if not k.couvre("1outil"): return "1outil devrait etre couvert"
	return ""

func test_couvre_exclus() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.couvre("alpha"): return "alpha ne devrait pas etre couvert"
	return ""

func test_couvre_chiffre() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if bool(k.couvre("1outil")) != true: return "cas chiffre inattendu"
	return ""

func test_couvre_vide() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.couvre(""): return "nom vide devrait etre refuse"
	return ""

func test_type_resolu_noeud() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("Node2D", {}) != "Node2D": return "Node2D attendu"
	return ""

func test_type_resolu_ressource() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("RefCounted", {}) != "RESSOURCE": return "RESSOURCE attendu"
	return ""

func test_type_resolu_arbitre() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("SceneTree", {}) != "ARBITRE": return "ARBITRE attendu"
	return ""

func test_type_resolu_chaine() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("MaClasse", {"MaClasse": "Node"}) != "Node": return "chaine resolue attendue"
	return ""

func test_type_resolu_inconnu() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("JamaisVu", {}) != "RESSOURCE": return "inconnu = RESSOURCE attendu"
	return ""

func test_type_resolu_boucle() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("A", {"A": "B", "B": "A"}) != "RESSOURCE": return "boucle d heritage mal bornee"
	return ""

func test_gabarit_scene() -> String:
	var k: ScnGen10 = ScnGen10.new()
	var g: String = k.gabarit_scene("res://x/y.gd", "Y", "Node2D")
	if not g.contains("load_steps=2"): return "gabarit scene : entete inattendu"
	if not g.contains("res://x/y.gd"): return "gabarit scene : chemin absent"
	if not g.contains('type="Node2D"'): return "gabarit scene : type absent"
	return ""

func test_gabarit_hote() -> String:
	var k: ScnGen10 = ScnGen10.new()
	var g: String = k.gabarit_hote("res://x/y.gd", "Y")
	if not g.contains("load_steps=3"): return "gabarit hote : entete inattendu"
	if not g.contains("meta/cible"): return "gabarit hote : meta cible absente"
	return ""

func test_gabarit_contenu() -> String:
	var k: ScnGen10 = ScnGen10.new()
	var g: String = k.gabarit_contenu("res://x/y.gd", "Y")
	if g.contains("script = ExtResource"): return "gabarit contenu : script attache par erreur"
	if not g.contains("ext_resource"): return "gabarit contenu : ressource absente"
	return ""

func test_nom_de_scene() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.nom_de_scene("", "a-b.c") != "a_b_c": return "assainissement inattendu"
	return ""
