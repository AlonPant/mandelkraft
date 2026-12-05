extends RefCounted
## url_encode : percent-encoding UTF-8 (module urlkit).
## v1.0 : modes encode (octets non [A-Za-z0-9-_.~] -> %XX) et decode
## (%XX -> octets, '+' -> espace optionnel). ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	var mode: String = str(args.get("mode", "encode"))
	match mode:
		"encode":
			return {"ok": true, "texte": _encode(texte), "resultat": _encode(texte)}
		"decode":
			var plus_espace: bool = bool(args.get("plus_espace", true))
			return {"ok": true, "texte": _decode(texte, plus_espace), "resultat": _decode(texte, plus_espace)}
		_:
			return {"ok": false, "error": "mode inconnu : " + mode + " (encode, decode)"}

func _encode(texte: String) -> String:
	var octets: PackedByteArray = texte.to_utf8_buffer()
	var res: String = ""
	for b in octets:
		var o: int = int(b)
		if (o >= 65 and o <= 90) or (o >= 97 and o <= 122) or (o >= 48 and o <= 57) or o == 45 or o == 95 or o == 46 or o == 126:
			res += String.chr(o)
		else:
			res += "%" + "%02X" % o
	return res

func _decode(texte: String, plus_espace: bool) -> String:
	var t: String = texte.replace("+", " ") if plus_espace else texte
	var octets: PackedByteArray = PackedByteArray()
	var i: int = 0
	while i < t.length():
		var c: String = t[i]
		if c == "%" and i + 2 < t.length():
			var hexa: String = t.substr(i + 1, 2)
			if hexa.is_valid_hex_number():
				octets.append(hexa.hex_to_int())
				i += 3
				continue
		octets.append(c.to_utf8_buffer()[0] if c.to_utf8_buffer().size() == 1 else 63)
		i += 1
	return octets.get_string_from_utf8()

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var e: String = _encode("a b/c~d")
	if e != "a%20b%2Fc~d":
		echecs += 1
		notes.append("encode : " + e)
	var d: String = _decode("a%20b%2Bc", true)
	if d != "a b+c":
		echecs += 1
		notes.append("decode : " + d)
	var r: Dictionary = run({"texte": "x", "mode": "erreur"})
	if bool(r.get("ok", true)):
		echecs += 1
		notes.append("mode inconnu accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
