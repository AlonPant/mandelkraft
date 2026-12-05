class_name FreshRankSet
extends RefCounted
## freshrank_set : ecriture des souvenirs dates (module freshrankkit).
## v1.0 : actions declarer, retirer, regler (demi-vie en secondes),
## purger (retire les entrees dont l age depasse 7 demi-vies, soit un
## score inferieur a environ 0.008). Store partage
## user://ia/freshrank.json, ecritures atomiques (tmp + rename),
## plafond 300 entrees, horodatage injectable (cle "maintenant").
## ascii pur, typage strict, pas de lambda.

const PLAFOND_ENTREES: int = 300
const DEMI_VIE_DEFAUT: int = 1209600
const PLAFOND_DEMI_VIE: int = 31536000
const FACTEUR_PERIME: int = 7
const STORE_DEFAUT: String = "user://ia/freshrank.json"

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
	var entrees: Dictionary = racine.get("entrees", {}) as Dictionary
	if action == "declarer":
		var cle: String = str(args.get("cle", ""))
		if cle == "":
			return {"ok": false, "error": "cle manquante"}
		if not entrees.has(cle) and entrees.size() >= PLAFOND_ENTREES:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_ENTREES) + " entrees atteint"}
		entrees[cle] = {"horodatage": _maintenant(args)}
	elif action == "retirer":
		var cle_r: String = str(args.get("cle", ""))
		if not entrees.has(cle_r):
			return {"ok": false, "error": "entree inconnue : " + cle_r}
		entrees.erase(cle_r)
	elif action == "regler":
		var demi_vie: int = clampi(int(args.get("demi_vie", DEMI_VIE_DEFAUT)), 60, PLAFOND_DEMI_VIE)
		racine["demi_vie"] = demi_vie
	elif action == "purger":
		var demi_vie_p: int = int(racine.get("demi_vie", DEMI_VIE_DEFAUT))
		var t: int = _maintenant(args)
		var retirees: int = 0
		for cle_g in entrees.keys():
			var e_g: Dictionary = entrees[cle_g] as Dictionary
			if t - int(e_g.get("horodatage", 0)) > FACTEUR_PERIME * demi_vie_p:
				entrees.erase(cle_g)
				retirees += 1
		racine["entrees"] = entrees
		racine["derniere_purge"] = t
		if not _ecrire_atomique(chemin, racine):
			return {"ok": false, "error": "ecriture impossible : " + chemin}
		return {"ok": true, "retirees": retirees, "resultat": str(retirees) + " entree(s) perimee(s) retiree(s)"}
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
	return {"kit": "freshrankkit", "version": "1.3", "classe": "FreshRankSet", "fichiers": ["addons/mandelkrafter/ai/core/freshrank_set.gd", "addons/mandelkrafter/ai/core/freshrank_scan.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_freshrank.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "declarer", "cle": "a", "store": chemin, "maintenant": 1000})
	var r2: Dictionary = run({"action": "declarer", "cle": "b", "store": chemin, "maintenant": 1000})
	if not (bool(r1.get("ok", false)) and bool(r2.get("ok", false))):
		echecs += 1
		notes.append("declarer : echec")
	var r3: Dictionary = run({"action": "regler", "demi_vie": 100, "store": chemin})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("regler : echec")
	var r4: Dictionary = run({"action": "purger", "store": chemin, "maintenant": 1000 + 7 * 100 + 1})
	if int(r4.get("retirees", -1)) != 2:
		echecs += 1
		notes.append("purger : 2 entrees perimees attendues, obtenu " + str(r4.get("retirees")))
	var r5: Dictionary = run({"action": "declarer", "cle": "c", "store": chemin, "maintenant": 2000})
	var r6: Dictionary = run({"action": "retirer", "cle": "c", "store": chemin})
	if not (bool(r5.get("ok", false)) and bool(r6.get("ok", false))):
		echecs += 1
		notes.append("retrait : echec")
	var r7: Dictionary = run({"action": "action_inconnue", "store": chemin})
	if bool(r7.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var r8: Dictionary = run({"action": "declarer", "store": chemin, "maintenant": 1000})
	if bool(r8.get("ok", true)):
		echecs += 1
		notes.append("cle manquante acceptee")
	var r9: Dictionary = run({"action": "retirer", "cle": "inconnue", "store": chemin})
	if bool(r9.get("ok", true)):
		echecs += 1
		notes.append("retirer : entree inconnue acceptee")
	var r10: Dictionary = run({"action": "declarer", "cle": "d", "store": chemin, "maintenant": 3000})
	var r10b: Dictionary = run({"action": "declarer", "cle": "d", "store": chemin, "maintenant": 5000})
	var store_rd: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var d_apres: Dictionary = store_rd.get("d", {}) as Dictionary
	if not (bool(r10.get("ok", false)) and bool(r10b.get("ok", false))) or int(d_apres.get("horodatage", -1)) != 5000 or store_rd.size() != 1:
		echecs += 1
		notes.append("redeclaration : remplacement attendu (horodatage 5000, 1 entree)")
	var r11: Dictionary = run({"action": "regler", "demi_vie": 1, "store": chemin})
	var racine_rd: Dictionary = _lire_store(chemin)
	if not bool(r11.get("ok", false)) or int(racine_rd.get("demi_vie", -1)) != 60:
		echecs += 1
		notes.append("demi-vie : clamp a 60 attendu")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
