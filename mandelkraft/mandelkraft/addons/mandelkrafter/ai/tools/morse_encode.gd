extends RefCounted
## morse_encode : texte -> morse (module morsekit).
## v1.0 : A-Z et 0-9, lettres separees par un espace, mots par " / ".
## Caracteres inconnus ignores (compteur retourne). Plafond 2000
## caracteres. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND: int = 2000
const TABLE: Dictionary = {
	"A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.", "G": "--.", "H": "....", "I": "..", "J": ".---",
	"K": "-.-", "L": ".-..", "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.", "S": "...", "T": "-",
	"U": "..-", "V": "...-", "W": ".--", "X": "-..-", "Y": "-.--", "Z": "--..",
	"0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-", "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----."
}

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", "")).to_upper()
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var mots: PackedStringArray = texte.split(" ", false)
	var sorties: PackedStringArray = PackedStringArray()
	var ignores: int = 0
	for mot in mots:
		var lettres: PackedStringArray = PackedStringArray()
		for c in str(mot):
			if TABLE.has(str(c)):
				lettres.append(str(TABLE[str(c)]))
			else:
				ignores += 1
		if not lettres.is_empty():
			sorties.append(" ".join(lettres))
	if sorties.is_empty():
		return {"ok": false, "error": "aucun caractere encodable dans : " + texte}
	var rendu: String = " / ".join(sorties)
	return {"ok": true, "morse": rendu, "ignores": ignores, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "SOS"})
	if str(r.get("morse", "")) != "... --- ...":
		echecs += 1
		notes.append("SOS : attendu '... --- ...', obtenu '" + str(r.get("morse", "")) + "'")
	var r2: Dictionary = run({"texte": "AB CD"})
	if str(r2.get("morse", "")) != ".- -... / -.-. -..":
		echecs += 1
		notes.append("mots : separateur incorrect")
	var r3: Dictionary = run({"texte": "a!"})
	if int(r3.get("ignores", -1)) != 1:
		echecs += 1
		notes.append("caractere inconnu non compte")
	var e1: Dictionary = run({"texte": "!!!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte non encodable accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
