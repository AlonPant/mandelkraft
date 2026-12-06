extends RefCounted
## text_ellip : troncature avec points de suspension (module textkit).
## v1.0 : mode "fin" (defaut) ou "milieu", largeur min 5. ascii pur,
## typage strict.

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	var max_chars: int = int(args.get("max", 40))
	var milieu: bool = bool(args.get("milieu", false))
	if max_chars < 5 or max_chars > 10000:
		return {"ok": false, "error": "max hors bornes (5..10000)"}
	if texte.length() <= max_chars:
		return {"ok": true, "texte": texte, "resultat": texte}
	var sortie: String = ""
	if milieu:
		var garde: int = (max_chars - 3) / 2
		sortie = texte.substr(0, garde) + "..." + texte.substr(texte.length() - (max_chars - 3 - garde))
	else:
		sortie = texte.substr(0, max_chars - 3) + "..."
	return {"ok": true, "texte": sortie, "resultat": sortie}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "abcdefghij", "max": 8})
	if str(r.get("texte", "")) != "abcde...":
		echecs += 1
		notes.append("fin : attendu abcde..., obtenu " + str(r.get("texte", "")))
	var r2: Dictionary = run({"texte": "abcdefghij", "max": 8, "milieu": true})
	var t2: String = str(r2.get("texte", ""))
	if t2.length() != 8 or not t2.contains("..."):
		echecs += 1
		notes.append("milieu : longueur ou ellipsis incorrects : " + t2)
	var r3: Dictionary = run({"texte": "court", "max": 40})
	if str(r3.get("texte", "")) != "court":
		echecs += 1
		notes.append("court : ne doit pas etre tronque")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
