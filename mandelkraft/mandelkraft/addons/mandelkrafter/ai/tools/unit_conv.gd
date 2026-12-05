extends RefCounted
## unit_conv : conversions d unites (module unitconvkit).
## v2.0 : familles longueur, masse, temperature, volume, donnees.
## action convertir (valeur, de, vers) et lister. ascii pur, typage strict.

const FAMILLES: Dictionary = {
	"longueur": {"mm": 0.001, "cm": 0.01, "m": 1.0, "km": 1000.0, "in": 0.0254, "ft": 0.3048, "mi": 1609.344},
	"masse": {"mg": 0.000001, "g": 0.001, "kg": 1.0, "t": 1000.0, "lb": 0.45359237, "oz": 0.028349523125},
	"volume": {"ml": 0.001, "cl": 0.01, "l": 1.0, "m3": 1000.0, "gal": 3.785411784},
	"donnees": {"o": 1.0, "kio": 1024.0, "mio": 1048576.0, "gio": 1073741824.0, "ko": 1000.0, "mo": 1000000.0, "go": 1000000000.0}
}

func _trouver_famille(u: String) -> String:
	var u_n: String = u.strip_edges().to_lower()
	for f_v in FAMILLES.keys():
		var table: Dictionary = FAMILLES[str(f_v)]
		if table.has(u_n):
			return str(f_v)
	return ""

func _convertir_lineaire(valeur: float, de: String, vers: String, table: Dictionary) -> float:
	return valeur * float(table[de.to_lower()]) / float(table[vers.to_lower()])

func _convertir_temperature(valeur: float, de: String, vers: String) -> float:
	var d: String = de.to_lower()
	var v: String = vers.to_lower()
	var c: float = valeur
	if d == "f":
		c = (valeur - 32.0) * 5.0 / 9.0
	elif d == "k":
		c = valeur - 273.15
	if v == "c":
		return c
	if v == "f":
		return c * 9.0 / 5.0 + 32.0
	if v == "k":
		return c + 273.15
	return NAN

func _formater(valeur: float) -> String:
	if is_equal_approx(valeur, roundf(valeur)) and absf(valeur) < 1e15:
		return str(int(round(valeur)))
	return "%.4f" % valeur

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "convertir"))
	match action:
		"lister":
			var lignes: PackedStringArray = PackedStringArray()
			for f_v in FAMILLES.keys():
				var table: Dictionary = FAMILLES[str(f_v)]
				var unites: PackedStringArray = PackedStringArray()
				for u_v in table.keys():
					unites.append(str(u_v))
				lignes.append(str(f_v) + " : " + ", ".join(unites))
			lignes.append("temperature : c, f, k")
			return {"ok": true, "familles": FAMILLES.keys(), "resultat": "\n".join(lignes)}
		"convertir":
			var de: String = str(args.get("de", ""))
			var vers: String = str(args.get("vers", ""))
			if de == "" or vers == "":
				return {"ok": false, "error": "arguments de / vers manquants"}
			var valeur: float = float(args.get("valeur", 0.0))
			var f_de: String = _trouver_famille(de)
			var f_vers: String = _trouver_famille(vers)
			if de.to_lower() in ["c", "f", "k"] or vers.to_lower() in ["c", "f", "k"]:
				if not (de.to_lower() in ["c", "f", "k"] and vers.to_lower() in ["c", "f", "k"]):
					return {"ok": false, "error": "temperature melangee a une autre famille"}
				var res_t: float = _convertir_temperature(valeur, de, vers)
				if is_nan(res_t):
					return {"ok": false, "error": "unite temperature inconnue : " + vers}
				return {"ok": true, "valeur": res_t, "resultat": _formater(valeur) + " " + de + " = " + _formater(res_t) + " " + vers}
			if f_de == "" or f_vers == "":
				return {"ok": false, "error": "unite inconnue : " + (de if f_de == "" else vers) + " (action lister pour la liste)"}
			if f_de != f_vers:
				return {"ok": false, "error": "familles differentes : " + f_de + " vs " + f_vers}
			var res: float = _convertir_lineaire(valeur, de, vers, FAMILLES[f_de])
			return {"ok": true, "valeur": res, "resultat": _formater(valeur) + " " + de + " = " + _formater(res) + " " + vers}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (convertir, lister)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"valeur": 1.0, "de": "km", "vers": "m"})
	if absf(float(t1.get("valeur", 0.0)) - 1000.0) > 1e-6:
		echecs += 1
		notes.append("1 km != 1000 m")
	var t2: Dictionary = run({"valeur": 100.0, "de": "c", "vers": "f"})
	if absf(float(t2.get("valeur", 0.0)) - 212.0) > 1e-6:
		echecs += 1
		notes.append("100 c != 212 f")
	var t3: Dictionary = run({"valeur": 0.0, "de": "c", "vers": "k"})
	if absf(float(t3.get("valeur", 0.0)) - 273.15) > 1e-6:
		echecs += 1
		notes.append("0 c != 273.15 k")
	var t4: Dictionary = run({"valeur": 1.0, "de": "kio", "vers": "o"})
	if absf(float(t4.get("valeur", 0.0)) - 1024.0) > 1e-6:
		echecs += 1
		notes.append("1 kio != 1024 o")
	var t5: Dictionary = run({"valeur": 1.0, "de": "kg", "vers": "lb"})
	if absf(float(t5.get("valeur", 0.0)) - 2.20462262) > 1e-4:
		echecs += 1
		notes.append("1 kg != 2.2046 lb")
	var e1: Dictionary = run({"valeur": 1.0, "de": "km", "vers": "kg"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("familles differentes acceptees")
	var l1: Dictionary = run({"action": "lister"})
	if not bool(l1.get("ok", false)) or str(l1.get("resultat", "")) == "":
		echecs += 1
		notes.append("lister : resultat vide")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
