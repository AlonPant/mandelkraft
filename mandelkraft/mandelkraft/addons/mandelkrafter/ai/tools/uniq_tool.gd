class_name UniqTool
extends RefCounted

## dedoublonnage de lignes pour l agent mandelkraft.
## insensible a la casse optionnel, comptage des occurrences, tri
## alphabetique ou par frequence. pur calcul, aucun fichier, aucun reseau.
## typage strict, ascii sans accents.

func dedoublonne(texte: String, insensible: bool, tri: String) -> Dictionary:
	var lignes: PackedStringArray = texte.split("\n")
	var compte: Dictionary = {}
	var ordre: Array = []
	for l in lignes:
		var cle: String = l
		if insensible:
			cle = l.to_lower()
		if compte.has(cle):
			compte[cle] = int(compte[cle]) + 1
		else:
			compte[cle] = 1
			ordre.append(cle)
	var occurrences: Dictionary = {}
	for cle in ordre:
		occurrences[cle] = int(compte[cle])
	var uniques: Array = ordre.duplicate()
	if tri == "alphabetique":
		uniques.sort()
	elif tri == "frequence":
		uniques.sort_custom(Callable(self, "_tri_cle").bind(compte))
	var total: int = lignes.size()
	return {
		"ok": true,
		"lignes": uniques,
		"occurrences": occurrences,
		"total": total,
		"uniques": uniques.size()
	}

func _tri_cle(a: String, b: String, compte: Dictionary) -> bool:
	var ca: int = int(compte.get(a, 0))
	var cb: int = int(compte.get(b, 0))
	if ca != cb:
		return ca > cb
	return a < b

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "unique : echec"
	return "unique : " + str(int(r.get("uniques", 0))) + " / " + str(int(r.get("total", 0)))
