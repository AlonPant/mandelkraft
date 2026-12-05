extends RefCounted
## guard_audit : rapport des protections (module writeguard).
## v1.0 : charge la liste protegee, distingue les chemins existants des
## inexistants, detecte les doublons, propose un nettoyage (action
## purger_inexistants). ascii pur, typage strict.

const FICHIER: String = "user://ia/write_guard.json"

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

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "rapport"))
	var liste: PackedStringArray = _charger()
	var existants: PackedStringArray = PackedStringArray()
	var inexistants: PackedStringArray = PackedStringArray()
	var doublons: PackedStringArray = PackedStringArray()
	var vus: Dictionary = {}
	for v in liste:
		var c: String = str(v)
		if vus.has(c):
			doublons.append(c)
			continue
		vus[c] = true
		if FileAccess.file_exists(c) or DirAccess.dir_exists_absolute(c):
			existants.append(c)
		else:
			inexistants.append(c)
	if action == "purger_inexistants":
		if inexistants.is_empty() and doublons.is_empty():
			return {"ok": true, "purges": 0, "resultat": "rien a purger"}
		var nouvelle: PackedStringArray = PackedStringArray()
		for v in liste:
			var c: String = str(v)
			if not inexistants.has(c) and not nouvelle.has(c):
				nouvelle.append(c)
		var parent: String = FICHIER.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent)
		var tmp_p: String = FICHIER + ".tmp"
		var f: FileAccess = FileAccess.open(tmp_p, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
		var tableau: Array = []
		for v in nouvelle:
			tableau.append(str(v))
		f.store_string(JSON.stringify(tableau))
		f.close()
		if not DirAccess.rename_absolute(tmp_p, FICHIER):
			DirAccess.remove_absolute(tmp_p)
			return {"ok": false, "error": "renommage impossible : " + FICHIER}
		return {"ok": true, "purges": inexistants.size() + doublons.size(), "resultat": str(inexistants.size() + doublons.size()) + " entree(s) purgee(s)"}
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(liste.size()) + " protection(s) : " + str(existants.size()) + " existante(s), " + str(inexistants.size()) + " inexistante(s), " + str(doublons.size()) + " doublon(s)")
	for v in existants:
		lignes.append("  OK       " + str(v))
	for v in inexistants:
		lignes.append("  ABSENT   " + str(v))
	for v in doublons:
		lignes.append("  DOUBLON  " + str(v))
	return {"ok": true, "existants": Array(existants), "inexistants": Array(inexistants), "doublons": Array(doublons), "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_guard_audit_test.gd"
	DirAccess.remove_absolute(FICHIER)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f != null:
		f.store_string("extends Node")
		f.close()
	var gf: FileAccess = FileAccess.open(FICHIER, FileAccess.WRITE)
	if gf != null:
		gf.store_string(JSON.stringify([tmp, tmp, "res://zk_absent_xyz.gd"]))
		gf.close()
	var r: Dictionary = run({})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("rapport : echec")
	else:
		if (r.get("doublons", []) as Array).size() != 1:
			echecs += 1
			notes.append("rapport : 1 doublon attendu")
		if (r.get("inexistants", []) as Array).size() != 1:
			echecs += 1
			notes.append("rapport : 1 inexistant attendu")
	var p: Dictionary = run({"action": "purger_inexistants"})
	if not bool(p.get("ok", false)) or int(p.get("purges", 0)) != 2:
		echecs += 1
		notes.append("purger : 2 purges attendues")
	var r2: Dictionary = run({})
	if (r2.get("existants", []) as Array).size() != 1:
		echecs += 1
		notes.append("apres purge : 1 existant attendu")
	DirAccess.remove_absolute(tmp)
	DirAccess.remove_absolute(FICHIER)
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
