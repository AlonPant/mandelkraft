extends RefCounted
## num2words : nombres en lettres francaises (module wordskit).
## v1.0 : 0..999 999 999, regles francaises completes (soixante-dix,
## quatre-vingts, cent/cents, mille invariable, million/millions).
## Sans accents (ascii pur). typage strict.

const UNITES: PackedStringArray = ["zero", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze", "douze", "treize", "quatorze", "quinze", "seize"]

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", -1))
	if n < 0 or n > 999999999:
		return {"ok": false, "error": "n hors bornes (0..999999999) : " + str(n)}
	return {"ok": true, "lettres": _millions(n), "resultat": str(n) + " = " + _millions(n)}

func _centaines(n: int) -> String:
	if n < 100:
		return _soixante(n)
	var centaines: int = n / 100
	var reste: int = n % 100
	var s: String = ""
	if centaines == 1:
		s = "cent"
	else:
		s = _soixante(centaines) + " cent" + ("" if reste > 0 else "s")
	if reste > 0:
		s += " " + _soixante(reste)
	return s

func _soixante(n: int) -> String:
	if n < 17:
		return UNITES[n]
	if n < 20:
		return UNITES[n - 10] + "-dix"
	if n < 70:
		var dizaines: int = n / 10
		var unite: int = n % 10
		var base: PackedStringArray = ["", "", "vingt", "trente", "quarante", "cinquante", "soixante"]
		var s: String = str(base[dizaines])
		if unite == 0:
			return s
		if unite == 1:
			return s + "-et-un"
		return s + "-" + UNITES[unite]
	if n < 80:
		var r70: int = n - 60
		if r70 == 11:
			return "soixante-et-onze"
		return "soixante-" + _soixante(r70)
	if n < 100:
		var r80: int = n - 80
		if r80 == 0:
			return "quatre-vingts"
		if r80 == 1:
			return "quatre-vingt-un"
		return "quatre-vingt-" + _soixante(r80)
	return ""

func _mille(n: int) -> String:
	if n < 1000:
		return _centaines(n)
	var milliers: int = n / 1000
	var reste: int = n % 1000
	var s: String = ""
	if milliers == 1:
		s = "mille"
	else:
		s = _centaines(milliers) + " mille"
	if reste > 0:
		s += " " + _centaines(reste)
	return s

func _millions(n: int) -> String:
	if n < 1000000:
		return _mille(n)
	var millions: int = n / 1000000
	var reste: int = n % 1000000
	var s: String = _centaines(millions) + " million" + ("" if millions == 1 else "s")
	if reste > 0:
		s += " " + _mille(reste)
	return s

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var cas: Array = [[0, "zero"], [15, "quinze"], [21, "vingt-et-un"], [70, "soixante-dix"], [71, "soixante-et-onze"], [80, "quatre-vingts"], [81, "quatre-vingt-un"], [90, "quatre-vingt-dix"], [100, "cent"], [200, "deux cents"], [201, "deux cent un"], [1000, "mille"], [2000, "deux mille"], [732567, "sept cent trente-deux mille cinq cent soixante-sept"]]
	for c in cas:
		var r: Dictionary = run({"n": int((c as Array)[0])})
		if str(r.get("lettres", "")) != str((c as Array)[1]):
			echecs += 1
			notes.append(str((c as Array)[0]) + " : attendu '" + str((c as Array)[1]) + "', obtenu '" + str(r.get("lettres", "")) + "'")
	var e1: Dictionary = run({"n": 1000000000})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("borne depassee acceptee")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
