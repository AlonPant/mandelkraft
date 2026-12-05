extends RefCounted
## syllab_split : decoupe syllabique approchee (module syllabkit).
## v1.0 : regles simples sur voyelles (a e i o u y) : coupe entre une
## voyelle et une consonne suivie d une voyelle (V-CV) ; deux
## consonnes se separeraient (VC-CV simplifie en V-CCV attache).
## Digrammes insecables : gn, ph, ch, qu. Plafond 64 caracteres.
## ascii pur, typage strict.

const PLAFOND_MOT: int = 64
const VOYELLES: String = "aeiouy"
const DIGRAMMES: Array = ["gn", "ph", "ch", "qu"]

func _est_voyelle(c: String) -> bool:
	return VOYELLES.contains(c)

func _digramme_en(mot: String, i: int) -> bool:
	if i + 1 >= mot.length():
		return false
	var duo: String = mot.substr(i, 2)
	for d in DIGRAMMES:
		if duo == str(d):
			return true
	return false

## indices de coupure du mot (apres chaque position retournee).
func _coupures(mot: String) -> PackedInt32Array:
	var coupes: PackedInt32Array = PackedInt32Array()
	var i: int = 1
	while i < mot.length() - 1:
		var c: String = mot[i]
		var suiv: String = mot[i + 1]
		if _est_voyelle(c) and not _est_voyelle(suiv):
			if i + 2 < mot.length() and _est_voyelle(mot[i + 2]) and not _digramme_en(mot, i + 1):
				coupes.append(i + 1)
				i += 2
				continue
		i += 1
	return coupes

func run(args: Dictionary) -> Dictionary:
	var mot: String = str(args.get("mot", "")).to_lower()
	if mot == "":
		return {"ok": false, "error": "argument mot requis"}
	if mot.length() > PLAFOND_MOT:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_MOT) + " caracteres depasse"}
	for c in mot:
		if not ((c >= "a" and c <= "z") or c == "-" or c == "'"):
			return {"ok": false, "error": "lettres a-z uniquement (ascii), caractere refuse : " + str(c)}
	var coupes: PackedInt32Array = _coupures(mot)
	if coupes.is_empty():
		return {"ok": true, "syllabes": [mot], "nb": 1, "resultat": mot + " : 1 syllabe"}
	var syllabes: PackedStringArray = PackedStringArray()
	var debut: int = 0
	for fin in coupes:
		syllabes.append(mot.substr(debut, fin - debut))
		debut = fin
	syllabes.append(mot.substr(debut))
	return {"ok": true, "syllabes": Array(syllabes), "nb": syllabes.size(), "resultat": "-".join(syllabes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"mot": "bonjour"})
	if str(r.get("resultat", "")) != "bon-jour":
		echecs += 1
		notes.append("bonjour : attendu bon-jour, obtenu " + str(r.get("resultat", "")))
	var r2: Dictionary = run({"mot": "chat"})
	if int(r2.get("nb", 2)) != 1:
		echecs += 1
		notes.append("chat : digramme ch inseparable, 1 syllabe attendue")
	var r3: Dictionary = run({"mot": "ligne"})
	if str(r3.get("resultat", "")) != "li-gne":
		echecs += 1
		notes.append("ligne : attendu li-gne (gn inseparable), obtenu " + str(r3.get("resultat", "")))
	var e1: Dictionary = run({"mot": "chateau"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("accent accepte (ascii pur requis)")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
