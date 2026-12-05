extends RefCounted
## humanize : mise en forme lisible de tailles, durees et nombres
## (module unitconvkit). v3.0 : actions taille (o, Kio, Mio, Gio),
## duree (ms, s, min, h, j) et nombre (k, M, Md). ascii pur, typage strict.

func _taille(octets: float) -> Dictionary:
	var unites: Array = ["o", "Kio", "Mio", "Gio", "Tio"]
	var v: float = octets
	var i: int = 0
	while v >= 1024.0 and i < unites.size() - 1:
		v /= 1024.0
		i += 1
	return {"valeur": v, "unite": str(unites[i])}

func _duree(ms: float) -> Dictionary:
	if ms < 1000.0:
		return {"valeur": ms, "unite": "ms"}
	if ms < 60000.0:
		return {"valeur": ms / 1000.0, "unite": "s"}
	if ms < 3600000.0:
		return {"valeur": ms / 60000.0, "unite": "min"}
	if ms < 86400000.0:
		return {"valeur": ms / 3600000.0, "unite": "h"}
	return {"valeur": ms / 86400000.0, "unite": "j"}

func _nombre(n: float) -> Dictionary:
	var v_abs: float = absf(n)
	if v_abs >= 1e9:
		return {"valeur": n / 1e9, "unite": "Md"}
	if v_abs >= 1e6:
		return {"valeur": n / 1e6, "unite": "M"}
	if v_abs >= 1e3:
		return {"valeur": n / 1e3, "unite": "k"}
	return {"valeur": n, "unite": ""}

func _formater(valeur: float) -> String:
	if absf(valeur - roundf(valeur)) < 1e-9 and absf(valeur) < 1e15:
		return str(int(round(valeur)))
	return "%.1f" % valeur

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "taille"))
	match action:
		"taille":
			var octets: float = float(args.get("octets", args.get("valeur", 0.0)))
			if octets < 0.0:
				return {"ok": false, "error": "octets negatif"}
			var t: Dictionary = _taille(octets)
			var txt: String = _formater(float(t["valeur"])) + " " + str(t["unite"])
			return {"ok": true, "texte": txt, "resultat": txt}
		"duree":
			var ms: float = float(args.get("ms", args.get("valeur", 0.0)))
			if ms < 0.0:
				return {"ok": false, "error": "duree negative"}
			var d: Dictionary = _duree(ms)
			var txt_d: String = _formater(float(d["valeur"])) + " " + str(d["unite"])
			return {"ok": true, "texte": txt_d, "resultat": txt_d}
		"nombre":
			var n: float = float(args.get("n", args.get("valeur", 0.0)))
			var nb: Dictionary = _nombre(n)
			var txt_n: String = _formater(float(nb["valeur"]))
			if str(nb["unite"]) != "":
				txt_n += " " + str(nb["unite"])
			return {"ok": true, "texte": txt_n, "resultat": txt_n}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (taille, duree, nombre)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"action": "taille", "octets": 2048})
	if str(t1.get("texte", "")) != "2 Kio":
		echecs += 1
		notes.append("taille 2048 != 2 Kio")
	var t2: Dictionary = run({"action": "taille", "octets": 1048576})
	if str(t2.get("texte", "")) != "1 Mio":
		echecs += 1
		notes.append("taille 1048576 != 1 Mio")
	var t3: Dictionary = run({"action": "duree", "ms": 90000})
	if str(t3.get("texte", "")) != "1.5 min":
		echecs += 1
		notes.append("duree 90000 ms != 1.5 min")
	var t4: Dictionary = run({"action": "duree", "ms": 500})
	if str(t4.get("texte", "")) != "500 ms":
		echecs += 1
		notes.append("duree 500 ms incorrecte")
	var t5: Dictionary = run({"action": "nombre", "n": 2500})
	if str(t5.get("texte", "")) != "2.5 k":
		echecs += 1
		notes.append("nombre 2500 != 2.5 k")
	var t6: Dictionary = run({"action": "nombre", "n": 42})
	if str(t6.get("texte", "")) != "42":
		echecs += 1
		notes.append("nombre 42 incorrecte")
	var e1: Dictionary = run({"action": "taille", "octets": -5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("octets negatif accepte")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
