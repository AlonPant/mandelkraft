extends RefCounted
## version_file : gestion du fichier res://VERSION (module semverkit).
## v3.0 : actions lire, definir, bump (major / minor / patch) et journal.
## ecriture dans res://VERSION (possible dans l editeur Godot), journal
## horodate dans user://versions_journal.log. utilise semver_cmp si present
## pour valider les versions. ascii pur, typage strict.

const CHEMIN_VERSION: String = "res://VERSION"
const CHEMIN_JOURNAL: String = "user://versions_journal.log"

func _valide(v: String) -> bool:
	var chemin_sv: String = "res://addons/mandelkrafter/ai/tools/semver_cmp.gd"
	if ResourceLoader.exists(chemin_sv):
		var sv: RefCounted = load(chemin_sv).new()
		return bool((sv as Object).call("run", {"action": "valide", "a": v}).get("ok", false))
	var s: String = v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	var noyau: String = s.get_slice("-", 0)
	var parts: PackedStringArray = noyau.split(".")
	if parts.size() != 3:
		return false
	for p in parts:
		if not str(p).is_valid_int():
			return false
	return true

func _bump(v: String, niveau: String) -> String:
	var s: String = v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	var noyau: String = s.get_slice("-", 0)
	var parts: PackedStringArray = noyau.split(".")
	var nums: Array = [int(parts[0]), int(parts[1]), int(parts[2])]
	var idx: int = 2
	if niveau == "major":
		idx = 0
	elif niveau == "minor":
		idx = 1
	nums[idx] = int(nums[idx]) + 1
	for k in range(idx + 1, 3):
		nums[k] = 0
	return "%d.%d.%d" % [nums[0], nums[1], nums[2]]

func _journaliser(chemin_journal: String, ligne: String) -> void:
	var f: FileAccess = null
	if FileAccess.file_exists(chemin_journal):
		f = FileAccess.open(chemin_journal, FileAccess.READ_WRITE)
		if f != null:
			f.seek_end()
	else:
		f = FileAccess.open(chemin_journal, FileAccess.WRITE)
	if f != null:
		f.store_line(ligne)
		f.close()

## ecriture atomique : tmp puis rename (v3.2).
func _ecrire_atomique(chemin: String, contenu: String) -> bool:
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(contenu)
	f.close()
	if not DirAccess.rename_absolute(tmp, chemin):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "lire"))
	var chemin: String = str(args.get("chemin", CHEMIN_VERSION))
	var chemin_journal: String = str(args.get("chemin_journal", CHEMIN_JOURNAL))
	match action:
		"lire":
			if not FileAccess.file_exists(chemin):
				return {"ok": false, "error": "fichier absent : " + chemin + " (utilisez action definir pour le creer)"}
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f == null:
				return {"ok": false, "error": "lecture impossible : " + chemin}
			var v: String = f.get_as_text().strip_edges()
			f.close()
			return {"ok": true, "version": v, "resultat": v}
		"definir":
			var v2: String = str(args.get("version", "")).strip_edges()
			if v2 == "":
				return {"ok": false, "error": "argument version manquant"}
			if not _valide(v2):
				return {"ok": false, "error": "version invalide : " + v2 + " (format x.y.z attendu)"}
			if not _ecrire_atomique(chemin, v2 + "\n"):
				return {"ok": false, "error": "ecriture impossible : " + chemin}
			_journaliser(chemin_journal, "definir | " + v2)
			return {"ok": true, "version": v2, "resultat": "version definie : " + v2}
		"bump":
			if not FileAccess.file_exists(chemin):
				return {"ok": false, "error": "fichier absent : " + chemin + " (utilisez action definir pour le creer)"}
			var fr: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if fr == null:
				return {"ok": false, "error": "lecture impossible : " + chemin}
			var actuelle: String = fr.get_as_text().strip_edges()
			fr.close()
			if not _valide(actuelle):
				return {"ok": false, "error": "version actuelle invalide : " + actuelle}
			var niveau: String = str(args.get("niveau", "patch"))
			if not ["major", "minor", "patch"].has(niveau):
				return {"ok": false, "error": "niveau inconnu : " + niveau + " (major, minor, patch)"}
			var nouvelle: String = _bump(actuelle, niveau)
			if not _ecrire_atomique(chemin, nouvelle + "\n"):
				return {"ok": false, "error": "ecriture impossible : " + chemin}
			_journaliser(chemin_journal, "bump " + niveau + " | " + actuelle + " -> " + nouvelle)
			return {"ok": true, "version": nouvelle, "ancienne": actuelle, "resultat": actuelle + " -> " + nouvelle + " (" + niveau + ")"}
		"journal":
			if not FileAccess.file_exists(chemin_journal):
				return {"ok": true, "lignes": [], "resultat": "journal vide"}
			var fj: FileAccess = FileAccess.open(chemin_journal, FileAccess.READ)
			if fj == null:
				return {"ok": false, "error": "lecture impossible : " + chemin_journal}
			var lignes: PackedStringArray = fj.get_as_text().split("\n", false)
			fj.close()
			var n_max: int = clampi(int(args.get("n", 20)), 1, 200)
			var gardes: PackedStringArray = PackedStringArray()
			var from: int = maxi(0, lignes.size() - n_max)
			for i in range(from, lignes.size()):
				gardes.append(lignes[i])
			return {"ok": true, "lignes": gardes, "resultat": "\n".join(gardes)}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (lire, definir, bump, journal)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin_t: String = "user://zk_version_test/VERSION"
	var journal_t: String = "user://zk_version_test/journal.log"
	var r1: Dictionary = run({"action": "definir", "version": "1.2.3", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("definir : ecriture impossible")
	var r2: Dictionary = run({"action": "lire", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r2.get("ok", false)) or str(r2.get("version", "")) != "1.2.3":
		echecs += 1
		notes.append("lire : aller-retour incorrect")
	var r3: Dictionary = run({"action": "bump", "niveau": "minor", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r3.get("ok", false)) or str(r3.get("version", "")) != "1.3.0":
		echecs += 1
		notes.append("bump minor : 1.3.0 attendu")
	var r4: Dictionary = run({"action": "bump", "niveau": "major", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r4.get("ok", false)) or str(r4.get("version", "")) != "2.0.0":
		echecs += 1
		notes.append("bump major : 2.0.0 attendu")
	var e1: Dictionary = run({"action": "definir", "version": "pas-une-version", "chemin": chemin_t, "chemin_journal": journal_t})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("definir : version invalide acceptee")
	if not FileAccess.file_exists(journal_t):
		echecs += 1
		notes.append("journal : fichier non cree")
	else:
		var fj: FileAccess = FileAccess.open(journal_t, FileAccess.READ)
		var n_lignes: int = fj.get_as_text().split("\n", false).size()
		fj.close()
		if n_lignes < 3:
			echecs += 1
			notes.append("journal : lignes manquantes")
	DirAccess.remove_absolute(chemin_t)
	DirAccess.remove_absolute(journal_t)
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
