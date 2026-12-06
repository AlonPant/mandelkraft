class_name PinMemAdd
extends RefCounted
## pinmem_add : declaration d epingles memoire (module pinmemkit).
## v1.0 : entrees non evictables (contexte permanent, bilans),
## actions ajouter (avec motif, refus des doublons) et retirer,
## plafond 100. Store partage user://ia/pinmem.json, ecritures
## atomiques (tmp + rename), horodatage injectable (cle
## "maintenant"). ascii pur, typage strict, pas de lambda.

const PLAFOND_EPINGLES: int = 100
const STORE_DEFAUT: String = "user://ia/pinmem.json"

func _maintenant(args: Dictionary) -> int:
	return int(args.get("maintenant", int(Time.get_unix_time_from_system())))

func _lire_store(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {}
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		return donnees
	return {}

func _ecrire_atomique(chemin: String, donnees: Dictionary) -> bool:
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(donnees))
	f.close()
	if DirAccess.rename_absolute(tmp, chemin) != OK:
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", ""))
	var chemin: String = str(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var epingles: Dictionary = racine.get("epingles", {}) as Dictionary
	if action == "ajouter":
		var cle: String = str(args.get("cle", ""))
		if cle == "":
			return {"ok": false, "error": "cle manquante"}
		if epingles.has(cle):
			return {"ok": false, "error": "entree deja epinglee : " + cle}
		if epingles.size() >= PLAFOND_EPINGLES:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_EPINGLES) + " epingles atteint"}
		epingles[cle] = {"motif": str(args.get("motif", "")), "horodatage": _maintenant(args)}
	elif action == "retirer":
		var cle_r: String = str(args.get("cle", ""))
		if not epingles.has(cle_r):
			return {"ok": false, "error": "entree non epinglee : " + cle_r}
		epingles.erase(cle_r)
	else:
		return {"ok": false, "error": "action inconnue : " + action}
	racine["epingles"] = epingles
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	return {"ok": true, "resultat": action + " : " + str(epingles.size()) + " epingle(s)"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pinmemkit", "version": "1.3", "classe": "PinMemAdd", "fichiers": ["addons/mandelkrafter/ai/core/pinmem_add.gd", "addons/mandelkrafter/ai/core/pinmem_list.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_pinmem.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "ajouter", "cle": "bilan_v6", "motif": "contexte permanent", "store": chemin, "maintenant": 1000})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("ajouter : echec")
	var r2: Dictionary = run({"action": "ajouter", "cle": "bilan_v6", "store": chemin})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("doublon : refus attendu")
	var r3: Dictionary = run({"action": "retirer", "cle": "inconnue", "store": chemin})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("retrait d une entree non epinglee : refus attendu")
	var r4: Dictionary = run({"action": "retirer", "cle": "bilan_v6", "store": chemin})
	if not bool(r4.get("ok", false)):
		echecs += 1
		notes.append("retrait : echec")
	var r5: Dictionary = run({"action": "action_inconnue", "store": chemin})
	if bool(r5.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var r6: Dictionary = run({"action": "ajouter", "store": chemin})
	if bool(r6.get("ok", true)):
		echecs += 1
		notes.append("cle manquante acceptee")
	var r7: Dictionary = run({"action": "ajouter", "cle": "pref", "motif": "reglages utilisateur", "store": chemin, "maintenant": 2000})
	var store_r7: Dictionary = _lire_store(chemin).get("epingles", {}) as Dictionary
	var pref_r7: Dictionary = store_r7.get("pref", {}) as Dictionary
	if not bool(r7.get("ok", false)) or str(pref_r7.get("motif", "")) != "reglages utilisateur":
		echecs += 1
		notes.append("motif : enregistrement attendu")
	var gros: Dictionary = {"epingles": {}}
	var epingles_gros: Dictionary = gros["epingles"] as Dictionary
	for i in range(100):
		epingles_gros[str(i)] = {"motif": "remplissage", "horodatage": 1}
	if not _ecrire_atomique(chemin, gros):
		echecs += 1
		notes.append("store factice : ecriture impossible")
	else:
		var r8: Dictionary = run({"action": "ajouter", "cle": "en_trop", "store": chemin})
		if bool(r8.get("ok", true)):
			echecs += 1
			notes.append("plafond de 100 : refus attendu")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
