class_name EvictPolicy
extends RefCounted
## evict_policy : declaration des politiques d eviction (module
## evictkit). v1.0 : par store logique, une politique parmi lru, lfu,
## taille, priorite, avec un plafond d entrees (1..10000). Store
## user://ia/evict.json, ecritures atomiques (tmp + rename). ascii
## pur, typage strict, pas de lambda.

const POLITIQUES: Array = ["lru", "lfu", "taille", "priorite"]
const PLAFOND_JOURNAL: int = 100
const STORE_DEFAUT: String = "user://ia/evict.json"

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
	var politiques: Dictionary = racine.get("politiques", {}) as Dictionary
	if action == "declarer":
		var nom: String = str(args.get("nom", ""))
		if nom == "":
			return {"ok": false, "error": "nom de store manquant"}
		var politique: String = str(args.get("politique", "lru"))
		if not POLITIQUES.has(politique):
			return {"ok": false, "error": "politique inconnue : " + politique + " (lru, lfu, taille, priorite)"}
		var plafond: int = clampi(int(args.get("plafond", 100)), 1, 10000)
		politiques[nom] = {"politique": politique, "plafond": plafond}
	elif action == "retirer":
		var nom_r: String = str(args.get("nom", ""))
		if not politiques.has(nom_r):
			return {"ok": false, "error": "store inconnu : " + nom_r}
		politiques.erase(nom_r)
	elif action == "lister":
		var lignes: Array = []
		for nom_l in politiques.keys():
			var p: Dictionary = politiques[nom_l] as Dictionary
			lignes.append(nom_l + " : " + str(p.get("politique", "?")) + ", plafond " + str(int(p.get("plafond", 0))))
		var journal: Array = racine.get("journal", []) as Array
		return {"ok": true, "politiques": politiques, "journal_taille": journal.size(), "resultat": "\n".join(lignes) if lignes.size() > 0 else "aucune politique declaree"}
	else:
		return {"ok": false, "error": "action inconnue : " + action}
	racine["politiques"] = politiques
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	return {"ok": true, "resultat": action + " : " + str(politiques.size()) + " politique(s) declaree(s)"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "evictkit", "version": "1.3", "classe": "EvictPolicy", "fichiers": ["addons/mandelkrafter/ai/core/evict_policy.gd", "addons/mandelkrafter/ai/core/evict_run.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_evict_policy.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "declarer", "nom": "cache_ui", "politique": "lru", "plafond": 50, "store": chemin})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declarer : echec")
	var r2: Dictionary = run({"action": "declarer", "nom": "cache_ui", "politique": "lfu", "plafond": 80, "store": chemin})
	var r3: Dictionary = run({"action": "lister", "store": chemin})
	var politiques: Dictionary = r3.get("politiques", {}) as Dictionary
	if politiques.size() != 1 or int((politiques.get("cache_ui", {}) as Dictionary).get("plafond", -1)) != 80:
		echecs += 1
		notes.append("redeclaration : remplacement attendu (plafond 80)")
	var r4: Dictionary = run({"action": "declarer", "nom": "x", "politique": "inconnue", "store": chemin})
	if bool(r4.get("ok", true)):
		echecs += 1
		notes.append("politique inconnue acceptee")
	var r5: Dictionary = run({"action": "retirer", "nom": "cache_ui", "store": chemin})
	if not bool(r5.get("ok", false)):
		echecs += 1
		notes.append("retirer : echec")
	var r6: Dictionary = run({"action": "declarer", "politique": "lru", "store": chemin})
	if bool(r6.get("ok", true)):
		echecs += 1
		notes.append("nom manquant accepte")
	var r7: Dictionary = run({"action": "declarer", "nom": "gros", "politique": "lfu", "plafond": 99999, "store": chemin})
	var r8: Dictionary = run({"action": "lister", "store": chemin})
	var pol_r8: Dictionary = r8.get("politiques", {}) as Dictionary
	if not bool(r7.get("ok", false)) or int((pol_r8.get("gros", {}) as Dictionary).get("plafond", -1)) != 10000:
		echecs += 1
		notes.append("plafond : clamp a 10000 attendu")
	var r9: Dictionary = run({"action": "retirer", "nom": "inconnu", "store": chemin})
	if bool(r9.get("ok", true)):
		echecs += 1
		notes.append("retirer : store inconnu accepte")
	var r10: Dictionary = run({"action": "lister", "store": chemin + ".vide"})
	if str(r10.get("resultat", "")) != "aucune politique declaree":
		echecs += 1
		notes.append("lister : store vide mal gere")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
