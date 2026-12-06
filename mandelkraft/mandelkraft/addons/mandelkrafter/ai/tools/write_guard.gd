extends RefCounted
## write_guard : fichiers proteges en ecriture (module writeguard).
## v1.0 : actions proteger, liberer, lister, est_protege, verif.
## persistance user://ia/write_guard.json (liste, plafond 100).
## verif(chemin) renvoie ok=false si le chemin est protege : a appeler
## avant tout write_file / apply_patch. ascii pur, typage strict.

const FICHIER: String = "user://ia/write_guard.json"
const PLAFOND: int = 100

func _charger() -> PackedStringArray:
	if not FileAccess.file_exists(FICHIER):
		return PackedStringArray()
	var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	var res: PackedStringArray = PackedStringArray()
	if donnees is Array:
		for v in donnees as Array:
			if v is String:
				res.append(str(v))
	return res

func _sauver(liste: PackedStringArray) -> bool:
	var parent: String = FICHIER.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = FICHIER + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var tableau: Array = []
	for v in liste:
		tableau.append(str(v))
	f.store_string(JSON.stringify(tableau))
	f.close()
	if not DirAccess.rename_absolute(tmp, FICHIER):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "lister"))
	match action:
		"lister":
			var liste: PackedStringArray = _charger()
			var lignes: PackedStringArray = PackedStringArray()
			lignes.append(str(liste.size()) + " fichier(s) protege(s)")
			for i in range(liste.size()):
				lignes.append("  " + str(i + 1) + ". " + liste[i])
			return {"ok": true, "proteges": Array(liste), "resultat": "\n".join(lignes)}
		"proteger":
			var chemin: String = str(args.get("path", ""))
			if chemin == "":
				return {"ok": false, "error": "argument path manquant"}
			var liste: PackedStringArray = _charger()
			if liste.has(chemin):
				return {"ok": true, "resultat": "deja protege : " + chemin}
			if liste.size() >= PLAFOND:
				return {"ok": false, "error": "plafond de " + str(PLAFOND) + " protections atteint"}
			liste.append(chemin)
			if not _sauver(liste):
				return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
			return {"ok": true, "resultat": "fichier protege : " + chemin}
		"liberer":
			var chemin_l: String = str(args.get("path", ""))
			if chemin_l == "":
				return {"ok": false, "error": "argument path manquant"}
			var liste: PackedStringArray = _charger()
			if not liste.has(chemin_l):
				return {"ok": true, "resultat": "n etait pas protege : " + chemin_l}
			var nouvelle: PackedStringArray = PackedStringArray()
			for v in liste:
				if str(v) != chemin_l:
					nouvelle.append(str(v))
			if not _sauver(nouvelle):
				return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
			return {"ok": true, "resultat": "protection levee : " + chemin_l}
		"est_protege":
			var chemin_e: String = str(args.get("path", ""))
			if chemin_e == "":
				return {"ok": false, "error": "argument path manquant"}
			var est: bool = _charger().has(chemin_e)
			return {"ok": true, "protege": est, "resultat": chemin_e + " : " + ("protege" if est else "non protege")}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (proteger, liberer, lister, est_protege)"}

## verif : appel direct (sans args) depuis les branches write_file /
## apply_patch du dispatch. ok=false si le chemin est protege.
func verif(chemin: String) -> Dictionary:
	if chemin == "":
		return {"ok": false, "error": "chemin vide"}
	if _charger().has(chemin):
		return {"ok": false, "error": "fichier protege : " + chemin}
	return {"ok": true, "resultat": "ecriture autorisee"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	DirAccess.remove_absolute(FICHIER)
	var p1: Dictionary = run({"action": "proteger", "path": "res://project.godot"})
	if not bool(p1.get("ok", false)):
		echecs += 1
		notes.append("proteger : echec")
	var v1: Dictionary = verif("res://project.godot")
	if bool(v1.get("ok", true)):
		echecs += 1
		notes.append("verif : refus attendu")
	var v2: Dictionary = verif("res://main.gd")
	if not bool(v2.get("ok", false)):
		echecs += 1
		notes.append("verif : autorisation attendue")
	var l1: Dictionary = run({"action": "liberer", "path": "res://project.godot"})
	if not bool(l1.get("ok", false)):
		echecs += 1
		notes.append("liberer : echec")
	var v3: Dictionary = verif("res://project.godot")
	if not bool(v3.get("ok", false)):
		echecs += 1
		notes.append("verif : autorisation attendue apres liberation")
	DirAccess.remove_absolute(FICHIER)
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}
