class_name TierMemStatus
extends RefCounted
## tiermem_status : comptabilite de la memoire a trois niveaux
## (module tiermemkit). v1.0 : compteurs et listes par niveau
## (chaud, tiede, froid), rapport texte. Lecture seule : aucune
## ecriture fichier. ascii pur, typage strict, pas de lambda.

const NIVEAUX: Array = ["chaud", "tiede", "froid"]
const PLAFOND_LISTE: int = 50
const STORE_DEFAUT: String = "user://ia/tiermem.json"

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

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("store", STORE_DEFAUT))
	var entrees: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var comptes: Dictionary = {"chaud": 0, "tiede": 0, "froid": 0}
	var listes: Dictionary = {"chaud": [], "tiede": [], "froid": []}
	for cle in entrees.keys():
		var e: Dictionary = entrees[cle] as Dictionary
		var niveau: String = str(e.get("niveau", "froid"))
		if comptes.has(niveau):
			comptes[niveau] = int(comptes[niveau]) + 1
			var liste: Array = listes[niveau] as Array
			if liste.size() < PLAFOND_LISTE:
				liste.append(cle)
	var lignes: Array = []
	for niveau in NIVEAUX:
		lignes.append(str(niveau) + " : " + str(int(comptes[str(niveau)])) + " entree(s)")
	return {"ok": true, "comptes": comptes, "listes": listes, "total": entrees.size(), "resultat": "\n".join(lignes)}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "tiermemkit", "version": "1.3", "classe": "TierMemStatus", "fichiers": ["addons/mandelkrafter/ai/core/tiermem_set.gd", "addons/mandelkrafter/ai/core/tiermem_status.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_tiermem_status.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"store": chemin})
	if not bool(r1.get("ok", false)) or int(r1.get("total", -1)) != 0:
		echecs += 1
		notes.append("store absent : total 0 attendu")
	var factice: Dictionary = {"entrees": {"a": {"niveau": "chaud", "horodatage": 1, "usages": 0}, "b": {"niveau": "froid", "horodatage": 2, "usages": 0}}}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(factice))
	f.close()
	var r2: Dictionary = run({"store": chemin})
	var comptes: Dictionary = r2.get("comptes", {}) as Dictionary
	if int(comptes.get("chaud", -1)) != 1 or int(comptes.get("froid", -1)) != 1 or int(comptes.get("tiede", -1)) != 0:
		echecs += 1
		notes.append("comptes attendus chaud=1, tiede=0, froid=1")
	var fc: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fc.store_string("pas du json")
	fc.close()
	var r3: Dictionary = run({"store": chemin})
	if not bool(r3.get("ok", false)) or int(r3.get("total", -1)) != 0:
		echecs += 1
		notes.append("store corrompu : traite comme vide attendu")
	var fd: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fd.store_string(JSON.stringify({"entrees": {"a": {"niveau": "chaud", "horodatage": 1, "usages": 0}, "z": {"niveau": "archaique", "horodatage": 2, "usages": 0}}}))
	fd.close()
	var r4: Dictionary = run({"store": chemin})
	var comptes_r4: Dictionary = r4.get("comptes", {}) as Dictionary
	if int(comptes_r4.get("chaud", -1)) != 1 or int(r4.get("total", -1)) != 2:
		echecs += 1
		notes.append("niveau inconnu : ignore des comptes mais compte au total")
	var listes_r4: Dictionary = r4.get("listes", {}) as Dictionary
	var liste_chaud: Array = listes_r4.get("chaud", []) as Array
	if liste_chaud.size() != 1 or str(liste_chaud[0]) != "a":
		echecs += 1
		notes.append("liste chaud : a attendu")
	if not (listes_r4.get("tiede", []) as Array).is_empty():
		echecs += 1
		notes.append("liste tiede : vide attendu")
	var gros: Dictionary = {"entrees": {}}
	var entrees_gros: Dictionary = gros["entrees"] as Dictionary
	for i in range(60):
		entrees_gros[str(i)] = {"niveau": "chaud", "horodatage": 1, "usages": 0}
	var fg: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fg.store_string(JSON.stringify(gros))
	fg.close()
	var r5: Dictionary = run({"store": chemin})
	var listes_r5: Dictionary = r5.get("listes", {}) as Dictionary
	if int(r5.get("total", -1)) != 60 or (listes_r5.get("chaud", []) as Array).size() != 50:
		echecs += 1
		notes.append("plafond de liste : 50 cles listees sur 60 attendu")
	var r6: Dictionary = run({"store": chemin})
	var lignes_r6: Array = str(r6.get("resultat", "")).split("\n")
	if lignes_r6.size() != 3:
		echecs += 1
		notes.append("rapport : 3 lignes attendues")
	DirAccess.remove_absolute(chemin)
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
