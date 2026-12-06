extends RefCounted
## text_wrap : retour a la ligne aux espaces (module textkit).
## v1.0 : largeur par defaut 80 colonnes, indentation optionnelle des
## lignes de suite, mot plus long que la largeur coupe proprement.
## Plafond 5000 lignes produites. ascii pur, typage strict.

const PLAFOND: int = 5000

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	var largeur: int = int(args.get("largeur", 80))
	var retrait: String = str(args.get("retrait", ""))
	if largeur < 10 or largeur > 500:
		return {"ok": false, "error": "largeur hors bornes (10..500)"}
	var mots: PackedStringArray = texte.replace("\n", " \n ").split(" ", false)
	var lignes: PackedStringArray = PackedStringArray()
	var courante: String = ""
	for mot in mots:
		if lignes.size() >= PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " lignes depasse"}
		if mot == "\n":
			lignes.append(courante)
			courante = ""
			continue
		var essai: String = (courante + " " + mot).strip_edges() if courante != "" else mot
		if essai.length() <= largeur:
			courante = essai
		elif courante == "":
			# mot plus long que la largeur : coupe en tranches.
			var reste: String = mot
			while reste.length() > largeur:
				lignes.append(reste.substr(0, largeur))
				reste = reste.substr(largeur)
			courante = reste
		else:
			lignes.append(courante)
			courante = mot
	if courante != "" or lignes.is_empty():
		lignes.append(courante)
	var sorties: PackedStringArray = PackedStringArray()
	for i in range(lignes.size()):
		if i == 0 or retrait == "":
			sorties.append(str(lignes[i]))
		else:
			sorties.append(retrait + str(lignes[i]))
	var rendu: String = "\n".join(sorties)
	return {"ok": true, "lignes": Array(sorties), "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "un deux trois quatre cinq six", "largeur": 12})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("wrap : echec")
	else:
		for l in (r.get("lignes", []) as Array):
			if str(l).length() > 12:
				echecs += 1
				notes.append("wrap : ligne trop longue : " + str(l))
	var r2: Dictionary = run({"texte": "abcdefghij", "largeur": 10})
	if str(r2.get("resultat", "")) != "abcdefghij":
		echecs += 1
		notes.append("wrap : mot exactement a la largeur")
	var e1: Dictionary = run({"texte": "x", "largeur": 5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("largeur hors bornes acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
