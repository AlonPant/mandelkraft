extends RefCounted
## tests headless de RollbackStore (rollbackkit). le test du pont utilise
## le ProofLoop REEL du monolithe proofkit (instance fraiche, jamais
## l instance partagee). dossier d essai user://mk_rollbackkit_test/
## nettoye recursivement.

const TMP: String = "user://mk_rollbackkit_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = chemin + "/" + nom
		if d.current_is_dir():
			_rmpath(plein)
		else:
			d.remove(nom)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _rb() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/rollback_store.gd").new()

func test_snapshot_et_restore() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var s: Dictionary = rb.call("snapshot", TMP + "/a.gd", "version 1")
	if not bool(s.get("ok", false)):
		return "snapshot refuse : " + str(s.get("error", ""))
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if not bool(r.get("ok", false)):
		return "restore refuse : " + str(r.get("error", ""))
	if str(r.get("contenu", "")) != "version 1":
		return "le contenu restaure devrait etre l instantane"
	if int(rb.call("count")) != 0:
		return "restore devrait consommer l instantane"
	return ""

func test_restore_sans_snapshot() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var r: Dictionary = rb.call("restore", TMP + "/inconnu.gd")
	if bool(r.get("ok", true)):
		return "restore sans instantane devrait echouer"
	if not str(r.get("error", "")).contains("aucun instantane"):
		return "message inattendu : " + str(r.get("error", ""))
	return ""

func test_dernier_instantane_gagne() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	rb.call("snapshot", TMP + "/a.gd", "v1")
	rb.call("snapshot", TMP + "/a.gd", "v2")
	rb.call("snapshot", TMP + "/a.gd", "v3")
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if str(r.get("contenu", "")) != "v3":
		return "restore devrait rendre le dernier instantane"
	var r2: Dictionary = rb.call("restore", TMP + "/a.gd")
	if str(r2.get("contenu", "")) != "v2":
		return "le second restore devrait rendre l avant-dernier"
	return ""

func test_plafond_par_fichier() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var i: int = 0
	while i < 12:
		rb.call("snapshot", TMP + "/a.gd", "v" + str(i))
		i += 1
	if int(rb.call("count")) != 8:
		return "le plafond de 8 instantanes par fichier devrait tenir, obtenu : " + str(int(rb.call("count")))
	var snaps: Array = rb.call("snapshots", TMP + "/a.gd")
	if snaps.size() != 8:
		return "snapshots devrait lister 8 metadonnees"
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if str(r.get("contenu", "")) != "v11":
		return "le plus ancien devrait avoir ete evince (pop_front)"
	return ""

func test_pont_proofloop() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var proof: RefCounted = load("res://addons/mandelkrafter/ai/core/proof_loop.gd").new()
	rb.set("proof", proof)
	rb.call("snapshot", TMP + "/a.gd", "etat sain")
	var emp: String = "essai-identique-1"
	var n1: Dictionary = rb.call("note_failure", TMP + "/a.gd", emp)
	if not bool(n1.get("ok", false)):
		return "note_failure refuse : " + str(n1.get("error", ""))
	if bool(n1.get("rollback_conseille", true)):
		return "un seul echec ne devrait pas conseiller le rollback"
	rb.call("note_failure", TMP + "/a.gd", emp)
	var n3: Dictionary = rb.call("note_failure", TMP + "/a.gd", emp)
	if not bool(n3.get("rollback_conseille", false)):
		return "3 echecs identiques devraient conseiller le rollback"
	if not bool(rb.call("rollback_needed", TMP + "/a.gd", emp)):
		return "rollback_needed devrait confirmer avec un instantane present"
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if str(r.get("contenu", "")) != "etat sain":
		return "le rollback devrait rendre l etat sain"
	return ""

func test_rollback_needed_sans_pont() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	rb.call("snapshot", TMP + "/a.gd", "x")
	if bool(rb.call("rollback_needed", TMP + "/a.gd", "emp")):
		return "sans pont, rollback_needed devrait renvoyer faux"
	return ""

func test_gardes() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var s1: Dictionary = rb.call("snapshot", "", "x")
	if bool(s1.get("ok", true)):
		return "un chemin vide devrait etre refuse"
	var n1: Dictionary = rb.call("note_failure", "", "")
	if bool(n1.get("ok", true)):
		return "note_failure sans chemin ni empreinte devrait etre refuse"
	var c1: bool = bool(rb.call("clear", TMP + "/inconnu.gd"))
	if c1:
		return "clear d un chemin inconnu devrait echouer"
	return ""

func test_plafond_fichiers_et_report() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var i: int = 0
	var refuse: bool = false
	while i < 70:
		var s: Dictionary = rb.call("snapshot", TMP + "/f" + str(i) + ".gd", "x")
		if not bool(s.get("ok", false)):
			refuse = true
			break
		i += 1
	if not refuse:
		return "le plafond de 64 fichiers suivis devrait finir par refuser"
	var fs: Array = rb.call("fichiers")
	if fs.size() != 64:
		return "64 fichiers suivis attendus, obtenus : " + str(fs.size())
	var rep: String = str(rb.call("report"))
	if not rep.contains("64"):
		return "le report devrait compter les fichiers suivis"
	rb.call("clear_all")
	if int(rb.call("count")) != 0:
		return "clear_all devrait vider les piles"
	return ""
