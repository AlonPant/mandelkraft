extends RefCounted
## dep_check : controle des dependances de scripts (module validator).
## v3.0 : scan recursif des fichiers .gd, extraction des references
## preload("res://...") et load("res://...") (user:// accepte aussi),
## signalement des references manquantes et des scripts orphelins (jamais
## references par un preload / load ; heuristic : class_name et scenes non
## pris en compte). ascii pur, typage strict.

const REGEX_REF: String = "(?:preload|load)\\([\"']((?:res|user)://[^\"']+)[\"']\\)"
const DOSSIERS_IGNORES: Array = [".godot", ".tmp", "backup", "zk_dep_test"]

func _scanner(dossier: String, scripts: PackedStringArray, references: Dictionary) -> void:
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
			var ignore: bool = false
			for ig_v in DOSSIERS_IGNORES:
				if nom == str(ig_v):
					ignore = true
					break
			if not ignore:
				_scanner(chemin, scripts, references)
		elif nom.ends_with(".gd"):
			scripts.append(chemin)
			_extraire(chemin, references)
		nom = d.get_next()
	d.list_dir_end()

func _extraire(chemin: String, references: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var txt: String = f.get_as_text()
	f.close()
	var reg: RegEx = RegEx.create_from_string(REGEX_REF)
	var m: RegExMatch = reg.search(txt)
	while m != null:
		var ref: String = m.get_string(1)
		if not references.has(ref):
			references[ref] = []
		(references[ref] as Array).append(chemin)
		m = reg.search(txt, m.get_end())

func run(args: Dictionary) -> Dictionary:
	var racine: String = str(args.get("racine", "res://"))
	var orphelins: PackedStringArray = PackedStringArray()
	var chercher_orphelins: bool = str(args.get("orphelins", "1")) == "1"
	var scripts: PackedStringArray = PackedStringArray()
	var references: Dictionary = {}
	_scanner(racine, scripts, references)
	var manquantes: Array = []
	for ref_v in references.keys():
		var ref: String = str(ref_v)
		if not FileAccess.file_exists(ref) and not DirAccess.dir_exists_absolute(ref):
			for src_v in references[ref]:
				manquantes.append({"file": str(src_v), "ref": ref})
	if chercher_orphelins:
		for s_v in scripts:
			var s: String = str(s_v)
			if not references.has(s):
				orphelins.append(s)
	var txt: String = str(scripts.size()) + " script(s) scanne(s)"
	if manquantes.size() > 0:
		txt += ", " + str(manquantes.size()) + " reference(s) manquante(s)"
	if orphelins.size() > 0:
		txt += ", " + str(orphelins.size()) + " script(s) orphelin(s)"
	if manquantes.is_empty() and orphelins.is_empty():
		txt += ", aucune anomalie"
	return {"ok": manquantes.is_empty(), "scannes": scripts.size(), "manquantes": manquantes, "orphelins": orphelins, "resultat": txt}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var dossier_t: String = "user://zk_dep_test"
	DirAccess.make_dir_recursive_absolute(dossier_t)
	var fa: FileAccess = FileAccess.open(dossier_t + "/a.gd", FileAccess.WRITE)
	if fa != null:
		fa.store_string("extends RefCounted\nvar b = load(\"" + dossier_t + "/b.gd\")\nvar y = load(\"user://zk_absent_zk.gd\")\n")
		fa.close()
	var fb: FileAccess = FileAccess.open(dossier_t + "/b.gd", FileAccess.WRITE)
	if fb != null:
		fb.store_string("extends RefCounted\n")
		fb.close()
	var fc: FileAccess = FileAccess.open(dossier_t + "/c.gd", FileAccess.WRITE)
	if fc != null:
		fc.store_string("extends RefCounted\n")
		fc.close()
	if fa == null or fb == null or fc == null:
		return {"ok": false, "tests": 4, "echecs": 1, "notes": PackedStringArray(["preparation des fichiers de test impossible"]), "resultat": "ECHEC : environnement user:// indisponible"}
	var r1: Dictionary = run({"racine": dossier_t, "orphelins": "1"})
	if int(r1.get("scannes", 0)) != 3:
		echecs += 1
		notes.append("scan : nombre de scripts incorrect")
	var manq: Array = r1.get("manquantes", [])
	if manq.size() != 1 or str((manq[0] as Dictionary).get("ref", "")) != "user://zk_absent_zk.gd":
		echecs += 1
		notes.append("manquantes : reference absente mal signalee")
	var orph: PackedStringArray = r1.get("orphelins", []) as PackedStringArray
	if not orph.has(dossier_t + "/c.gd") or orph.has(dossier_t + "/b.gd"):
		echecs += 1
		notes.append("orphelins : c.gd attendu, b.gd reference")
	var r2: Dictionary = run({"racine": dossier_t, "orphelins": "0"})
	if ((r2.get("orphelins", []) as PackedStringArray).size()) != 0:
		echecs += 1
		notes.append("orphelins : option desactivee ignoree")
	var r3: Dictionary = run({"racine": "user://zk_dossier_absent_zk"})
	if int(r3.get("scannes", -1)) != 0 or not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("racine absente : retour incorrect")
	DirAccess.remove_absolute(dossier_t + "/a.gd")
	DirAccess.remove_absolute(dossier_t + "/b.gd")
	DirAccess.remove_absolute(dossier_t + "/c.gd")
	DirAccess.remove_absolute(dossier_t)
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
