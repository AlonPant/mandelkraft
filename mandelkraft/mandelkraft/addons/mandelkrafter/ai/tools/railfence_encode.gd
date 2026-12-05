extends RefCounted
## railfence_encode : chiffrement rail fence (module railfencekit).
## v1.0 : ecriture en zigzag sur 2..20 rails, lecture ligne par
## ligne. Plafond 2000 caracteres. Calcul pur : aucune ecriture
## fichier. ascii pur, typage strict.

const PLAFOND_TEXTE: int = 2000
const PLAFOND_RAILS: int = 20

## numero de rail du caractere d indice i (zigzag 0..rails-1).
func _rail_de(i: int, rails: int) -> int:
	var cycle: int = 2 * rails - 2
	var pos: int = i % cycle
	if pos < rails:
		return pos
	return cycle - pos

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	var rails: int = int(args.get("rails", 3))
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND_TEXTE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_TEXTE) + " caracteres depasse"}
	if rails < 2 or rails > PLAFOND_RAILS:
		return {"ok": false, "error": "rails doit etre compris entre 2 et " + str(PLAFOND_RAILS)}
	if rails >= texte.length() and texte.length() > 1:
		return {"ok": false, "error": "plus de rails que de caracteres : chiffrement sans effet"}
	var lignes: Array = []
	for r in range(rails):
		lignes.append("")
	for i in range(texte.length()):
		var r: int = _rail_de(i, rails)
		lignes[r] = str(lignes[r]) + texte[i]
	var encode: String = "".join(PackedStringArray(lignes))
	return {"ok": true, "encode": encode, "resultat": encode}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "WEAREDISCOVEREDFLEEATONCE", "rails": 3})
	if str(r.get("encode", "")) != "WECRLTEERDSOEEFEAOCAIVDEN":
		echecs += 1
		notes.append("exemple canonique : attendu WECRLTEERDSOEEFEAOCAIVDEN, obtenu " + str(r.get("encode", "")))
	var r2: Dictionary = run({"texte": "AB", "rails": 2})
	if str(r2.get("encode", "")) != "AB":
		echecs += 1
		notes.append("2 caracteres, 2 rails : attendu AB")
	var e1: Dictionary = run({"texte": "abc", "rails": 1})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("1 rail accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
