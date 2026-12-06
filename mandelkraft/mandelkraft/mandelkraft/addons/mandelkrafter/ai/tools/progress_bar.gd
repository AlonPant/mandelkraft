extends RefCounted
## progress_bar : barre de progression ascii (module sparkkit).
## v1.0 : "[#####-----] 42%" avec largeur interieure 10..80 (defaut
## 40), caracteres pleins/vides parametrables. Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var valeur: float = float(args.get("valeur", 0.0))
	var maximum: float = float(args.get("max", 100.0))
	var largeur: int = clampi(int(args.get("largeur", 40)), 10, 80)
	var plein: String = str(args.get("plein", "#"))
	var vide: String = str(args.get("vide", "-"))
	if maximum <= 0.0:
		return {"ok": false, "error": "max doit etre strictement positif"}
	if plein.length() != 1 or vide.length() != 1:
		return {"ok": false, "error": "plein et vide doivent etre des caracteres uniques"}
	var ratio: float = clampf(valeur / maximum, 0.0, 1.0)
	var pleins: int = int(round(ratio * float(largeur)))
	var barre: String = plein.repeat(pleins) + vide.repeat(largeur - pleins)
	var pct: int = int(round(ratio * 100.0))
	var rendu: String = "[" + barre + "] " + str(pct) + "%"
	return {"ok": true, "barre": rendu, "pct": pct, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"valeur": 42, "max": 100, "largeur": 10})
	var b: String = str(r.get("barre", ""))
	if not b.begins_with("[####------]") or not b.ends_with("42%"):
		echecs += 1
		notes.append("42% : barre incorrecte : " + b)
	var r2: Dictionary = run({"valeur": 150, "max": 100, "largeur": 10})
	if not str(r2.get("barre", "")).contains("[##########]"):
		echecs += 1
		notes.append("ratio sature : doit etre borne a 100%")
	var r3: Dictionary = run({"valeur": -5, "max": 100, "largeur": 10})
	if not str(r3.get("barre", "")).contains("[----------]"):
		echecs += 1
		notes.append("ratio negatif : doit etre borne a 0%")
	var e1: Dictionary = run({"valeur": 1, "max": 0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("max nul accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
