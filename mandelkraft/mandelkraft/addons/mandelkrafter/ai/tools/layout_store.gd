extends RefCounted
## layout_store : dispositions de panneaux nommees (module panelayoutkit).
## v1.0 : actions save (nom + disposition fournie par l appelant), load,
## lister, supprimer. persistance user://ia/layouts.json (plafond 20,
## disposition 32 Ko max). ascii pur, typage strict.

const FICHIER: String = "user://ia/layouts.json"
const PLAFOND: int = 20
const DISPO_MAX: int = 32768

func _charger() -> Dictionary:
	if not FileAccess.file_exists(FICHIER):
		return {}
	var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	if donnees is Dictionary:
		return donnees as Dictionary
	return {}

func _sauver(donnees: Dictionary) -> bool:
	var parent: String = FICHIER.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = FICHIER + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(donnees))
	f.close()
	if not DirAccess.rename_absolute(tmp, FICHIER):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "lister"))
	match action:
		"lister":
			var donnees: Dictionary = _charger()
			var noms: Array = donnees.keys()
			noms.sort()
			return {"ok": true, "noms": noms, "resultat": str(noms.size()) + " disposition(s) : " + (", ".join(noms) if not noms.is_empty() else "(aucune)")}
		"save":
			var nom: String = str(args.get("nom", "")).strip_edges()
			if nom == "":
				return {"ok": false, "error": "argument nom manquant"}
			var disposition: Variant = args.get("disposition", null)
			if disposition == null or not (disposition is Dictionary):
				return {"ok": false, "error": "argument disposition (dictionnaire) manquant"}
			var serialise: String = JSON.stringify(disposition)
			if serialise.length() > DISPO_MAX:
				return {"ok": false, "error": "disposition trop grande (max " + str(DISPO_MAX) + " caracteres serialises)"}
			var donnees: Dictionary = _charger()
			if not donnees.has(nom) and donnees.size() >= PLAFOND:
				return {"ok": false, "error": "plafond de " + str(PLAFOND) + " dispositions atteint"}
			donnees[nom] = disposition
			if not _sauver(donnees):
				return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
			return {"ok": true, "resultat": "disposition \"" + nom + "\" enregistree (" + str(serialise.length()) + " caracteres)"}
		"load":
			var nom_l: String = str(args.get("nom", "")).strip_edges()
			if nom_l == "":
				return {"ok": false, "error": "argument nom manquant"}
			var donnees: Dictionary = _charger()
			if not donnees.has(nom_l):
				return {"ok": false, "error": "disposition inconnue : " + nom_l}
			return {"ok": true, "disposition": donnees[nom_l], "resultat": "disposition \"" + nom_l + "\" chargee"}
		"supprimer":
			var nom_s: String = str(args.get("nom", "")).strip_edges()
			if nom_s == "":
				return {"ok": false, "error": "argument nom manquant"}
			var donnees: Dictionary = _charger()
			if donnees.erase(nom_s):
				if not _sauver(donnees):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "disposition supprimee : " + nom_s}
			return {"ok": true, "resultat": "disposition inconnue : " + nom_s}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (save, load, lister, supprimer)"}
func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	DirAccess.remove_absolute(FICHIER)
	var dispo: Dictionary = {"panneau_gauche": "explorateur", "largeurs": [220, 600], "onglets": ["main.gd", "ui.tscn"]}
	var s1: Dictionary = run({"action": "save", "nom": "travail", "disposition": dispo})
	if not bool(s1.get("ok", false)):
		echecs += 1
		notes.append("save : echec")
	var l1: Dictionary = run({"action": "load", "nom": "travail"})
	if not bool(l1.get("ok", false)):
		echecs += 1
		notes.append("load : echec")
	else:
		var chargee: Dictionary = l1["disposition"]
		if str(chargee.get("panneau_gauche", "")) != "explorateur":
			echecs += 1
			notes.append("load : contenu incorrect")
	var li: Dictionary = run({"action": "lister"})
	if not (li.get("noms", []) as Array).has("travail"):
		echecs += 1
		notes.append("lister : nom absent")
	var sup: Dictionary = run({"action": "supprimer", "nom": "travail"})
	if not bool(sup.get("ok", false)):
		echecs += 1
		notes.append("supprimer : echec")
	var e1: Dictionary = run({"action": "load", "nom": "inconnue"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("disposition inconnue acceptee")
	DirAccess.remove_absolute(FICHIER)
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}
