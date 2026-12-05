class_name FreshRankScan
extends RefCounted
## freshrank_scan : score de fraicheur des souvenirs (module
## freshrankkit). v1.0 : score = 0.5 ^ (age / demi_vie), classement
## decroissant, rapport des N meilleurs, purge des perimees sur
## demande (age > 7 demi-vies). Ecriture atomique si purge. ascii
## pur, typage strict, pas de lambda.

const PLAFOND_TOP: int = 50
const DEMI_VIE_DEFAUT: int = 1209600
const PLAFOND_DEMI_VIE: int = 2592000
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

## comparateur nomme : score decroissant (pas de lambda).
func _cmp_score(a: Dictionary, b: Dictionary) -> bool:
	return float(a.get("score", 0.0)) > float(b.get("score", 0.0))

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var entrees: Dictionary = racine.get("entrees", {}) as Dictionary
	var demi_vie: int = clampi(int(racine.get("demi_vie", DEMI_VIE_DEFAUT)), 60, PLAFOND_DEMI_VIE)
	var t: int = _maintenant(args)
	var classes: Array = []
	for cle in entrees.keys():
		var e: Dictionary = entrees[cle] as Dictionary
		var age: float = float(t - int(e.get("horodatage", 0)))
		if age < 0.0:
			age = 0.0
		classes.append({"cle": cle, "score": pow(0.5, age / float(demi_vie))})
	classes.sort_custom(_cmp_score)
	var top: Array = []
	var compteur: int = 0
	for c in classes:
		if compteur >= PLAFOND_TOP:
			break
		top.append(c)
		compteur += 1
	var purges: int = 0
	var purger: bool = bool(args.get("purger", false))
	if purger:
		for c in classes:
			if float(c.get("score", 0.0)) < 0.008:
				entrees.erase(str(c.get("cle", "")))
				purges += 1
		if purges > 0:
			racine["entrees"] = entrees
			if not _ecrire_atomique(chemin, racine):
				return {"ok": false, "error": "ecriture impossible : " + chemin}
	var lignes: Array = []
	for c in top:
		lignes.append(str(c.get("cle", "")) + " : " + str(snappedf(float(c.get("score", 0.0)), 0.001)))
	return {"ok": true, "demi_vie": demi_vie, "total": entrees.size(), "top": top, "purges": purges, "resultat": "\n".join(lignes) if lignes.size() > 0 else "aucune entree"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "freshrankkit", "version": "1.3", "classe": "FreshRankScan", "fichiers": ["addons/mandelkrafter/ai/core/freshrank_set.gd", "addons/mandelkrafter/ai/core/freshrank_scan.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_freshrank_scan.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"store": chemin, "maintenant": 1000})
	if not bool(r1.get("ok", false)) or int(r1.get("total", -1)) != 0:
		echecs += 1
		notes.append("store vide : total 0 attendu")
	var factice: Dictionary = {"demi_vie": 1000, "entrees": {"recent": {"horodatage": 1000}, "ancien": {"horodatage": 0}, "moyen": {"horodatage": 500}}}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(factice))
	f.close()
	var r2: Dictionary = run({"store": chemin, "maintenant": 1000})
	var top: Array = r2.get("top", []) as Array
	if top.size() != 3 or str((top[0] as Dictionary).get("cle", "")) != "recent":
		echecs += 1
		notes.append("classement : recent attendu en tete")
	var r3: Dictionary = run({"store": chemin, "maintenant": 9000, "purger": true})
	if int(r3.get("purges", -1)) != 2:
		echecs += 1
		notes.append("purge : 2 perimees attendues, obtenu " + str(r3.get("purges")))
	var apres: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	if apres.size() != 1 or not apres.has("recent"):
		echecs += 1
		notes.append("apres purge : seul recent doit rester")
	var factice_f: Dictionary = {"demi_vie": 1000, "entrees": {"futur": {"horodatage": 5000}, "passe": {"horodatage": 0}}}
	var ff: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	ff.store_string(JSON.stringify(factice_f))
	ff.close()
	var r4: Dictionary = run({"store": chemin, "maintenant": 1000})
	var top_r4: Array = r4.get("top", []) as Array
	if top_r4.size() != 2 or str((top_r4[0] as Dictionary).get("cle", "")) != "futur" or float((top_r4[0] as Dictionary).get("score", 0.0)) < 0.999:
		echecs += 1
		notes.append("age negatif : score 1.0 attendu pour l entree future")
	var racine_dv: Dictionary = _lire_store(chemin)
	racine_dv["demi_vie"] = 1
	var fv: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fv.store_string(JSON.stringify(racine_dv))
	fv.close()
	var r5: Dictionary = run({"store": chemin, "maintenant": 1000})
	if int(r5.get("demi_vie", -1)) != 60:
		echecs += 1
		notes.append("demi-vie : clamp a 60 attendu")
	var gros: Dictionary = {"demi_vie": 1000, "entrees": {}}
	var entrees_gros: Dictionary = gros["entrees"] as Dictionary
	for i in range(60):
		entrees_gros[str(i)] = {"horodatage": 1000}
	var fg: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fg.store_string(JSON.stringify(gros))
	fg.close()
	var r6: Dictionary = run({"store": chemin, "maintenant": 1000})
	if (r6.get("top", []) as Array).size() != 50 or int(r6.get("total", -1)) != 60:
		echecs += 1
		notes.append("plafond top : 50 sur 60 attendu")
	var avant: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var r7: Dictionary = run({"store": chemin, "maintenant": 100000000, "purger": false})
	var apres_r7: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	if int(r7.get("purges", -1)) != 0 or apres_r7.size() != avant.size():
		echecs += 1
		notes.append("purger false : aucune ecriture attendue")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
