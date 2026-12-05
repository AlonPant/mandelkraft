extends RefCounted
## dice_roller : lanceurs de des en notation jdr (module randkit).
## v3.0 : notation "3d6+2", "4d20kh1" (garde les k plus hauts), "2d6kl1"
## (garde les k plus bas), "d100". graine optionnelle = determinisme.
## ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var notation: String = str(args.get("notation", args.get("des", ""))).strip_edges().to_lower().replace(" ", "")
	if notation == "":
		notation = "1d6"
	var graine: int = int(args.get("seed", -1))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if graine >= 0:
		rng.seed = graine
	else:
		rng.randomize()
	var reg: RegEx = RegEx.create_from_string("^([0-9]*)d([0-9]+)(?:(kh|kl)([0-9]+))?([+-][0-9]+)?$")
	var m: RegExMatch = reg.search(notation)
	if m == null:
		return {"ok": false, "error": "notation invalide : " + notation + " (exemples : 3d6+2, 4d20kh1, 2d6kl1, d100)"}
	var n: int = 1
	if m.get_string(1) != "":
		n = clampi(int(m.get_string(1)), 1, 100)
	var faces: int = clampi(int(m.get_string(2)), 2, 1000)
	var mode: String = m.get_string(3)
	var k: int = 1
	if m.get_string(4) != "":
		k = clampi(int(m.get_string(4)), 1, n)
	var bonus: int = 0
	if m.get_string(5) != "":
		bonus = int(m.get_string(5))
	var tirs: Array = []
	for _i in range(n):
		tirs.append(rng.randi_range(1, faces))
	var gardes: Array = tirs.duplicate()
	if mode == "kh":
		gardes.sort()
		gardes = (gardes as Array).slice(n - k)
	elif mode == "kl":
		gardes.sort()
		gardes = (gardes as Array).slice(0, k)
	var total: int = bonus
	for g in gardes:
		total += int(g)
	var detail: String = ""
	for t in tirs:
		detail += str(t) + " "
	return {"ok": true, "total": total, "tirs": tirs, "gardes": gardes, "resultat": notation + " -> [" + detail.strip_edges() + "] = " + str(total)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"notation": "4d20kh1", "seed": 5})
	if not bool(t1.get("ok", false)) or (t1.get("tirs", []) as Array).size() != 4 or (t1.get("gardes", []) as Array).size() != 1:
		echecs += 1
		notes.append("kh : tirage ou garde incorrect")
	else:
		var plus_haut: int = 0
		for t_v in t1.get("tirs", []):
			plus_haut = maxi(plus_haut, int(t_v))
		if int((t1.get("gardes", []) as Array)[0]) != plus_haut:
			echecs += 1
			notes.append("kh : le des garde n est pas le plus haut")
	var t2: Dictionary = run({"notation": "2d6kl1", "seed": 5})
	if not bool(t2.get("ok", false)) or (t2.get("gardes", []) as Array).size() != 1:
		echecs += 1
		notes.append("kl : tirage ou garde incorrect")
	else:
		var plus_bas: int = 7
		for t2_v in t2.get("tirs", []):
			plus_bas = mini(plus_bas, int(t2_v))
		if int((t2.get("gardes", []) as Array)[0]) != plus_bas:
			echecs += 1
			notes.append("kl : le des garde n est pas le plus bas")
	var t3: Dictionary = run({"notation": "3d6+2", "seed": 9})
	var somme: int = 2
	for t3_v in t3.get("tirs", []):
		somme += int(t3_v)
	if int(t3.get("total", -1)) != somme:
		echecs += 1
		notes.append("bonus : total != somme + bonus")
	var t4: Dictionary = run({"notation": "d100", "seed": 3})
	var d: int = int(t4.get("total", 0))
	if d < 1 or d > 100:
		echecs += 1
		notes.append("d100 : hors intervalle")
	var t5: Dictionary = run({"notation": "10d10", "seed": 1})
	if (t5.get("tirs", []) as Array).size() != 10:
		echecs += 1
		notes.append("lot : nombre de des incorrect")
	var e1: Dictionary = run({"notation": "3x6+!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("notation invalide acceptee")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
