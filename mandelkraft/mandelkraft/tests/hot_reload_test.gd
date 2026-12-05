extends RefCounted

const DIR_ESSAI: String = "user://tmp_hotreloadkit_test/"

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR_ESSAI):
		var dir: DirAccess = DirAccess.open(DIR_ESSAI)
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir():
				DirAccess.remove_absolute(DIR_ESSAI + nom)
			nom = dir.get_next()
		dir.list_dir_end()
		DirAccess.remove_absolute(DIR_ESSAI)

func _ecrire(nom: String, contenu: String) -> String:
	DirAccess.make_dir_recursive_absolute(DIR_ESSAI)
	var chemin: String = DIR_ESSAI + nom
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()
	return chemin

func test_debounce() -> String:
	var hr: HotReload = HotReload.new()
	if hr.debounce_ok(1000, 1400, 500):
		return "1400 - 1000 < 500 devrait etre refuse"
	if not hr.debounce_ok(1000, 1500, 500):
		return "1500 - 1000 >= 500 devrait passer"
	return ""

func test_tick_premier_passage() -> String:
	_wipe()
	_ecrire("a.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	hr.delai_ms = 0
	var r: Dictionary = hr.tick(1000, DIR_ESSAI, {})
	if not bool(r["tick"]) or not bool(r["premier"]):
		return "premier tick devrait initialiser l instantane"
	if not PackedStringArray(r["plan"]).is_empty():
		return "premier tick ne devrait rien replanifier"
	_wipe()
	return ""

func test_tick_debounce_refuse() -> String:
	_wipe()
	_ecrire("a.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	hr.tick(1000, DIR_ESSAI, {})
	var r: Dictionary = hr.tick(1200, DIR_ESSAI, {})
	if bool(r["tick"]):
		return "tick trop tot devrait etre refuse"
	_wipe()
	return ""

func test_tick_detecte_modification() -> String:
	_wipe()
	var chemin: String = _ecrire("a.gd", "A\n")
	var hr: HotReload = HotReload.new()
	hr.delai_ms = 0
	hr.tick(1000, DIR_ESSAI, {})
	_ecrire("a.gd", "BB\n")
	var r: Dictionary = hr.tick(2000, DIR_ESSAI, {})
	var plan: PackedStringArray = r["plan"]
	if plan.size() != 1:
		return "une modification attendue, obtenues " + str(plan.size())
	if not plan.has(chemin):
		return "fichier modifie attendu dans le plan"
	_wipe()
	return ""

func test_sauvegarde_bak() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	var r: Dictionary = hr.recharger(chemin)
	if not bool(r.get("ok", false)):
		return "rechargement valide devrait reussir"
	if not FileAccess.file_exists(chemin + ".bak"):
		return "sauvegarde .bak attendue"
	var f: FileAccess = FileAccess.open(chemin + ".bak", FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if lu != "extends RefCounted\n":
		return "contenu .bak inattendu"
	_wipe()
	return ""

func test_restore_dernier() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "A\n")
	var hr: HotReload = HotReload.new()
	hr.recharger(chemin)
	_ecrire("bon.gd", "BB\n")
	var r: Dictionary = hr.restore_dernier(chemin)
	if not bool(r.get("ok", false)):
		return "restauration devrait reussir"
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if lu != "A\n":
		return "contenu restaure inattendu"
	_wipe()
	return ""

func test_recharger_valide() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "extends RefCounted\nfunc ping() -> String:\n\treturn \"pong\"\n")
	var hr: HotReload = HotReload.new()
	var r: Dictionary = hr.recharger(chemin)
	if not bool(r.get("ok", false)):
		return "rechargement valide devrait reussir : " + String(r.get("error", ""))
	if hr.nb_ok != 1:
		return "statistique ok attendue a 1"
	_wipe()
	return ""

func test_recharger_invalide() -> String:
	_wipe()
	var chemin: String = _ecrire("mauvais.gd", "func (: erreur\n")
	var hr: HotReload = HotReload.new()
	var r: Dictionary = hr.recharger(chemin)
	if bool(r.get("ok", true)):
		return "rechargement invalide devrait echouer"
	if hr.nb_echecs != 1:
		return "statistique echec attendue a 1"
	_wipe()
	return ""

func test_historique_plafond() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	for i: int in range(40):
		hr.recharger(chemin)
	if hr.historique.size() != 32:
		return "historique attendu a 32, obtenu " + str(hr.historique.size())
	_wipe()
	return ""

func test_plan_cascade() -> String:
	var hr: HotReload = HotReload.new()
	var ch: Dictionary = {"modifies": ["res://a.gd", "res://b.gd"], "ajoutes": [], "supprimes": []}
	var deps: Dictionary = {"res://a.gd": ["res://b.gd"]}
	var ordre: PackedStringArray = hr.plan(ch, deps)
	if ordre.size() != 2:
		return "deux fichiers attendus dans le plan"
	if ordre[0] != "res://b.gd":
		return "la dependance b.gd devrait etre rechargee en premier"
	return ""
