extends RefCounted
## tests de JournalStore : add et ordre, vide refuse, tags plies,
## plafond, recherche et filtre par tag, remove, persistance et corrompu,
## export markdown et rapport. aucun reseau.

const TMP_DIR: String = "user://mk_journalkit_test"

func _store() -> RefCounted:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/journal_store.gd").new()
	s.set("chemin_fichier", TMP_DIR + "/journal.json")
	s.call("load_user")
	return s

	var _t: int = 5000

func _horloge() -> int:
	_t += 1
	return _t

func _store_horloge() -> RefCounted:
	var s: RefCounted = _store()
	s.set("_horloge", Callable(self, "_horloge"))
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

func test_add_et_ordre() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	var r1: Dictionary = s.call("add", "premiere entree", "travail")
	var r2: Dictionary = s.call("add", "deuxieme entree", "")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "les ajouts devraient reussir"
	var l: Array = s.call("list", 10)
	if l.size() != 2:
		return "2 entrees attendues"
	var premier: Dictionary = l[0] as Dictionary
	if int(premier.get("id", 0)) != int(r2.get("id", 0)):
		return "la plus recente entree devrait venir en premier"
	_wipe()
	return ""

func test_vide_refuse() -> String:
	_wipe()
	var s: RefCounted = _store()
	var r: Dictionary = s.call("add", "   ", "")
	if bool(r.get("ok", true)):
		return "un texte vide devrait etre refuse"
	if not str(r.get("error", "")).contains("vide"):
		return "l erreur devrait etre explicite"
	if int(s.call("count")) != 0:
		return "aucune entree ne devrait exister"
	_wipe()
	return ""

func test_tags_plies() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "entree taguee", " Trav , travail , ,URGENT ")
	var l: Array = s.call("by_tag", "travail")
	if l.size() != 1:
		return "le tag plie en minuscules devrait filtrer une entree"
	var e: Dictionary = l[0] as Dictionary
	var tags: Array = e.get("tags", [])
	if tags.size() != 2:
		return "les tags vides et doublons devraient partir, obtenu : " + str(tags.size())
	if str(tags[1]) != "urgent":
		return "le tag urgent devrait etre plie en minuscules"
	_wipe()
	return ""

func test_plafond() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	for i: int in range(260):
		s.call("add", "entree " + str(i), "")
	if int(s.call("count")) != 256:
		return "le plafond de 256 devrait tenir"
	var l: Array = s.call("list", 256)
	var derniere: Dictionary = l[l.size() - 1] as Dictionary
	if not str(derniere.get("texte", "")).contains("entree 3"):
		return "les plus anciennes devraient partir d abord"
	_wipe()
	return ""

func test_recherche() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "correction du shader", "travail")
	s.call("add", "reunion de suivi", "reunion")
	var l: Array = s.call("search", "SHADER")
	if l.size() != 1:
		return "la recherche devrait etre insensible a la casse"
	var lt: Array = s.call("search", "reunion")
	if lt.size() != 2:
		return "la recherche devrait couvrir le texte ET les tags"
	_wipe()
	return ""

func test_remove() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	var r: Dictionary = s.call("add", "entree a retirer", "")
	if not s.call("remove", int(r.get("id", 0))):
		return "remove devrait reussir pour un id connu"
	if bool(s.call("remove", 9999)):
		return "remove devrait echouer pour un id inconnu"
	if int(s.call("count")) != 0:
		return "l entree devrait avoir disparu"
	_wipe()
	return ""

func test_persistance_et_corrompu() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "entree persistee", "travail")
	var s2: RefCounted = _store()
	if int(s2.call("count")) != 1:
		return "une nouvelle instance devrait relire le journal"
	DirAccess.make_dir_recursive_absolute(TMP_DIR)
	var f: FileAccess = FileAccess.open(TMP_DIR + "/journal.json", FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	var s3: RefCounted = _store()
	if int(s3.call("count")) != 0:
		return "un fichier corrompu devrait donner un journal vide"
	_wipe()
	return ""

func test_export_et_rapport() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "entree exportee", "travail,urgent")
	var ex: Dictionary = s.call("export_markdown", TMP_DIR + "/export/journal.md")
	if not bool(ex.get("ok", false)):
		return "l export markdown devrait reussir"
	if int(ex.get("total", 0)) != 1:
		return "l export devrait compter 1 entree"
	var f: FileAccess = FileAccess.open(TMP_DIR + "/export/journal.md", FileAccess.READ)
	if f == null:
		return "le fichier exporte devrait exister"
	var txt: String = f.get_as_text()
	f.close()
	if not txt.contains("entree exportee") or not txt.contains("travail, urgent"):
		return "l export devrait contenir le texte et les tags"
	var rep: String = str(s.call("report"))
	if not rep.contains("1 entree"):
		return "le rapport devrait compter les entrees"
	_wipe()
	return ""
