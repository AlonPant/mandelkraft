extends RefCounted
## signal_scan : carte des signaux d un fichier ou dossier (module signalkit).
## v1.0 : declarations (signal x), emissions (emit_signal("x") / x.emit()
## et x.emit()), connexions (.connect(). Plafonds 50 fichiers / 300
## occurrences. ascii pur, typage strict.

const PLAFOND_FICHIERS: int = 50
const PLAFOND_OCCURRENCES: int = 300

var _re_decl: RegEx = RegEx.new()
var _re_emit_classique: RegEx = RegEx.new()
var _re_emit_direct: RegEx = RegEx.new()
var _re_connect: RegEx = RegEx.new()

func run(args: Dictionary) -> Dictionary:
	var cible: String = str(args.get("path", "res://addons/mandelkrafter/ai/"))
	if cible == "":
		cible = "res://addons/mandelkrafter/ai/"
	if _re_decl.compile("^\\s*signal\\s+([a-zA-Z_][a-zA-Z_0-9]*)") != OK:
		return {"ok": false, "error": "regex declaration invalide"}
	if _re_emit_classique.compile("emit_signal\\(\\s*\"([a-zA-Z_][a-zA-Z_0-9]*)\"") != OK:
		return {"ok": false, "error": "regex emission invalide"}
	if _re_emit_direct.compile("([a-zA-Z_][a-zA-Z_0-9]*)\\.emit\\(") != OK:
		return {"ok": false, "error": "regex emission directe invalide"}
	if _re_connect.compile("\\.connect\\(\\s*\"?([a-zA-Z_][a-zA-Z_0-9]*)\"?") != OK:
		return {"ok": false, "error": "regex connexion invalide"}
	var fichiers: PackedStringArray = PackedStringArray()
	if FileAccess.file_exists(cible):
		fichiers.append(cible)
	elif DirAccess.dir_exists_absolute(cible):
		_liste_gd(cible, fichiers)
	else:
		return {"ok": false, "error": "cible inexistante : " + cible}
	var entrees: Array = []
	var total: int = 0
	for fichier in fichiers:
		if total >= PLAFOND_OCCURRENCES:
			break
		total = _scan_fichier(str(fichier), entrees, total)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(fichiers.size()) + " fichier(s) : " + str(total) + " occurrence(s) signal")
	for e in entrees:
		var entree: Dictionary = e
		lignes.append("  " + str(entree.get("fichier", "")) + ":" + str(entree.get("ligne", 0)) + " " + str(entree.get("type", "")) + " " + str(entree.get("signal", "")))
	return {"ok": true, "entrees": entrees, "total": total, "resultat": "\n".join(lignes)}

func _liste_gd(dossier: String, fichiers: PackedStringArray) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS:
		return
	var dir: DirAccess = DirAccess.open(dossier)
	if dir == null:
		return
	var noms: PackedStringArray = dir.get_files()
	var sous_dossiers: PackedStringArray = dir.get_directories()
	noms.sort()
	sous_dossiers.sort()
	for n in noms:
		if str(n).ends_with(".gd") and fichiers.size() < PLAFOND_FICHIERS:
			fichiers.append(dossier.path_join(n))
	for d in sous_dossiers:
		_liste_gd(dossier.path_join(d), fichiers)

func _scan_fichier(chemin: String, entrees: Array, total: int) -> int:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return total
	var ligne_no: int = 0
	while not f.eof_reached():
		ligne_no += 1
		var ligne: String = f.get_line()
		var lots: Array = [
			["declare", _re_decl],
			["emis", _re_emit_classique],
			["emis_direct", _re_emit_direct],
			["connecte", _re_connect]
		]
		for lot in lots:
			var paire: Array = lot
			for m in (paire[1] as RegEx).search_all(ligne):
				if total >= PLAFOND_OCCURRENCES:
					f.close()
					return total
				entrees.append({"fichier": chemin, "ligne": ligne_no, "type": str(paire[0]), "signal": m.get_string(1)})
				total += 1
	f.close()
	return total

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_signal_scan_test.gd"
	DirAccess.remove_absolute(tmp)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f != null:
		f.store_string("signal vider\ncode:\n\temit_signal(\"vider\")\n\tvider.emit()\n\tquelque_chose.connect(\"vider\", _on_vider)\n")
		f.close()
	var r: Dictionary = run({"path": tmp})
	if not bool(r.get("ok", false)) or int(r.get("total", 0)) != 4:
		echecs += 1
		notes.append("scan : 4 occurrences attendues")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}
