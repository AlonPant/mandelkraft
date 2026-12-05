extends RefCounted
## tests de TemplateStore : add et remplacement, nom et contenu invalides,
## plafond, list et remove, variables detectees, render complet, variables
## manquantes refusees, write_render et persistance. aucun reseau.

const TMP_DIR: String = "user://mk_templatekit_test"

func _store() -> RefCounted:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/tools/template_store.gd").new()
	s.set("chemin_fichier", TMP_DIR + "/templates.json")
	s.call("load_user")
	return s

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var cible: String = chemin.path_join(nom)
		if d.current_is_dir():
			_rmpath(cible)
		else:
			DirAccess.remove_absolute(cible)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)

func test_add_et_remplacement() -> String:
	_wipe()
	var s: RefCounted = _store()
	var r1: Dictionary = s.call("add", "scene", "nom : {{nom_scene}}")
	if not bool(r1.get("ok", false)):
		return "l ajout devrait reussir"
	var r2: Dictionary = s.call("add", "scene", "contenu v2 {{nom_scene}}")
	if not bool(r2.get("ok", false)):
		return "le remplacement du meme nom devrait reussir"
	if int(s.call("count")) != 1:
		return "le meme nom devrait remplacer et non dupliquer"
	if str(s.call("get_tpl", "scene")) != "contenu v2 {{nom_scene}}":
		return "le contenu remplace devrait etre relu"
	_wipe()
	return ""

func test_nom_et_contenu_invalides() -> String:
	_wipe()
	var s: RefCounted = _store()
	var r: Dictionary = s.call("add", "Mauvais-Nom", "contenu")
	if bool(r.get("ok", true)):
		return "un nom invalide devrait etre refuse"
	var r2: Dictionary = s.call("add", "bon_nom", "   ")
	if bool(r2.get("ok", true)):
		return "un contenu vide devrait etre refuse"
	if not str(r.get("error", "")).contains("invalide"):
		return "l erreur de nom devrait etre explicite"
	_wipe()
	return ""

func test_plafond() -> String:
	_wipe()
	var s: RefCounted = _store()
	var plein: bool = true
	for i: int in range(128):
		var r: Dictionary = s.call("add", "tpl_" + str(i), "contenu " + str(i))
		if not bool(r.get("ok", false)):
			plein = false
	if not plein:
		return "128 gabarits devraient tenir"
	var r2: Dictionary = s.call("add", "tpl_128", "en trop")
	if bool(r2.get("ok", true)):
		return "le 129e gabarit devrait etre refuse"
	if not str(r2.get("error", "")).contains("plafond"):
		return "l erreur de plafond devrait etre explicite"
	_wipe()
	return ""

func test_list_et_remove() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "zeta", "z")
	s.call("add", "alpha", "a")
	var l: Array = s.call("list")
	if str(l[0]) != "alpha" or str(l[1]) != "zeta":
		return "la liste devrait etre triee"
	if not s.call("remove", "zeta"):
		return "remove devrait reussir pour un nom connu"
	if bool(s.call("remove", "zeta")):
		return "remove devrait echouer pour un nom deja supprime"
	if int(s.call("count")) != 1:
		return "un gabarit devrait rester"
	_wipe()
	return ""

func test_variables_detectees() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "rapport", "bonjour {{nom}}, score {{score}}, encore {{nom}}")
	var v: Array = s.call("variables", "rapport")
	if v.size() != 2:
		return "2 variables distinctes attendues (doublon supprime)"
	if str(v[0]) != "nom" or str(v[1]) != "score":
		return "les variables devraient suivre l ordre d apparition"
	if s.call("variables", "inconnu").size() != 0:
		return "un gabarit inconnu devrait donner une liste vide"
	_wipe()
	return ""

func test_render() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "rapport", "bonjour {{nom}}, score {{score}}")
	var r: Dictionary = s.call("render", "rapport", {"nom": "jules", "score": 42})
	if not bool(r.get("ok", false)):
		return "le rendu devrait reussir"
	if str(r.get("texte", "")) != "bonjour jules, score 42":
		return "rendu inattendu : " + str(r.get("texte", ""))
	var r2: Dictionary = s.call("render", "rapport", {"nom": "jules", "score": 1, "extra": "x"})
	if r2.get("inutiles", []).size() != 1:
		return "la variable inutile devrait etre signalee"
	var r3: Dictionary = s.call("render", "inconnu", {})
	if bool(r3.get("ok", true)):
		return "un gabarit inconnu devrait etre refuse"
	_wipe()
	return ""

func test_variables_manquantes() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "rapport", "bonjour {{nom}}, score {{score}}")
	var r: Dictionary = s.call("render", "rapport", {"nom": "jules"})
	if bool(r.get("ok", true)):
		return "une variable manquante devrait refuser le rendu"
	if not str(r.get("error", "")).contains("score"):
		return "l erreur devrait citer la variable manquante"
	if str(r.get("texte", "")) != "":
		return "aucun texte ne devrait etre produit"
	_wipe()
	return ""

func test_write_render_et_persistance() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "licence", "auteur : {{auteur}}\nannee : {{annee}}")
	var w: Dictionary = s.call("write_render", "licence", {"auteur": "jules", "annee": 2026}, TMP_DIR + "/gen/LICENCE.md")
	if not bool(w.get("ok", false)):
		return "l ecriture du rendu devrait reussir"
	var f: FileAccess = FileAccess.open(TMP_DIR + "/gen/LICENCE.md", FileAccess.READ)
	if f == null:
		return "le fichier rendu devrait exister"
	var txt: String = f.get_as_text()
	f.close()
	if not txt.contains("auteur : jules") or not txt.contains("annee : 2026"):
		return "le fichier rendu devrait contenir les variables substituees"
	var s2: RefCounted = _store()
	if int(s2.call("count")) != 1:
		return "une nouvelle instance devrait relire le coffre"
	var w2: Dictionary = s2.call("write_render", "inconnu", {}, TMP_DIR + "/gen/autre.md")
	if bool(w2.get("ok", true)):
		return "l ecriture d un gabarit inconnu devrait etre refusee"
	_wipe()
	return ""
