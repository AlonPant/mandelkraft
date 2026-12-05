extends RefCounted
## ngram_simil : similarite de Jaccard sur n-grammes (module ngramkit).
## v1.0 : |intersection| / |union| des ensembles de n-grammes de deux
## textes. Recharge ngram_make du meme module. Plafonds herites.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var t1: String = str(args.get("texte1", ""))
	var t2: String = str(args.get("texte2", ""))
	var n: int = clampi(int(args.get("n", 3)), 1, 8)
	if t1 == "" or t2 == "":
		return {"ok": false, "error": "arguments texte1 et texte2 requis"}
	var maker: RefCounted = load("res://addons/mandelkrafter/ai/tools/ngram_make.gd").new()
	var r1: Dictionary = (maker as Object).call("run", {"texte": t1, "n": n})
	if not bool(r1.get("ok", false)):
		return r1
	var r2: Dictionary = (maker as Object).call("run", {"texte": t2, "n": n})
	if not bool(r2.get("ok", false)):
		return r2
	var s1: Dictionary = {}
	for g in r1.get("ngrams", []) as Array:
		s1[str(g)] = true
	var s2: Dictionary = {}
	for g in r2.get("ngrams", []) as Array:
		s2[str(g)] = true
	var inter: int = 0
	for g in s1:
		if s2.has(str(g)):
			inter += 1
	var union: int = s1.size() + s2.size() - inter
	var jaccard: float = 0.0 if union == 0 else float(inter) / float(union)
	return {"ok": true, "jaccard": snappedf(jaccard, 0.001), "resultat": "jaccard=" + str(snappedf(jaccard, 0.001)) + " (" + str(inter) + "/" + str(union) + ", n=" + str(n) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte1": "mandelkraft", "texte2": "mandelkraft", "n": 3})
	if float(r.get("jaccard", -1.0)) != 1.0:
		echecs += 1
		notes.append("textes identiques : jaccard attendu 1.0")
	var r2: Dictionary = run({"texte1": "mandelkraft", "texte2": "mandelkraf", "n": 3})
	if float(r2.get("jaccard", 0.0)) < 0.5:
		echecs += 1
		notes.append("textes proches : jaccard devrait etre eleve")
	var r3: Dictionary = run({"texte1": "abc", "texte2": "xyz", "n": 2})
	if float(r3.get("jaccard", 1.0)) != 0.0:
		echecs += 1
		notes.append("textes disjoints : jaccard attendu 0.0")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
