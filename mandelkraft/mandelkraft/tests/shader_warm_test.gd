extends RefCounted
## tests headless de ShaderWarmer (shaderwarm). shaders d essai ecrits dans
## user://mk_shaderwarm_test/ (racine surchargee), chargement synchronise
## via warm_sync (deterministe) ; le chemin asynchrone est teste en gardes
## et comptage de demandes uniquement (aucune attente de frame).

const TMP: String = "user://mk_shaderwarm_test"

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
	DirAccess.make_dir_recursive_absolute(TMP + "/shaders")
	DirAccess.make_dir_recursive_absolute(TMP + "/shaders/profond")

func _sw() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/shader_warm.gd").new()

func _ecrire_shader(chemin: String, valide: bool) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if valide:
		f.store_string("shader_type canvas_item;\nvoid fragment() {\n\tCOLOR = vec4(1.0);\n}\n")
	else:
		f.store_string("ceci n est pas un shader ]]")
	f.close()

func test_scan() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	_ecrire_shader(TMP + "/shaders/profond/b.gdshader", true)
	_ecrire_shader(TMP + "/shaders/note.txt", true)
	var sw: RefCounted = _sw()
	var chemins: Array = sw.call("scan", TMP)
	if chemins.size() != 2:
		return "2 shaders attendus au scan, obtenus : " + str(chemins.size())
	var premier: String = str(chemins[0])
	if not premier.ends_with("a.gdshader"):
		return "le scan devrait etre trie"
	return ""

func test_warm_sync_ok() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	_ecrire_shader(TMP + "/shaders/profond/b.gdshader", true)
	var sw: RefCounted = _sw()
	var r: Dictionary = sw.call("warm_sync", TMP)
	if not bool(r.get("ok", false)):
		return "warm_sync devrait reussir : " + str(int(r.get("echecs", 0))) + " echec(s)"
	if int(r.get("charges", 0)) != 2:
		return "2 shaders devraient etre charges, obtenus : " + str(int(r.get("charges", 0)))
	var lus: Array = sw.call("loaded")
	if lus.size() != 2:
		return "loaded devrait compter 2 shaders"
	return ""

func test_warm_sync_echec() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/casse.gdshader", false)
	var sw: RefCounted = _sw()
	var r: Dictionary = sw.call("warm_sync", TMP)
	if bool(r.get("ok", true)):
		return "un shader casse devrait faire echouer warm_sync"
	if int(r.get("echecs", 0)) != 1:
		return "un seul echec attendu, obtenu : " + str(int(r.get("echecs", 0)))
	var fs: Array = sw.call("failed")
	if fs.size() != 1:
		return "failed devrait journaliser l echec"
	return ""

func test_warm_all_demandes() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	_ecrire_shader(TMP + "/shaders/profond/b.gdshader", true)
	var sw: RefCounted = _sw()
	var r: Dictionary = sw.call("warm_all")
	if not bool(r.get("ok", false)):
		return "warm_all devrait accepter les demandes : " + str(r.get("error", ""))
	if int(r.get("demandes", 0)) != 2:
		return "2 demandes attendues, obtenues : " + str(int(r.get("demandes", 0)))
	if bool(sw.call("is_warmed")):
		return "is_warmed devrait etre faux juste apres warm_all"
	var p: Dictionary = sw.call("poll_progress")
	if int(p.get("restants", -1)) < 0:
		return "poll_progress devrait compter les restants"
	sw.call("reset")
	if not bool(sw.call("is_warmed")):
		return "reset devrait vider la file"
	return ""

func test_aucun_shader() -> String:
	_wipe()
	var sw: RefCounted = _sw()
	var r1: Dictionary = sw.call("warm_sync", TMP)
	if bool(r1.get("ok", true)):
		return "warm_sync sans shader devrait echouer"
	if not str(r1.get("error", "")).contains("aucun shader"):
		return "message inattendu : " + str(r1.get("error", ""))
	var r2: Dictionary = sw.call("warm_all")
	if bool(r2.get("ok", true)):
		return "warm_all sans shader devrait echouer"
	return ""

func test_dossiers_caches_ignores() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	DirAccess.make_dir_recursive_absolute(TMP + "/shaders/.cache")
	_ecrire_shader(TMP + "/shaders/.cache/cache.gdshader", true)
	var sw: RefCounted = _sw()
	var chemins: Array = sw.call("scan", TMP)
	if chemins.size() != 1:
		return "les dossiers caches devraient etre ignores, obtenus : " + str(chemins.size())
	return ""

func test_double_scan_sans_doublon() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	var sw: RefCounted = _sw()
	var r1: Dictionary = sw.call("warm_sync", TMP)
	var r2: Dictionary = sw.call("warm_sync", TMP)
	if not bool(r2.get("ok", false)):
		return "un second warm_sync devrait reussir"
	var lus: Array = sw.call("loaded")
	if lus.size() != 1:
		return "loaded ne devrait pas compter de doublon, obtenu : " + str(lus.size())
	return ""

func test_report_et_racine_defaut() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	var sw: RefCounted = _sw()
	sw.set("racine", TMP)
	var chemins: Array = sw.call("scan")
	if chemins.size() != 1:
		return "la racine par defaut surchargee devrait servir au scan"
	var r: Dictionary = sw.call("warm_sync")
	var rep: String = str(sw.call("report"))
	if not rep.contains("1 charge(s)"):
		return "le report devrait compter les charges : " + rep
	return ""
