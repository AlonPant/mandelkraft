class_name TierMemSet
extends RefCounted
## tiermem_set : ecriture de la memoire a trois niveaux (module tiermemkit).
## v1.0 : niveaux chaud, tiede, froid. Actions : declarer, toucher,
## promouvoir, releguer, purger (relegation automatique par inactivite),
## vider. Store partage user://ia/tiermem.json, ecritures atomiques
## (tmp + rename), plafond 200 entrees, horodatage injectable (cle
## "maintenant"). ascii pur, typage strict, pas de lambda.

const PLAFOND_ENTREES: int = 200
const PLAFOND_SEUIL: int = 31536000
const NIVEAUX: Array = ["chaud", "tiede", "froid"]
const STORE_DEFAUT: String = "user://ia/tiermem.json"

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

func _index_niveau(niveau: String) -> int:
	for i in range(NIVEAUX.size()):
		if str(NIVEAUX[i]) == niveau:
			return i
	return -1

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", ""))
	var chemin: String = str(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var entrees: Dictionary = racine.get("entrees", {}) as Dictionary
	if action == "declarer":
		var cle: String = str(args.get("cle", ""))
		if cle == "":
			return {"ok": false, "error": "cle manquante"}
		if not entrees.has(cle) and entrees.size() >= PLAFOND_ENTREES:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_ENTREES) + " entrees atteint"}
		var niveau: String = str(args.get("niveau", "chaud"))
		if _index_niveau(niveau) < 0:
			return {"ok": false, "error": "niveau inconnu : " + niveau}
		entrees[cle] = {"niveau": niveau, "horodatage": _maintenant(args), "usages": 0}
	elif action == "toucher":
		var cle_t: String = str(args.get("cle", ""))
		if not entrees.has(cle_t):
			return {"ok": false, "error": "entree inconnue : " + cle_t}
		var e_t: Dictionary = entrees[cle_t] as Dictionary
		e_t["horodatage"] = _maintenant(args)
		e_t["usages"] = int(e_t.get("usages", 0)) + 1
	elif action == "promouvoir" or action == "releguer":
		var cle_p: String = str(args.get("cle", ""))
		if not entrees.has(cle_p):
			return {"ok": false, "error": "entree inconnue : " + cle_p}
		var e_p: Dictionary = entrees[cle_p] as Dictionary
		var idx: int = _index_niveau(str(e_p.get("niveau", "froid")))
		if action == "promouvoir":
			if idx <= 0:
				return {"ok": false, "error": "entree deja au niveau chaud"}
			idx -= 1
		else:
			if idx >= NIVEAUX.size() - 1:
				return {"ok": false, "error": "entree deja au niveau froid"}
			idx += 1
		e_p["niveau"] = str(NIVEAUX[idx])
	elif action == "purger":
		var seuil: int = clampi(int(args.get("seuil", 604800)), 1, PLAFOND_SEUIL)
		var t: int = _maintenant(args)
		var releguees: int = 0
		for cle_g in entrees.keys():
			var e_g: Dictionary = entrees[cle_g] as Dictionary
			var idx_g: int = _index_niveau(str(e_g.get("niveau", "froid")))
			if t - int(e_g.get("horodatage", 0)) > seuil and idx_g < NIVEAUX.size() - 1:
				e_g["niveau"] = str(NIVEAUX[idx_g + 1])
				releguees += 1
		racine["entrees"] = entrees
		racine["derniere_purge"] = t
		if not _ecrire_atomique(chemin, racine):
			return {"ok": false, "error": "ecriture impossible : " + chemin}
		return {"ok": true, "releguees": releguees, "resultat": str(releguees) + " entree(s) releguee(s) apres inactivite de " + str(seuil) + " s"}
	elif action == "vider":
		entrees = {}
	else:
		return {"ok": false, "error": "action inconnue : " + action}
	racine["entrees"] = entrees
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	return {"ok": true, "resultat": action + " : " + str(entrees.size()) + " entree(s) en store"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "tiermemkit", "version": "1.3", "classe": "TierMemSet", "fichiers": ["addons/mandelkrafter/ai/core/tiermem_set.gd", "addons/mandelkrafter/ai/core/tiermem_status.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_tiermem.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "declarer", "cle": "a", "store": chemin, "maintenant": 1000})
	var r2: Dictionary = run({"action": "declarer", "cle": "b", "store": chemin, "maintenant": 1000})
	var r3: Dictionary = run({"action": "declarer", "cle": "c", "store": chemin, "maintenant": 1000})
	if not (bool(r1.get("ok", false)) and bool(r2.get("ok", false)) and bool(r3.get("ok", false))):
		echecs += 1
		notes.append("declarer : echec")
	var r4: Dictionary = run({"action": "purger", "store": chemin, "seuil": 100, "maintenant": 5000})
	if int(r4.get("releguees", -1)) != 3:
		echecs += 1
		notes.append("purger : 3 relegations attendues, obtenu " + str(r4.get("releguees")))
	var r5: Dictionary = run({"action": "promouvoir", "cle": "a", "store": chemin})
	var r6: Dictionary = run({"action": "promouvoir", "cle": "a", "store": chemin})
	if not bool(r5.get("ok", false)) or bool(r6.get("ok", false)):
		echecs += 1
		notes.append("promotion : tiede vers chaud attendu puis refus")
	var r7: Dictionary = run({"action": "action_inconnue", "store": chemin})
	if bool(r7.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var r7b: Dictionary = run({"action": "declarer", "cle": "d", "store": chemin, "maintenant": 1000})
	var r7c: Dictionary = run({"action": "toucher", "cle": "d", "store": chemin, "maintenant": 2000})
	var store_td: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var d_apres: Dictionary = store_td.get("d", {}) as Dictionary
	if not bool(r7c.get("ok", false)) or int(d_apres.get("usages", -1)) != 1:
		echecs += 1
		notes.append("toucher : usages 1 attendu")
	var r7d: Dictionary = run({"action": "releguer", "cle": "d", "store": chemin})
	var r7e: Dictionary = run({"action": "releguer", "cle": "d", "store": chemin})
	var r7g: Dictionary = run({"action": "releguer", "cle": "d", "store": chemin})
	if not bool(r7d.get("ok", false)) or not bool(r7e.get("ok", false)) or bool(r7g.get("ok", false)):
		echecs += 1
		notes.append("relegation : deux reussites puis refus attendus")
	var r7f: Dictionary = run({"action": "declarer", "cle": "e", "niveau": "glacial", "store": chemin})
	if bool(r7f.get("ok", true)):
		echecs += 1
		notes.append("niveau inconnu accepte")
	var r8: Dictionary = run({"action": "vider", "store": chemin})
	var apres: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	if not bool(r8.get("ok", false)) or apres.size() != 0:
		echecs += 1
		notes.append("vider : store non vide")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
