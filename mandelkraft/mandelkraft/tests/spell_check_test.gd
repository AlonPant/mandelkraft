extends RefCounted
## tests de SpellCheck : pliage ascii, detection des inconnues, suggestions
## Levenshtein, dictionnaire personnel temporaire. aucun reseau.

const TMP_PERSO: String = "user://tmp_spell_test_perso.json"

func test_fold_accents() -> String:
	var sp: RefCounted = load("res://addons/mandelkrafter/ai/tools/spell_check.gd").new()
	var folded: String = sp.call("fold", String.chr(233) + String.chr(232) + String.chr(224))
	if folded != "eea":
		return "pliage attendu eea, obtenu : " + folded
	return ""

func test_check_text_detection() -> String:
	var sp: RefCounted = load("res://addons/mandelkrafter/ai/tools/spell_check.gd").new()
	sp.set("perso_path", TMP_PERSO)
	var r: Dictionary = sp.call("check_text", "# le module genere une requete\n# zzzqqx inconnue\n# version 1.7 ok\n")
	var mots: Array = r.get("mots", [])
	if int(r.get("lignes", 0)) != 3:
		return "3 lignes attendues, obtenu : " + str(int(r.get("lignes", 0)))
	if mots.size() != 1:
		return "1 seul mot inconnu attendu (zzzqqx), obtenu : " + str(mots.size())
	if mots.size() == 1 and str(mots[0].get("mot", "")) != "zzzqqx":
		return "le mot inconnu attendu est zzzqqx"
	return ""

func test_suggestions_levenshtein() -> String:
	var sp: RefCounted = load("res://addons/mandelkrafter/ai/tools/spell_check.gd").new()
	var sugg: PackedStringArray = sp.call("suggest", "ortographe", 3)
	if not sugg.has("orthographe"):
		return "la suggestion orthographe est attendue pour ortographe"
	return ""

func test_dictionnaire_personnel() -> String:
	var sp: RefCounted = load("res://addons/mandelkrafter/ai/tools/spell_check.gd").new()
	sp.set("perso_path", TMP_PERSO)
	var add_res: Dictionary = sp.call("add_personal", "mandelkraft")
	if not bool(add_res.get("ok", false)):
		return "ajout personnel attendu ok : " + str(add_res.get("error", ""))
	var r: Dictionary = sp.call("check_text", "mandelkraft zzzqqx\n")
	var mots: Array = r.get("mots", [])
	if mots.size() != 1:
		return "mandelkraft devrait etre reconnu apres ajout, inconnues obtenues : " + str(mots.size())
	var summary: String = sp.call("perso_summary")
	if not summary.contains("1 mot"):
		return "le resume devrait compter 1 mot : " + summary
	DirAccess.remove_absolute(TMP_PERSO)
	return ""

func test_regex_reuse() -> String:
	var sp: RefCounted = load("res://addons/mandelkrafter/ai/tools/spell_check.gd").new()
	var r1: Dictionary = sp.call("check_text", "erreur simple zzzqqx\n")
	var r2: Dictionary = sp.call("check_text", "erreur simple zzzqqx\n")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "les deux passages devraient reussir avec la regex en reserve"
	var stats: String = str(sp.call("regex_stats"))
	if stats == "":
		return "regex_stats devrait decrire la reserve"
	return ""
