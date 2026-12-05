extends RefCounted
## rand_gen : generation de valeurs aleatoires (module randkit).
## v2.0 : kinds int, float, choix (poids optionnels), tirage sans remise,
## des, melange, bool, hex, gauss. graine optionnelle = determinisme.
## ascii pur, typage strict.

const HEXA: String = "0123456789abcdef"

func _options_de(args: Dictionary) -> Array:
	var opts: Variant = args.get("options", [])
	if opts is String:
		var parts: PackedStringArray = str(opts).split(",", false)
		var out: Array = []
		for p in parts:
			out.append(p)
		return out
	return opts

func _joindre(vals: Array) -> String:
	var txt: String = ""
	for v in vals:
		txt += str(v) + ", "
	return txt.substr(0, maxi(0, txt.length() - 2))

func run(args: Dictionary) -> Dictionary:
	var kind: String = str(args.get("kind", args.get("type", "int")))
	var n: int = clampi(int(args.get("n", 1)), 1, 256)
	var graine: int = int(args.get("seed", -1))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if graine >= 0:
		rng.seed = graine
	else:
		rng.randomize()
	var vals: Array = []
	match kind:
		"int":
			var mini: int = int(args.get("min", 0))
			var maxi: int = int(args.get("max", 100))
			if maxi < mini:
				return {"ok": false, "error": "max inferieur a min"}
			for _i in range(n):
				vals.append(rng.randi_range(mini, maxi))
		"float":
			var fmin: float = float(args.get("fmin", args.get("min", 0.0)))
			var fmax: float = float(args.get("fmax", args.get("max", 1.0)))
			if fmax < fmin:
				return {"ok": false, "error": "fmax inferieur a fmin"}
			var decimales: int = clampi(int(args.get("decimales", 4)), 0, 8)
			for _i in range(n):
				vals.append(snappedf(rng.randf_range(fmin, fmax), pow(0.1, decimales)))
		"choix":
			var opts: Array = _options_de(args)
			if (opts as Array).is_empty():
				return {"ok": false, "error": "argument options manquant"}
			var poids: Array = args.get("poids", [])
			var total: int = 0
			var cumuls: Array = []
			if not (poids as Array).is_empty() and poids.size() == opts.size():
				for p_v in poids:
					total += maxi(1, int(p_v))
					cumuls.append(total)
			for _i in range(n):
				if total > 0:
					var t: int = rng.randi_range(1, total)
					var idx: int = 0
					while idx < cumuls.size() - 1 and t > int(cumuls[idx]):
						idx += 1
					vals.append(str(opts[idx]))
				else:
					vals.append(str(opts[rng.randi_range(0, opts.size() - 1)]))
		"tirage":
			var opts2: Array = _options_de(args)
			if (opts2 as Array).is_empty():
				return {"ok": false, "error": "argument options manquant"}
			if n > opts2.size():
				return {"ok": false, "error": "tirage sans remise impossible : n > " + str(opts2.size())}
			var sac: Array = opts2.duplicate()
			for i in range(sac.size() - 1, 0, -1):
				var j: int = rng.randi_range(0, i)
				var tmp: Variant = sac[i]
				sac[i] = sac[j]
				sac[j] = tmp
			vals = sac.slice(0, n)
		"des":
			var faces: int = clampi(int(args.get("faces", 6)), 2, 1000)
			var somme: int = 0
			for _i in range(n):
				var tir: int = rng.randi_range(1, faces)
				vals.append(tir)
				somme += tir
			return {"ok": true, "valeurs": vals, "somme": somme, "resultat": _joindre(vals) + " (somme " + str(somme) + ")"}
		"melange":
			var opts3: Array = _options_de(args)
			if (opts3 as Array).is_empty():
				return {"ok": false, "error": "argument options manquant"}
			var sac2: Array = opts3.duplicate()
			for i2 in range(sac2.size() - 1, 0, -1):
				var j2: int = rng.randi_range(0, i2)
				var tmp2: Variant = sac2[i2]
				sac2[i2] = sac2[j2]
				sac2[j2] = tmp2
			vals = sac2
		"bool":
			for _i in range(n):
				vals.append("vrai" if rng.randf() < 0.5 else "faux")
		"hex":
			var longueur: int = clampi(int(args.get("longueur", 8)), 1, 128)
			for _i in range(n):
				var s: String = ""
				for _k in range(longueur):
					s += HEXA[rng.randi_range(0, 15)]
				vals.append(s)
		"gauss":
			var moyenne: float = float(args.get("moyenne", 0.0))
			var ecart: float = float(args.get("ecart", 1.0))
			if ecart < 0.0:
				return {"ok": false, "error": "ecart type negatif"}
			for _i in range(n):
				vals.append(snappedf(moyenne + rng.randfn(0.0, ecart), 0.0001))
		_:
			return {"ok": false, "error": "kind inconnu : " + kind + " (int, float, choix, tirage, des, melange, bool, hex, gauss)"}
	return {"ok": true, "valeurs": vals, "resultat": _joindre(vals)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var a1: Dictionary = run({"kind": "int", "min": 0, "max": 1000, "n": 10, "seed": 42})
	var a2: Dictionary = run({"kind": "int", "min": 0, "max": 1000, "n": 10, "seed": 42})
	if str(a1.get("resultat", "x")) != str(a2.get("resultat", "y")):
		echecs += 1
		notes.append("determinisme : meme graine, resultats differents")
	var dans_bornes: bool = true
	for v_v in a1.get("valeurs", []):
		var v: int = int(v_v)
		if v < 0 or v > 1000:
			dans_bornes = false
	if not dans_bornes:
		echecs += 1
		notes.append("bornes int : valeur hors intervalle")
	var t1: Dictionary = run({"kind": "tirage", "options": "a,b,c,d,e", "n": 4, "seed": 7})
	var uniques: Dictionary = {}
	for t_v in t1.get("valeurs", []):
		uniques[str(t_v)] = true
	if uniques.size() != 4:
		echecs += 1
		notes.append("tirage sans remise : doublons ou mauvais nombre")
	var e1: Dictionary = run({"kind": "int", "min": 10, "max": 5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("arguments invalides : min > max accepte")
	var e2: Dictionary = run({"kind": "tirage", "options": "a,b", "n": 5})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("arguments invalides : tirage n > taille accepte")
	var m1: Dictionary = run({"kind": "melange", "options": "a,b,c,d,e", "seed": 3})
	if (m1.get("valeurs", []) as Array).size() != 5:
		echecs += 1
		notes.append("melange : elements perdus")
	var h1: Dictionary = run({"kind": "hex", "longueur": 12, "n": 5, "seed": 1})
	var ok_hex: bool = true
	for s_v in h1.get("valeurs", []):
		var s: String = str(s_v)
		if s.length() != 12:
			ok_hex = false
		for ch in s:
			if not HEXA.contains(ch):
				ok_hex = false
	if not ok_hex:
		echecs += 1
		notes.append("hex : format ou charset invalide")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
