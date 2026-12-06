extends RefCounted
## release_note : note de version markdown (module whatsnewkit).
## v1.0 : s appuie sur whatsnew (chargement croise) pour extraire les
## entrees d une version donnee et produire une note markdown (titre,
## sections par monolithe). ecriture optionnelle. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var version: String = str(args.get("version", "")).lstrip("v")
	if version == "":
		return {"ok": false, "error": "argument version manquant"}
	var dossier: String = str(args.get("dossier", "res://"))
	var chemin_wn: String = "res://addons/mandelkrafter/ai/tools/whatsnew.gd"
	if not ResourceLoader.exists(chemin_wn):
		return {"ok": false, "error": "module whatsnew introuvable : executez d abord le monolithe whatsnewkit"}
	var wn: RefCounted = load(chemin_wn).new()
	var r: Dictionary = (wn as Object).call("run", {"action": "dossier", "dossier": dossier})
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": str(r.get("error", ""))}
	var cible: Array = []
	for e_v in r.get("entrees", []) as Array:
		var ed: Dictionary = e_v
		if str(ed["version"]) == version:
			cible.append(ed)
	if cible.is_empty():
		return {"ok": false, "error": "aucune entree pour la version v" + version}
	cible.sort_custom(_tri_fichier)
	var md: PackedStringArray = PackedStringArray()
	md.append("# Note de version v" + version)
	md.append("")
	md.append(str(cible.size()) + " changement(s) :")
	md.append("")
	var courant: String = ""
	for e_v in cible:
		ed = e_v
		if str(ed["fichier"]) != courant:
			courant = str(ed["fichier"])
			md.append("## " + courant)
		md.append("- " + str(ed["texte"]))
	var texte_md: String = "\n".join(md) + "\n"
	var chemin_out: String = str(args.get("path", ""))
	if chemin_out != "":
		var tmp_out: String = chemin_out + ".tmp"
		var f: FileAccess = FileAccess.open(tmp_out, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture impossible : " + chemin_out}
		f.store_string(texte_md)
		f.close()
		if not DirAccess.rename_absolute(tmp_out, chemin_out):
			DirAccess.remove_absolute(tmp_out)
			return {"ok": false, "error": "renommage impossible : " + chemin_out}
	var resume: String = "note v" + version + " : " + str(cible.size()) + " changement(s)"
	if chemin_out != "":
		resume += ", ecrite dans " + chemin_out
	return {"ok": true, "markdown": texte_md, "resultat": resume}

func _tri_fichier(a: Variant, b: Variant) -> bool:
	return str((a as Dictionary)["fichier"]) < str((b as Dictionary)["fichier"])

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var rep: String = "user://zk_release"
	DirAccess.make_dir_recursive_absolute(rep)
	var f: FileAccess = FileAccess.open(rep + "/build_mandelkraft_test.ps1", FileAccess.WRITE)
	f.store_string("#  v2.0 : fonctionnalite X.\n#  v2.1 : correctif Y.\n")
	f.close()
	var chemin_wn: String = "res://addons/mandelkrafter/ai/tools/whatsnew.gd"
	if not ResourceLoader.exists(chemin_wn):
		DirAccess.remove_absolute(rep + "/build_mandelkraft_test.ps1")
		DirAccess.remove_absolute(rep)
		return {"ok": true, "tests": 0, "echecs": 0, "notes": PackedStringArray(["whatsnew absent : tests de charges croises ignores"]), "resultat": "OK : tests croises ignores (whatsnew absent)"}
	var r1: Dictionary = run({"version": "2.0", "dossier": rep})
	if not bool(r1.get("ok", false)) or not str(r1.get("markdown", "")).contains("fonctionnalite X"):
		echecs += 1
		notes.append("note 2.0 : markdown incorrect")
	var r2: Dictionary = run({"version": "2.1", "dossier": rep, "path": rep + "/note.md"})
	if not bool(r2.get("ok", false)) or FileAccess.get_file_as_string(rep + "/note.md") != str(r2.get("markdown", "")):
		echecs += 1
		notes.append("note 2.1 : ecriture incorrecte")
	var e1: Dictionary = run({"version": "9.9", "dossier": rep})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("version inexistante acceptee")
	DirAccess.remove_absolute(rep + "/build_mandelkraft_test.ps1")
	DirAccess.remove_absolute(rep + "/note.md")
	DirAccess.remove_absolute(rep)
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
