extends RefCounted
## ngram_make : n-grammes de caracteres (module ngramkit).
## v1.0 : n 1..8 (defaut 3), decoupe glissante sur le texte epure
## (minuscules, lettres et chiffres, espaces compactes). Plafond 2000
## caracteres, 5000 n-grammes. Calcul pur : aucune ecriture fichier.
## ascii pur, typage strict.

const PLAFOND_TEXTE: int = 2000
const PLAFOND_NGRAMS: int = 5000

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	var n: int = clampi(int(args.get("n", 3)), 1, 8)
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND_TEXTE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_TEXTE) + " caracteres depasse"}
	var epure: String = ""
	var dernier_espace: bool = true
	for c in texte.to_lower():
		var cl: String = str(c)
		if (cl >= "a" and cl <= "z") or (cl >= "0" and cl <= "9"):
			epure += cl
			dernier_espace = false
		elif not dernier_espace:
			epure += " "
			dernier_espace = true
	epure = epure.strip_edges()
	if epure.length() < n:
		return {"ok": false, "error": "texte epure trop court pour n=" + str(n)}
	var ngrams: PackedStringArray = PackedStringArray()
	for i in range(epure.length() - n + 1):
		if ngrams.size() >= PLAFOND_NGRAMS:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_NGRAMS) + " n-grammes depasse"}
		ngrams.append(epure.substr(i, n))
	return {"ok": true, "ngrams": Array(ngrams), "n": n, "resultat": str(ngrams.size()) + " n-gramme(s) (n=" + str(n) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "abcd", "n": 2})
	var g: Array = r.get("ngrams", []) as Array
	if g.size() != 3 or str(g[0]) != "ab" or str(g[2]) != "cd":
		echecs += 1
		notes.append("abcd n=2 : attendu [ab, bc, cd], obtenu " + str(g))
	var r2: Dictionary = run({"texte": "a  b", "n": 1})
	var g2: Array = r2.get("ngrams", []) as Array
	if g2.size() != 2:
		echecs += 1
		notes.append("espaces compactes : attendu 2 unites")
	var e1: Dictionary = run({"texte": "ab", "n": 5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte plus court que n accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
