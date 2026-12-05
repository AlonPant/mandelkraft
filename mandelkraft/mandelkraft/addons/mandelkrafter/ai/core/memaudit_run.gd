class_name MemAuditRun
extends RefCounted
## memaudit_run : audit memoire horodate (module memauditkit).
## v1.0 : inventaire des stores fournis (entrees, octets, taux
## d occupation, orphelins declares), rapport texte, historique
## plafonne a 20 audits dans user://ia/memaudit.json, ecriture
## atomique (tmp + rename), horodatage injectable (cle "maintenant").
## ascii pur, typage strict, pas de lambda.

const PLAFOND_AUDITS: int = 20
const STORE_DEFAUT: String = "user://ia/memaudit.json"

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
	var stores: Dictionary = args.get("stores", {}) as Dictionary
	if stores.is_empty():
		return {"ok": false, "error": "aucun store fourni"}
	var orphelins: Array = args.get("orphelins", []) as Array
	var chemin: String = str(args.get("store", STORE_DEFAUT))
	var t: int = _maintenant(args)
	var inventaire: Dictionary = {}
	var lignes: Array = []
	for nom in stores.keys():
		var s: Dictionary = stores[nom] as Dictionary
		var entrees: int = int(s.get("entrees", 0))
		var octets: int = int(s.get("octets", 0))
		var plafond: int = int(s.get("plafond", 0))
		var taux: float = -1.0
		if plafond > 0:
			taux = float(octets) / float(plafond)
		inventaire[nom] = {"entrees": entrees, "octets": octets, "plafond": plafond, "taux": taux, "orphelins": orphelins.size()}
		var taux_txt: String = "n/a" if taux < 0.0 else str(snappedf(taux, 0.01))
		lignes.append(nom + " : " + str(entrees) + " entree(s), " + str(octets) + " o, occupation " + taux_txt)
	var racine: Dictionary = _lire_store(chemin)
	var audits: Array = racine.get("audits", []) as Array
	audits.append({"horodatage": t, "stores": inventaire, "orphelins": orphelins})
	while audits.size() > PLAFOND_AUDITS:
		audits.pop_front()
	racine["audits"] = audits
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	lignes.append("orphelins declares : " + str(orphelins.size()))
	return {"ok": true, "inventaire": inventaire, "audits": audits.size(), "resultat": "\n".join(lignes)}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memauditkit", "version": "1.3", "classe": "MemAuditRun", "fichiers": ["addons/mandelkrafter/ai/core/memaudit_run.gd", "addons/mandelkrafter/ai/core/memaudit_diff.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_memaudit.json"
	DirAccess.remove_absolute(chemin)
	var stores: Dictionary = {"cache": {"entrees": 10, "octets": 500, "plafond": 1000}, "index": {"entrees": 3, "octets": 100, "plafond": 0}}
	var r1: Dictionary = run({"stores": stores, "orphelins": ["x"], "store": chemin, "maintenant": 1000})
	if not bool(r1.get("ok", false)) or int(r1.get("audits", -1)) != 1:
		echecs += 1
		notes.append("premier audit : 1 attendu")
	var r2: Dictionary = run({"stores": stores, "store": chemin, "maintenant": 2000})
	if int(r2.get("audits", -1)) != 2:
		echecs += 1
		notes.append("second audit : 2 attendus")
	var inventaire: Dictionary = r2.get("inventaire", {}) as Dictionary
	var cache: Dictionary = inventaire.get("cache", {}) as Dictionary
	if absf(float(cache.get("taux", -2.0)) - 0.5) > 0.001:
		echecs += 1
		notes.append("taux d occupation : 0.5 attendu")
	var index: Dictionary = inventaire.get("index", {}) as Dictionary
	if float(index.get("taux", 0.0)) != -1.0:
		echecs += 1
		notes.append("plafond 0 : taux n/a (-1) attendu")
	var r3: Dictionary = run({"stores": {}, "store": chemin})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("stores vides : refus attendu")
	var r1_inv: Dictionary = r1.get("inventaire", {}) as Dictionary
	var cache_r1: Dictionary = r1_inv.get("cache", {}) as Dictionary
	if int(cache_r1.get("orphelins", -1)) != 1:
		echecs += 1
		notes.append("orphelins : 1 attendu au premier audit")
	var r2_inv: Dictionary = r2.get("inventaire", {}) as Dictionary
	var cache_r2: Dictionary = r2_inv.get("cache", {}) as Dictionary
	if int(cache_r2.get("orphelins", -1)) != 0:
		echecs += 1
		notes.append("orphelins : 0 attendu au second audit")
	var gros: Dictionary = {"audits": []}
	var audits_gros: Array = gros["audits"] as Array
	for i in range(25):
		audits_gros.append({"horodatage": i, "stores": {}, "orphelins": []})
	if not _ecrire_atomique(chemin, gros):
		echecs += 1
		notes.append("store factice : ecriture impossible")
	else:
		var r4: Dictionary = run({"stores": stores, "store": chemin, "maintenant": 9000})
		if int(r4.get("audits", -1)) != 20:
			echecs += 1
			notes.append("plafond : 20 audits conserves attendu")
		var racine_r4: Dictionary = _lire_store(chemin)
		var audits_r4: Array = racine_r4.get("audits", []) as Array
		if int((audits_r4[0] as Dictionary).get("horodatage", -1)) != 5:
			echecs += 1
			notes.append("plafond : les plus anciens purges d abord (horodatage 5 en tete)")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
