extends RefCounted
## railfence_decode : dechiffrement rail fence (module railfencekit).
## v1.0 : reconstruit le parcours zigzag, place les caracteres de
## l encode dans l ordre, puis lit le zigzag. Plafond 2000
## caracteres. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND_TEXTE: int = 2000
const PLAFOND_RAILS: int = 20

func _rail_de(i: int, rails: int) -> int:
	var cycle: int = 2 * rails - 2
	var pos: int = i % cycle
	if pos < rails:
		return pos
	return cycle - pos

func run(args: Dictionary) -> Dictionary:
	var encode: String = str(args.get("encode", ""))
	var rails: int = int(args.get("rails", 3))
	if encode == "":
		return {"ok": false, "error": "argument encode requis"}
	if encode.length() > PLAFOND_TEXTE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_TEXTE) + " caracteres depasse"}
	if rails < 2 or rails > PLAFOND_RAILS:
		return {"ok": false, "error": "rails doit etre compris entre 2 et " + str(PLAFOND_RAILS)}
	var par_rail: PackedInt32Array = PackedInt32Array()
	par_rail.resize(rails)
	for i in range(encode.length()):
		par_rail[_rail_de(i, rails)] += 1
	var decode: String = ""
	var indices: PackedInt32Array = PackedInt32Array()
	indices.resize(rails)
	for i in range(encode.length()):
		var r: int = _rail_de(i, rails)
		decode += encode[indices[r]]
		indices[r] += 1
	return {"ok": true, "texte": decode, "resultat": decode}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"encode": "WECRLTEERDSOEEFEAOCAIVDEN", "rails": 3})
	if str(r.get("texte", "")) != "WEAREDISCOVEREDFLEEATONCE":
		echecs += 1
		notes.append("dechiffrement canonique echoue : " + str(r.get("texte", "")))
	var encodeur: RefCounted = load("res://addons/mandelkrafter/ai/tools/railfence_encode.gd").new()
	var re: Dictionary = (encodeur as Object).call("run", {"texte": "attaque a l aube", "rails": 4})
	var rd: Dictionary = run({"encode": str(re.get("encode", "")), "rails": 4})
	if str(rd.get("texte", "")) != "attaque a l aube":
		echecs += 1
		notes.append("aller-retour 4 rails echoue")
	var e1: Dictionary = run({"encode": "abc", "rails": 25})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("25 rails accepte (plafond 20)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
