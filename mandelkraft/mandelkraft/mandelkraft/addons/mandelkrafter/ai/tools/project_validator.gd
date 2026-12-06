extends RefCounted
## project_validator : validation de la structure du projet (module validator).
## v3.0 : run_all_self_tests() execute l auto-test de tous les modules
## installes dans ai/tools. v2.0 : retour {ok, verifications, problemes :
## [{file, issue}], avertissements : [{file, issue}]}, validate_file() pour
## un fichier seul. ascii pur, typage strict.

var problemes: Array = []
var avertissements: Array = []
var verifications: int = 0

func _check(cond: bool, file: String, issue: String) -> void:
	verifications += 1
	if not cond:
		problemes.append({"file": file, "issue": issue})

func _parse_chemin(ligne: String) -> String:
	if not ligne.contains("res://"):
		return ""
	return ligne.get_slice("res://", 1).rstrip("\"").strip_edges()

func _problemes_indentation(texte: String) -> int:
	var mauvais: int = 0
	for l_v in texte.split("\n"):
		var ligne: String = str(l_v)
		if ligne.begins_with("    ") or ligne.begins_with("\t "):
			mauvais += 1
	return mauvais

func validate_project() -> Dictionary:
	problemes = []
	avertissements = []
	verifications = 0
	_check(FileAccess.file_exists("res://project.godot"), "project.godot", "fichier projet absent")
	_check(DirAccess.dir_exists_absolute("res://addons/mandelkrafter"), "addons/mandelkrafter", "dossier addon absent")
	_check(FileAccess.file_exists("res://icon.svg"), "icon.svg", "icone absente")
	_check(FileAccess.file_exists("res://addons/mandelkrafter/plugin.cfg"), "addons/mandelkrafter/plugin.cfg", "plugin.cfg absent")
	var pf: FileAccess = FileAccess.open("res://project.godot", FileAccess.READ)
	if pf == null:
		return {"ok": false, "verifications": verifications, "problemes": problemes, "avertissements": avertissements}
	var in_auto: bool = false
	var noms_auto: Dictionary = {}
	for l_v in pf.get_as_text().split("\n"):
		var ligne: String = str(l_v).strip_edges()
		if ligne.begins_with("run/main_scene") and ligne.contains("res://"):
			var scene: String = _parse_chemin(ligne)
			_check(FileAccess.file_exists("res://" + scene), "project.godot", "scene principale introuvable : " + scene)
		if ligne.begins_with("[autoload]"):
			in_auto = true
			continue
		if ligne.begins_with("["):
			in_auto = false
			continue
		if in_auto and ligne.contains("res://"):
			var nom_auto: String = ligne.get_slice("=", 0).strip_edges()
			var rel: String = _parse_chemin(ligne)
			if rel != "":
				_check(FileAccess.file_exists("res://" + rel), "project.godot", "autoload introuvable : res://" + rel)
			if noms_auto.has(nom_auto):
				problemes.append({"file": "project.godot", "issue": "autoload duplique : " + nom_auto})
			else:
				noms_auto[nom_auto] = true
	pf.close()
	_scan_dossier("res://addons/mandelkrafter")
	return {"ok": problemes.is_empty(), "verifications": verifications, "problemes": problemes, "avertissements": avertissements}

func validate_file(path: String) -> Dictionary:
	problemes = []
	avertissements = []
	verifications = 0
	if not FileAccess.file_exists(path):
		return {"ok": false, "verifications": 1, "problemes": [{"file": path, "issue": "fichier absent"}], "avertissements": []}
	verifier_script(path)
	return {"ok": problemes.is_empty(), "verifications": verifications, "problemes": problemes, "avertissements": avertissements}

func verifier_script(chemin: String) -> void:
	verifications += 1
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		problemes.append({"file": chemin, "issue": "lecture impossible"})
		return
	var txt: String = f.get_as_text()
	f.close()
	if txt.strip_edges() == "":
		problemes.append({"file": chemin, "issue": "fichier vide"})
	var bad: int = 0
	for octet in txt.to_utf8_buffer():
		if octet > 127:
			bad += 1
	if bad > 0:
		problemes.append({"file": chemin, "issue": str(bad) + " octet(s) non ascii"})
	var mauvaise_indent: int = _problemes_indentation(txt)
	if mauvaise_indent > 0:
		avertissements.append({"file": chemin, "issue": str(mauvaise_indent) + " ligne(s) indentee(s) par espaces"})

func _scan_dossier(dossier: String) -> void:
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.begins_with("."):
			nom = d.get_next()
			continue
		var chemin: String = dossier.path_join(nom)
		if d.current_is_dir():
			_scan_dossier(chemin)
		elif nom.ends_with(".gd"):
			verifier_script(chemin)
		nom = d.get_next()
	d.list_dir_end()

func run_all_self_tests() -> Dictionary:
	var dossier: String = "res://addons/mandelkrafter/ai/tools"
	var modules: PackedStringArray = PackedStringArray()
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return {"ok": false, "modules": [], "echecs": 1, "resultat": "dossier introuvable : " + dossier}
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.ends_with(".gd"):
			modules.append(dossier.path_join(nom))
		nom = d.get_next()
	d.list_dir_end()
	modules.sort()
	var resultats: Array = []
	var echecs: int = 0
	for m_v in modules:
		var chemin: String = str(m_v)
		var module: Variant = load(chemin).new()
		if module == null or not (module as Object).has_method("self_test"):
			resultats.append({"module": chemin.get_file(), "ok": false, "resultat": "auto-test absent"})
			echecs += 1
			continue
		var res: Dictionary = (module as Object).call("self_test")
		var ok_m: bool = bool(res.get("ok", false))
		if not ok_m:
			echecs += 1
		resultats.append({"module": chemin.get_file(), "ok": ok_m, "resultat": str(res.get("resultat", "")), "notes": res.get("notes", [])})
	var total: int = modules.size()
	return {"ok": echecs == 0, "modules": resultats, "echecs": echecs, "resultat": str(total - echecs) + "/" + str(total) + " modules OK"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if _parse_chemin("AIAgentManager=\"*res://addons/mandelkrafter/servers/agent/ai_agent_manager.gd\"") != "addons/mandelkrafter/servers/agent/ai_agent_manager.gd":
		echecs += 1
		notes.append("parse_chemin : extraction incorrecte")
	if _problemes_indentation("func a():\n    return 1") != 1:
		echecs += 1
		notes.append("indentation : ligne a espaces non detectee")
	problemes = []
	verifications = 0
	_check(false, "x.gd", "test")
	if problemes.size() != 1 or verifications != 1:
		echecs += 1
		notes.append("check : compteurs incorrects")
	var avant: int = problemes.size()
	_scan_dossier("res://dossier_absent_zk/")
	if problemes.size() != avant:
		echecs += 1
		notes.append("scan : dossier absent mal gere")
	var vp: Dictionary = validate_project()
	if not vp.has("verifications") or not vp.has("problemes") or not vp.has("avertissements"):
		echecs += 1
		notes.append("validate_project : retour incomplet")
	if not has_method("run_all_self_tests"):
		echecs += 1
		notes.append("run_all_self_tests : methode absente")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
