extends RefCounted
## syllab_count : comptage de groupes vocaliques (module syllabkit).
## v1.0 : nombre de groupes de voyelles consecutives = estimation du
## nombre de syllabes (rapide, sans decoupe). Plafond 64 caracteres.
## ascii pur, typage strict.

const PLAFOND_MOT: int = 64
const VOYELLES: String = "aeiouy"

func run(args: Dictionary) -> Dictionary:
	var mot: String = str(args.get("mot", "")).to_lower()
	if mot == "":
		return {"ok": false, "error": "argument mot requis"}
	if mot.length() > PLAFOND_MOT:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_MOT) + " caracteres depasse"}
	var groupes: int = 0
	var en_groupe: bool = false
	for c in mot:
		var v: bool = VOYELLES.contains(c)
		if v and not en_groupe:
			groupes += 1
		en_groupe = v
	return {"ok": true, "syllabes": maxi(groupes, 1), "resultat": str(maxi(groupes, 1)) + " groupe(s) vocalique(s)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if int(run({"mot": "bonjour"}).get("syllabes", 0)) != 2:
		echecs += 1
		notes.append("bonjour : 2 groupes attendus (on, ou)")
	if int(run({"mot": "chateau"}).get("syllabes", 0)) != 2:
		echecs += 1
		notes.append("chateau : 2 groupes attendus (a, eau)")
	if int(run({"mot": "brrr"}).get("syllabes", 0)) != 1:
		echecs += 1
		notes.append("sans voyelle : minimum 1 attendu")
	var e1: Dictionary = run({"mot": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("mot vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
