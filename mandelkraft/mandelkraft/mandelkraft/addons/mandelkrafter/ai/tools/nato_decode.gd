extends RefCounted
## nato_decode : inverse de l epelage OCSAN (module natokit).
## v1.0 : accepte la casse quelconque, mots separes par des espaces,
## mots inconnus ignores (compteur retourne). Plafond 500 mots.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 500
const TABLE: Dictionary = {
	"alfa": "A", "bravo": "B", "charlie": "C", "delta": "D", "echo": "E", "foxtrot": "F", "golf": "G", "hotel": "H", "india": "I", "juliett": "J",
	"kilo": "K", "lima": "L", "mike": "M", "november": "N", "oscar": "O", "papa": "P", "quebec": "Q", "romeo": "R", "sierra": "S", "tango": "T",
	"uniform": "U", "victor": "V", "whiskey": "W", "x-ray": "X", "yankee": "Y", "zulu": "Z",
	"zero": "0", "one": "1", "two": "2", "three": "3", "four": "4", "five": "5", "six": "6", "seven": "7", "eight": "8", "niner": "9"
}

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", "")).strip_edges()
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	var mots: PackedStringArray = texte.to_lower().split(" ", false)
	if mots.size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " mots depasse"}
	var sortie: String = ""
	var ignores: int = 0
	for mot in mots:
		if TABLE.has(str(mot)):
			sortie += str(TABLE[str(mot)])
		else:
			ignores += 1
	if sortie == "":
		return {"ok": false, "error": "aucun mot OCSAN reconnu"}
	return {"ok": true, "texte": sortie, "ignores": ignores, "resultat": sortie}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "Alfa Bravo Charlie"})
	if str(r.get("texte", "")) != "ABC":
		echecs += 1
		notes.append("attendu ABC, obtenu " + str(r.get("texte", "")))
	var r2: Dictionary = run({"texte": "zulu niner"})
	if str(r2.get("texte", "")) != "Z9":
		echecs += 1
		notes.append("attendu Z9, obtenu " + str(r2.get("texte", "")))
	var r3: Dictionary = run({"texte": "alfa inconnu bravo"})
	if int(r3.get("ignores", -1)) != 1:
		echecs += 1
		notes.append("mot inconnu mal compte")
	var e1: Dictionary = run({"texte": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
