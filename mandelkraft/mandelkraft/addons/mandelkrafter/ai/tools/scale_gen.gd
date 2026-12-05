extends RefCounted
## scale_gen : gammes et modes (module notekit).
## v1.0 : tonique (ex : C, F#, Bb) + mode parmi majeur, mineur,
## harmonique, dorien, phrygien, lydien, mixolydien, locrien. Retourne
## les noms (dieses) et les frequences (A4 = diapason). Calcul pur :
## aucune ecriture fichier. ascii pur, typage strict.

const NOMS: PackedStringArray = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
const MODES: Dictionary = {
	"majeur": [2, 2, 1, 2, 2, 2, 1],
	"mineur": [2, 1, 2, 2, 1, 2, 2],
	"harmonique": [2, 1, 2, 2, 1, 3, 1],
	"dorien": [2, 1, 2, 2, 2, 1, 2],
	"phrygien": [1, 2, 2, 2, 1, 2, 2],
	"lydien": [2, 2, 2, 1, 2, 2, 1],
	"mixolydien": [2, 2, 1, 2, 2, 1, 2],
	"locrien": [1, 2, 2, 1, 2, 2, 2]
}

func run(args: Dictionary) -> Dictionary:
	var tonique: String = str(args.get("tonique", "C")).strip_edges()
	var mode: String = str(args.get("mode", "majeur"))
	var diapason: float = clampf(float(args.get("diapason", 440.0)), 415.0, 465.0)
	if not MODES.has(mode):
		return {"ok": false, "error": "mode inconnu : " + mode + " (majeur, mineur, harmonique, dorien, phrygien, lydien, mixolydien, locrien)"}
	var nf: RefCounted = load("res://addons/mandelkrafter/ai/tools/note_freq.gd").new()
	var base: Dictionary = (nf as Object).call("_index", tonique + "4")
	if base.is_empty():
		return {"ok": false, "error": "tonique invalide : " + tonique}
	var pas: Array = MODES[mode]
	var index: int = int(base["index"])
	var noms: PackedStringArray = PackedStringArray()
	var freqs: Array = []
	noms.append(NOMS[index % 12])
	var r0: Dictionary = (nf as Object).call("run", {"note": NOMS[index % 12] + "4", "diapason": diapason})
	freqs.append(float(r0.get("freq", 0.0)))
	for p in pas:
		index += int(p)
		var nom: String = str(NOMS[index % 12])
		var octave: int = index / 12
		noms.append(nom + str(octave))
		var ri: Dictionary = (nf as Object).call("run", {"note": nom + str(octave), "diapason": diapason})
		freqs.append(float(ri.get("freq", 0.0)))
	return {"ok": true, "noms": Array(noms), "freqs": freqs, "mode": mode, "resultat": mode + " de " + tonique + " : " + ", ".join(noms)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"tonique": "C", "mode": "majeur"})
	var noms: Array = r.get("noms", []) as Array
	if noms.size() != 8 or str(noms[0]) != "C4" or str(noms[4]) != "G4" or str(noms[7]) != "C5":
		echecs += 1
		notes.append("majeur de C : sequence incorrecte")
	var r2: Dictionary = run({"tonique": "A", "mode": "mineur"})
	var noms2: Array = r2.get("noms", []) as Array
	if str(noms2[2]) != "C5" or str(noms2[6]) != "G5":
		echecs += 1
		notes.append("mineur de A : sequence incorrecte")
	var e1: Dictionary = run({"tonique": "C", "mode": "blues"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("mode inconnu accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
