extends RefCounted
## gray_decode : inverse du binaire reflechi (module graykit).
## v1.0 : propagation XOR des bits de poids fort vers faible.
## Plafond 0..2147483647. Calcul pur : aucune ecriture fichier.
## ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var g: int = int(args.get("gray", -1))
	if g < 0 or g > 2147483647:
		return {"ok": false, "error": "gray hors bornes (0..2147483647) : " + str(g)}
	## methode standard : XOR cumule des decalages de poids fort vers faible.
	var res: int = g
	res = res ^ (res >> 16)
	res = res ^ (res >> 8)
	res = res ^ (res >> 4)
	res = res ^ (res >> 2)
	res = res ^ (res >> 1)
	return {"ok": true, "n": res, "resultat": str(g) + " -> " + str(res)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var ge: RefCounted = load("res://addons/mandelkrafter/ai/tools/gray_encode.gd").new()
	for v in [0, 1, 2, 3, 4, 5, 127, 123456]:
		var enc: Dictionary = (ge as Object).call("run", {"n": v})
		var r: Dictionary = run({"gray": int(enc.get("gray", -1))})
		if int(r.get("n", -1)) != v:
			echecs += 1
			notes.append("aller-retour echoue pour " + str(v))
	var e1: Dictionary = run({"gray": -1})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("negatif accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
