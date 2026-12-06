class_name PinMemList
extends RefCounted
## pinmem_list : consultation des epingles memoire (module pinmemkit).
## v1.0 : liste triee des entrees epinglees et verification qu une
## liste d evictions proposees les respecte (epingle = protegee).
## Lecture seule. ascii pur, typage strict, pas de lambda.

const PLAFOND_LISTE: int = 100
const STORE_DEFAUT: String = "user://ia/pinmem.json"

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
	var epingles: Dictionary = _lire_store(chemin).get("epingles", {}) as Dictionary
	var cles: Array = []
	for cle in epingles.keys():
		cles.append(cle)
	cles.sort()
	var liste: Array = []
	var compteur: int = 0
	for cle in cles:
		if compteur >= PLAFOND_LISTE:
			break
		var e: Dictionary = epingles[cle] as Dictionary
		liste.append({"cle": cle, "motif": str(e.get("motif", ""))})
		compteur += 1
	var evictions: Array = args.get("evictions", []) as Array
	var protegees: Array = []
	var libres: Array = []
	for ev in evictions:
		var cle_ev: String = str(ev)
		if epingles.has(cle_ev):
			protegees.append(cle_ev)
		else:
			libres.append(cle_ev)
	var lignes: Array = []
	for l in liste:
		lignes.append(str(l.get("cle", "")) + " (" + str(l.get("motif", "")) + ")")
	if evictions.size() > 0:
		lignes.append("evictions protegees : " + str(protegees.size()) + ", libres : " + str(libres.size()))
	return {"ok": true, "epingles": liste, "total": epingles.size(), "protegees": protegees, "libres": libres, "resultat": "\n".join(lignes) if lignes.size() > 0 else "aucune epingle"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pinmemkit", "version": "1.3", "classe": "PinMemList", "fichiers": ["addons/mandelkrafter/ai/core/pinmem_add.gd", "addons/mandelkrafter/ai/core/pinmem_list.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_pinmem_list.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"store": chemin})
	if not bool(r1.get("ok", false)) or int(r1.get("total", -1)) != 0:
		echecs += 1
		notes.append("store absent : total 0 attendu")
	var factice: Dictionary = {"epingles": {"bilan": {"motif": "permanent", "horodatage": 1}, "contexte": {"motif": "session", "horodatage": 2}}}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(factice))
	f.close()
	var r2: Dictionary = run({"store": chemin, "evictions": ["bilan", "autre"]})
	var protegees: Array = r2.get("protegees", []) as Array
	var libres: Array = r2.get("libres", []) as Array
	if protegees != ["bilan"] or libres != ["autre"]:
		echecs += 1
		notes.append("evictions : bilan protege, autre libre attendus")
	var epingles: Array = r2.get("epingles", []) as Array
	if epingles.size() != 2 or str((epingles[0] as Dictionary).get("cle", "")) != "bilan":
		echecs += 1
		notes.append("liste triee : bilan attendu en premier")
	if str(r1.get("resultat", "")) != "aucune epingle":
		echecs += 1
		notes.append("store absent : rapport aucune epingle attendu")
	if str(r2.get("resultat", "")).find("bilan (permanent)") < 0:
		echecs += 1
		notes.append("rapport : motif entre parentheses attendu")
	var r2b: Dictionary = run({"store": chemin})
	if str(r2b.get("resultat", "")).find("evictions protegees") >= 0:
		echecs += 1
		notes.append("sans evictions : pas de ligne de bilan attendue")
	var gros: Dictionary = {"epingles": {}}
	var epingles_gros: Dictionary = gros["epingles"] as Dictionary
	for i in range(120):
		epingles_gros[str(i)] = {"motif": "remplissage", "horodatage": 1}
	var fg: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fg.store_string(JSON.stringify(gros))
	fg.close()
	var r3: Dictionary = run({"store": chemin})
	if (r3.get("epingles", []) as Array).size() != 100 or int(r3.get("total", -1)) != 120:
		echecs += 1
		notes.append("plafond de liste : 100 sur 120 attendu")
	var tri: Dictionary = {"epingles": {"bilan": {"motif": "permanent", "horodatage": 1}, "contexte": {"motif": "session", "horodatage": 2}, "azerty": {"motif": "test", "horodatage": 3}}}
	var ft: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	ft.store_string(JSON.stringify(tri))
	ft.close()
	var r4: Dictionary = run({"store": chemin})
	var liste_r4: Array = r4.get("epingles", []) as Array
	if str((liste_r4[0] as Dictionary).get("cle", "")) != "azerty":
		echecs += 1
		notes.append("tri alphabetique : azerty attendu en premier")
	DirAccess.remove_absolute(chemin)
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
