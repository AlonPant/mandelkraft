class_name MemAuditDiff
extends RefCounted
## memaudit_diff : comparaison de deux audits (module memauditkit).
## v1.0 : deltas par store (entrees, octets) et orphelins apparus ou
## disparus entre deux audits de user://ia/memaudit.json (par defaut
## les deux plus recents, ou indices passes en argument). Lecture
## seule. ascii pur, typage strict, pas de lambda.

const STORE_DEFAUT: String = "user://ia/memaudit.json"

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
	var audits: Array = _lire_store(chemin).get("audits", []) as Array
	if audits.size() < 2:
		return {"ok": false, "error": "il faut au moins deux audits pour comparer"}
	var indice_a: int = clampi(int(args.get("indice_a", audits.size() - 2)), 0, audits.size() - 1)
	var indice_b: int = clampi(int(args.get("indice_b", audits.size() - 1)), 0, audits.size() - 1)
	if indice_a == indice_b:
		return {"ok": false, "error": "les deux indices designent le meme audit"}
	var audit_a: Dictionary = audits[indice_a] as Dictionary
	var audit_b: Dictionary = audits[indice_b] as Dictionary
	var stores_a: Dictionary = audit_a.get("stores", {}) as Dictionary
	var stores_b: Dictionary = audit_b.get("stores", {}) as Dictionary
	var deltas: Dictionary = {}
	var lignes: Array = []
	for nom in stores_b.keys():
		var sb: Dictionary = stores_b[nom] as Dictionary
		var sa: Dictionary = stores_a.get(nom, {}) as Dictionary
		var d_entrees: int = int(sb.get("entrees", 0)) - int(sa.get("entrees", 0))
		var d_octets: int = int(sb.get("octets", 0)) - int(sa.get("octets", 0))
		deltas[nom] = {"entrees": d_entrees, "octets": d_octets}
		lignes.append(nom + " : " + ("+" if d_entrees >= 0 else "") + str(d_entrees) + " entree(s), " + ("+" if d_octets >= 0 else "") + str(d_octets) + " o")
	for nom_a in stores_a.keys():
		if not stores_b.has(nom_a):
			lignes.append(nom_a + " : store disparu")
	var orph_a: Array = audit_a.get("orphelins", []) as Array
	var orph_b: Array = audit_b.get("orphelins", []) as Array
	var apparus: Array = []
	var disparus: Array = []
	for o in orph_b:
		if not orph_a.has(o):
			apparus.append(o)
	for o in orph_a:
		if not orph_b.has(o):
			disparus.append(o)
	return {"ok": true, "deltas": deltas, "orphelins_apparus": apparus, "orphelins_disparus": disparus, "resultat": "\n".join(lignes)}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memauditkit", "version": "1.3", "classe": "MemAuditDiff", "fichiers": ["addons/mandelkrafter/ai/core/memaudit_run.gd", "addons/mandelkrafter/ai/core/memaudit_diff.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_memaudit_diff.json"
	DirAccess.remove_absolute(chemin)
	var racine: Dictionary = {"audits": [
		{"horodatage": 1000, "stores": {"cache": {"entrees": 10, "octets": 500, "plafond": 1000, "taux": 0.5, "orphelins": 0}}, "orphelins": ["x"]},
		{"horodatage": 2000, "stores": {"cache": {"entrees": 8, "octets": 400, "plafond": 1000, "taux": 0.4, "orphelins": 0}}, "orphelins": ["x", "y"]}
	]}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(racine))
	f.close()
	var r1: Dictionary = run({"store": chemin})
	var deltas: Dictionary = r1.get("deltas", {}) as Dictionary
	var cache: Dictionary = deltas.get("cache", {}) as Dictionary
	if int(cache.get("entrees", 0)) != -2 or int(cache.get("octets", 0)) != -100:
		echecs += 1
		notes.append("deltas attendus : -2 entrees, -100 o")
	var apparus: Array = r1.get("orphelins_apparus", []) as Array
	if apparus != ["y"]:
		echecs += 1
		notes.append("orphelin y attendu parmi les apparus")
	var r2: Dictionary = run({"store": chemin, "indice_a": 0, "indice_b": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("indices identiques : refus attendu")
	var r3: Dictionary = run({"store": chemin + ".vide"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("store absent : refus attendu")
	var racine_2: Dictionary = {"audits": [
		{"horodatage": 1000, "stores": {"cache": {"entrees": 10, "octets": 500}, "vieux": {"entrees": 4, "octets": 40}}, "orphelins": ["x", "w"]},
		{"horodatage": 2000, "stores": {"cache": {"entrees": 12, "octets": 600}}, "orphelins": ["x"]}
	]}
	var f2: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f2.store_string(JSON.stringify(racine_2))
	f2.close()
	var r4: Dictionary = run({"store": chemin})
	var deltas_r4: Dictionary = r4.get("deltas", {}) as Dictionary
	if deltas_r4.has("vieux") or int((deltas_r4.get("cache", {}) as Dictionary).get("entrees", 0)) != 2:
		echecs += 1
		notes.append("store disparu : vieux hors deltas, cache +2 attendus")
	if str(r4.get("resultat", "")).find("vieux : store disparu") < 0:
		echecs += 1
		notes.append("store disparu : ligne de rapport attendue")
	var disparus_r4: Array = r4.get("orphelins_disparus", []) as Array
	if disparus_r4 != ["w"]:
		echecs += 1
		notes.append("orphelin w attendu parmi les disparus")
	var r5: Dictionary = run({"store": chemin, "indice_a": 0, "indice_b": 1})
	var deltas_r5: Dictionary = r5.get("deltas", {}) as Dictionary
	if int((deltas_r5.get("cache", {}) as Dictionary).get("entrees", 0)) != 2:
		echecs += 1
		notes.append("indices explicites : meme delta attendu")
	DirAccess.remove_absolute(chemin)
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
