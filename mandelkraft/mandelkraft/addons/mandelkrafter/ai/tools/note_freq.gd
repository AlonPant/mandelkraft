extends RefCounted
## note_freq : nom de note -> frequence (module notekit).
## v1.0 : temperament egal, reference A4 = diapason (415..465, defaut
## 440). Formats : A4, C#3, Eb2 (diese ou bemol). Frequence plafonnee
## 16..20000 Hz. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const DEMI_TONS: Dictionary = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

func _index(note: String) -> Dictionary:
	var s: String = note.strip_edges()
	if s.length() < 2:
		return {}
	var lettre: String = s.substr(0, 1).to_upper()
	if not DEMI_TONS.has(lettre):
		return {}
	var alt: int = 0
	var reste: String = s.substr(1)
	if reste.begins_with("#"):
		alt = 1
		reste = reste.substr(1)
	elif reste.begins_with("b"):
		alt = -1
		reste = reste.substr(1)
	if not reste.is_valid_int():
		return {}
	var octave: int = int(reste)
	if octave < 0 or octave > 9:
		return {}
	return {"index": octave * 12 + int(DEMI_TONS[lettre]) + alt, "octave": octave, "lettre": lettre, "alt": alt}

func run(args: Dictionary) -> Dictionary:
	var note: String = str(args.get("note", ""))
	var diapason: float = clampf(float(args.get("diapason", 440.0)), 415.0, 465.0)
	if note == "":
		return {"ok": false, "error": "argument note requis (ex : A4, C#3, Eb2)"}
	var info: Dictionary = _index(note)
	if info.is_empty():
		return {"ok": false, "error": "note invalide : " + note + " (ex : A4, C#3, Eb2)"}
	var index_a4: int = 4 * 12 + 9
	var demi: int = int(info["index"]) - index_a4
	var freq: float = diapason * pow(2.0, float(demi) / 12.0)
	if freq < 16.0 or freq > 20000.0:
		return {"ok": false, "error": "frequence hors audible (16..20000 Hz) : " + str(snappedf(freq, 0.1))}
	return {"ok": true, "freq": snappedf(freq, 0.01), "resultat": note + " = " + str(snappedf(freq, 0.01)) + " Hz (A4=" + str(snappedf(diapason, 0.1)) + " Hz)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"note": "A4"})
	if float(r.get("freq", 0.0)) != 440.0:
		echecs += 1
		notes.append("A4 : attendu 440, obtenu " + str(r.get("freq", "")))
	var r2: Dictionary = run({"note": "A5"})
	if float(r2.get("freq", 0.0)) != 880.0:
		echecs += 1
		notes.append("A5 : attendu 880")
	var r3: Dictionary = run({"note": "C4"})
	if float(r3.get("freq", 0.0)) < 261.6 or float(r3.get("freq", 0.0)) > 261.7:
		echecs += 1
		notes.append("C4 : attendu environ 261.63")
	var e1: Dictionary = run({"note": "H4"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("note H acceptee")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
