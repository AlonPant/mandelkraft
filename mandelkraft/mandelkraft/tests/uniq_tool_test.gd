extends RefCounted

## tests headless du module uniqkit (UniqTool).
## chaque methode test_ renvoie "" si elle passe, sinon un message d erreur.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/uniq_tool.gd").new()

func test_basique() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "a\nb\na", false, "alphabetique")
	if int(r.get("uniques", 0)) != 2:
		return "basique : 2 uniques attendus"
	if int(r.get("total", 0)) != 3:
		return "basique : 3 lignes attendues"
	return ""

func test_casse() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "A\na\nB", true, "alphabetique")
	if int(r.get("uniques", 0)) != 2:
		return "casse : 2 uniques attendus en insensible"
	var r2: Dictionary = t.call("dedoublonne", "A\na\nB", false, "alphabetique")
	if int(r2.get("uniques", 0)) != 3:
		return "casse : 3 uniques attendus en sensible"
	return ""

func test_occurrences() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "x\nx\nx\ny", false, "alphabetique")
	var occ: Dictionary = r.get("occurrences", {})
	if int(occ.get("x", 0)) != 3:
		return "occurrences : 3 attendues pour x"
	if int(occ.get("y", 0)) != 1:
		return "occurrences : 1 attendue pour y"
	return ""

func test_tri_alphabetique() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "c\na\nb", false, "alphabetique")
	var lignes: Array = r.get("lignes", [])
	if str(lignes[0]) != "a":
		return "tri : a attendu en premier"
	return ""

func test_tri_frequence() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "z\nz\na", false, "frequence")
	var lignes: Array = r.get("lignes", [])
	if str(lignes[0]) != "z":
		return "tri frequence : z attendu en premier"
	return ""

func test_vide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "", false, "alphabetique")
	if int(r.get("total", 1)) != 1:
		return "vide : 1 ligne attendue (chaine vide)"
	if int(r.get("uniques", 1)) != 1:
		return "vide : 1 unique attendue"
	return ""

func test_extras() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", " a \na\nb", false, "alphabetique")
	if int(r.get("uniques", 0)) != 3:
		return "extras : espaces significatifs attendus (3 uniques)"
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "a\na", false, "alphabetique")
	if str(t.call("report", r)) != "unique : 1 / 2":
		return "report : inattendu " + str(t.call("report", r))
	return ""
