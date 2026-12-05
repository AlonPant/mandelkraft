extends RefCounted
## name_dedupe : doublons phonetiques de noms (module soundexkit).
## v1.0 : regroupe une liste de noms par code soundex identique et
## retourne les groupes de taille >= 2. Complement de dup_scan
## (contenus de fichiers) et de levkit (distance d edition).
## Plafond 500 noms. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict. Comparateur nomme (pas de lambda).

const PLAFOND: int = 500

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("noms", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument noms requis"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " noms depasse"}
	var sx: RefCounted = load("res://addons/mandelkrafter/ai/tools/soundex.gd").new()
	var groupes: Dictionary = {}
	for n in brut as Array:
		var nom: String = str(n).strip_edges()
		if nom == "":
			continue
		var r: Dictionary = sx.call("run", {"nom": nom})
		if not bool(r.get("ok", false)):
			continue
		var code: String = str(r.get("code", ""))
		if not groupes.has(code):
			groupes[code] = []
		(groupes[code] as Array).append(nom)
	var doublons: Array = []
	for code in groupes:
		var g: Array = groupes[code]
		if (g as Array).size() >= 2:
			doublons.append({"code": str(code), "noms": g})
	doublons.sort_custom(_compare_groupes)
	return {"ok": true, "groupes": doublons, "n_groupes": doublons.size(), "resultat": str(doublons.size()) + " groupe(s) de doublons phonetiques"}

## comparateur nomme (convention : pas de lambda) : groupe le plus peuple d abord.
func _compare_groupes(a: Dictionary, b: Dictionary) -> bool:
	return (a.get("noms", []) as Array).size() > (b.get("noms", []) as Array).size()

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"noms": ["Robert", "Rupert", "Margaret", "Marguerite", "Pierre"]})
	if int(r.get("n_groupes", -1)) != 2:
		echecs += 1
		notes.append("attendu 2 groupes, obtenu " + str(r.get("n_groupes", -1)))
	var r2: Dictionary = run({"noms": ["Alpha", "Beta", "Gamma"]})
	if int(r2.get("n_groupes", -1)) != 0:
		echecs += 1
		notes.append("noms distincts : groupes inattendus")
	var e1: Dictionary = run({"noms": []})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("liste vide acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
