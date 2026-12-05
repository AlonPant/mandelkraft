extends RefCounted
## morse_decode : morse -> texte (module morsekit).
## v1.0 : inverse de morse_encode (lettres espace, mots " / ").
## Sequences inconnues ignorees (compteur retourne). Plafond 2000
## caracteres. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND: int = 2000
const TABLE: Dictionary = {
	".-": "A", "-...": "B", "-.-.": "C", "-..": "D", ".": "E", "..-.": "F", "--.": "G", "....": "H", "..": "I", ".---": "J",
	"-.-": "K", ".-..": "L", "--": "M", "-.": "N", "---": "O", ".--.": "P", "--.-": "Q", ".-.": "R", "...": "S", "-": "T",
	"..-": "U", "...-": "V", ".--": "W", "-..-": "X", "-.--": "Y", "--..": "Z",
	"-----": "0", ".----": "1", "..---": "2", "...--": "3", "....-": "4", ".....": "5", "-....": "6", "--...": "7", "---..": "8", "----.": "9"
}

func run(args: Dictionary) -> Dictionary:
	var morse: String = str(args.get("morse", "")).strip_edges()
	if morse == "":
		return {"ok": false, "error": "argument morse requis"}
	if morse.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var mots: PackedStringArray = morse.split(" / ", false)
	var sorties: PackedStringArray = PackedStringArray()
	var ignores: int = 0
	for mot in mots:
		var mot_sortie: String = ""
		for lettre in str(mot).split(" ", false):
			if TABLE.has(str(lettre)):
				mot_sortie += str(TABLE[str(lettre)])
			else:
				ignores += 1
		if mot_sortie != "":
			sorties.append(mot_sortie)
	if sorties.is_empty():
		return {"ok": false, "error": "aucune sequence decodable"}
	var rendu: String = " ".join(sorties)
	return {"ok": true, "texte": rendu, "ignores": ignores, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"morse": "... --- ..."})
	if str(r.get("texte", "")) != "SOS":
		echecs += 1
		notes.append("SOS : attendu, obtenu " + str(r.get("texte", "")))
	var r2: Dictionary = run({"morse": ".- -... / -.-. -.."})
	if str(r2.get("texte", "")) != "AB CD":
		echecs += 1
		notes.append("mots : attendu AB CD, obtenu " + str(r2.get("texte", "")))
	var r3: Dictionary = run({"morse": "...... X"})
	if int(r3.get("ignores", -1)) != 2:
		echecs += 1
		notes.append("sequences inconnues mal comptees")
	var e1: Dictionary = run({"morse": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("morse vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
