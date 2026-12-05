extends RefCounted
## uuid_gen : identifiants uniques (module uuidkit).
## v2.0 : formats v4, v7, ulid, court. ascii pur, typage strict.

const ALPHABET32: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const ALPHABET64: String = "-_0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

func run(args: Dictionary) -> Dictionary:
	var format: String = str(args.get("format", "v4"))
	var n: int = clampi(int(args.get("n", 1)), 1, 256)
	var maj: bool = str(args.get("casse", "min")).to_lower().begins_with("maj")
	var crypto: Crypto = Crypto.new()
	var ids: PackedStringArray = PackedStringArray()
	for _i in range(n):
		match format:
			"v4":
				ids.append(_v4(crypto, maj))
			"v7":
				ids.append(_v7(crypto, maj))
			"ulid":
				ids.append(_ulid(crypto))
			"court":
				ids.append(_court(crypto, int(args.get("longueur", 21))))
			_:
				return {"ok": false, "error": "format inconnu : " + format + " (v4, v7, ulid, court)"}
	return {"ok": true, "uuids": ids, "resultat": "\n".join(ids)}

func _v4(crypto: Crypto, maj: bool) -> String:
	var octets: PackedByteArray = crypto.generate_random_bytes(16)
	octets[6] = (octets[6] & 0x0F) | 0x40
	octets[8] = (octets[8] & 0x3F) | 0x80
	return _formate(octets, maj)

func _v7(crypto: Crypto, maj: bool) -> String:
	var octets: PackedByteArray = crypto.generate_random_bytes(16)
	var ms: int = int(Time.get_unix_time_from_system() * 1000.0)
	for k in range(6):
		octets[5 - k] = (ms >> (8 * k)) & 0xFF
	octets[6] = (octets[6] & 0x0F) | 0x70
	octets[8] = (octets[8] & 0x3F) | 0x80
	return _formate(octets, maj)

func _formate(octets: PackedByteArray, maj: bool) -> String:
	var hexs: String = octets.hex_encode()
	var u: String = "%s-%s-%s-%s-%s" % [hexs.substr(0, 8), hexs.substr(8, 4), hexs.substr(12, 4), hexs.substr(16, 4), hexs.substr(20, 12)]
	if maj:
		return u.to_upper()
	return u

func _ulid(crypto: Crypto) -> String:
	var ms: int = int(Time.get_unix_time_from_system() * 1000.0)
	var reste: int = ms
	var temps: String = ""
	for _k in range(10):
		temps = ALPHABET32[reste % 32] + temps
		reste = int(reste / 32)
	var hasard: String = ""
	for o in crypto.generate_random_bytes(10):
		hasard += ALPHABET32[int(o) % 32]
	return temps + hasard

func _court(crypto: Crypto, longueur: int) -> String:
	var l: int = clampi(longueur, 8, 64)
	var s: String = ""
	for _k in range(l):
		s += ALPHABET64[crypto.generate_random_bytes(1)[0] % 64]
	return s

func _est_uuid(u: String, version: String) -> bool:
	if u.length() != 36:
		return false
	if u[8] != "-" or u[13] != "-" or u[18] != "-" or u[23] != "-":
		return false
	if u[14] != version:
		return false
	if version == "4":
		return "89ab".contains(u[19])
	return true

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var v4_res: Dictionary = run({"format": "v4", "n": 1})
	var u4: String = str((v4_res.get("uuids", []) as Array)[0]) if not (v4_res.get("uuids", []) as Array).is_empty() else ""
	if not _est_uuid(u4, "4"):
		echecs += 1
		notes.append("v4 : format invalide")
	var v7_res: Dictionary = run({"format": "v7", "n": 1})
	var u7: String = str((v7_res.get("uuids", []) as Array)[0]) if not (v7_res.get("uuids", []) as Array).is_empty() else ""
	if not _est_uuid(u7, "7"):
		echecs += 1
		notes.append("v7 : format invalide")
	var ul_res: Dictionary = run({"format": "ulid", "n": 1})
	var ul: String = str((ul_res.get("uuids", []) as Array)[0]) if not (ul_res.get("uuids", []) as Array).is_empty() else ""
	if ul.length() != 26:
		echecs += 1
		notes.append("ulid : longueur != 26")
	else:
		for ch in ul:
			if not ALPHABET32.contains(ch):
				echecs += 1
				notes.append("ulid : caractere hors alphabet Crockford")
				break
	var co_res: Dictionary = run({"format": "court", "n": 1, "longueur": 16})
	var co: String = str((co_res.get("uuids", []) as Array)[0]) if not (co_res.get("uuids", []) as Array).is_empty() else ""
	if co.length() != 16:
		echecs += 1
		notes.append("court : longueur non respectee")
	var lot: Dictionary = run({"format": "v4", "n": 50})
	var uniques: Dictionary = {}
	for id_v in lot.get("uuids", []):
		uniques[str(id_v)] = true
	if uniques.size() != 50:
		echecs += 1
		notes.append("v4 : collision dans un lot de 50")
	var maj_res: Dictionary = run({"format": "v4", "n": 1, "casse": "maj"})
	var um: String = str((maj_res.get("uuids", []) as Array)[0]) if not (maj_res.get("uuids", []) as Array).is_empty() else ""
	if um != um.to_upper():
		echecs += 1
		notes.append("casse maj non respectee")
	var mauvais: Dictionary = run({"format": "inconnu"})
	if bool(mauvais.get("ok", true)):
		echecs += 1
		notes.append("format inconnu accepte")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
