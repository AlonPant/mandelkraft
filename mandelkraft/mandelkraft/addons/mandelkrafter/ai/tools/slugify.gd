extends RefCounted
## slugify : transformation d un texte en slug ascii (module slugkit).
## v2.0 : table SRC_CODES d accents, separateur parametrable, longueur
## maximale. ascii pur, typage strict.

const SRC_CODES: Dictionary = {
	"e_aigu": 233, "e_grave": 232, "e_circonflexe": 234, "e_tremma": 235,
	"a_aigu": 225, "a_grave": 224, "a_circonflexe": 226, "a_tremma": 228,
	"i_aigu": 237, "i_grave": 236, "i_circonflexe": 238, "i_tremma": 239,
	"o_aigu": 243, "o_grave": 242, "o_circonflexe": 244, "o_tremma": 246,
	"u_aigu": 250, "u_grave": 249, "u_circonflexe": 251, "u_tremma": 252,
	"c_cedille": 231, "y_tremma": 255, "n_tilde": 241, "ae": 230, "oe": 156, "ss": 223
}
const DST_CODES: Dictionary = {
	"e_aigu": "e", "e_grave": "e", "e_circonflexe": "e", "e_tremma": "e",
	"a_aigu": "a", "a_grave": "a", "a_circonflexe": "a", "a_tremma": "a",
	"i_aigu": "i", "i_grave": "i", "i_circonflexe": "i", "i_tremma": "i",
	"o_aigu": "o", "o_grave": "o", "o_circonflexe": "o", "o_tremma": "o",
	"u_aigu": "u", "u_grave": "u", "u_circonflexe": "u", "u_tremma": "u",
	"c_cedille": "c", "y_tremma": "y", "n_tilde": "n", "ae": "ae", "oe": "oe", "ss": "ss"
}

func _sans_accent(texte: String) -> String:
	var res: String = ""
	for c in texte:
		var code: int = c.unicode_at(0)
		var remplace: bool = false
		for cle in SRC_CODES.keys():
			if int(SRC_CODES[str(cle)]) == code:
				res += str(DST_CODES[str(cle)])
				remplace = true
				break
		if not remplace:
			res += c
	return res

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", args.get("s", "")))
	if texte == "":
		return {"ok": false, "error": "argument texte manquant"}
	var separateur: String = str(args.get("separateur", "-"))
	if separateur == "":
		separateur = "-"
	var longueur_max: int = int(args.get("longueur_max", 80))
	var base: String = _sans_accent(texte).to_lower()
	var slug: String = ""
	for c in base:
		var code: int = c.unicode_at(0)
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57):
			slug += c
		else:
			slug += separateur
	var sep_double: String = separateur + separateur
	while slug.contains(sep_double):
		slug = slug.replace(sep_double, separateur)
	slug = slug.strip_edges(true, true)
	if slug.begins_with(separateur):
		slug = slug.substr(separateur.length())
	if slug.ends_with(separateur):
		slug = slug.substr(0, slug.length() - separateur.length())
	if longueur_max > 0 and slug.length() > longueur_max:
		slug = slug.substr(0, longueur_max)
		if slug.ends_with(separateur):
			slug = slug.substr(0, slug.length() - separateur.length())
	if slug == "":
		return {"ok": false, "error": "slug vide apres nettoyage"}
	return {"ok": true, "slug": slug, "resultat": slug}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var e_accent: String = String.chr(233)
	var a_grave: String = String.chr(224)
	var c_cedille: String = String.chr(231)
	var s1: Dictionary = run({"texte": "Bonjour le Monde !"})
	if str(s1.get("slug", "")) != "bonjour-le-monde":
		echecs += 1
		notes.append("slug simple : bonjour-le-monde attendu")
	var s2: Dictionary = run({"texte": "Caf" + e_accent + " " + a_grave + " cr" + e_accent + "me"})
	if str(s2.get("slug", "")) != "cafe-a-creme":
		echecs += 1
		notes.append("accents : cafe-a-creme attendu")
	var s3: Dictionary = run({"texte": "Gar" + c_cedille + "on 2024", "separateur": "_"})
	if str(s3.get("slug", "")) != "garcon_2024":
		echecs += 1
		notes.append("separateur _ : garcon_2024 attendu")
	var s4: Dictionary = run({"texte": "A".repeat(100), "longueur_max": 20})
	if str(s4.get("slug", "")).length() != 20:
		echecs += 1
		notes.append("longueur_max : 20 caracteres attendus")
	var s5: Dictionary = run({"texte": "--multi   traits--"})
	if str(s5.get("slug", "")) != "multi-traits":
		echecs += 1
		notes.append("tirets : multi-traits attendu")
	var e1: Dictionary = run({})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
