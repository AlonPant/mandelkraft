extends RefCounted
## id_codec : decode et compare les identifiants du module uuidkit.
## v3.0 : actions valide (uuid v4 / v7 / ulid), horodatage (uuid v7 : 12
## premiers chiffres hex ; ulid : 10 premiers caracteres Crockford base32)
## et ordre (quel identifiant est anterieur). ascii pur, typage strict.

const ALPHABET32: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"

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

func _est_ulid(u: String) -> bool:
	if u.length() != 26:
		return false
	var haut: String = u.to_upper()
	for k in range(26):
		if not ALPHABET32.contains(haut[k]):
			return false
	return true

func _horodatage_ms(u: String) -> int:
	if _est_uuid(u, "7"):
		return int(u.substr(0, 12).hex_to_int())
	if _est_ulid(u):
		var haut2: String = u.to_upper()
		var ms: int = 0
		for k in range(10):
			ms = ms * 32 + ALPHABET32.find(haut2[k])
		return ms
	return -1

func _date_iso(ms: int) -> String:
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(int(ms / 1000))
	return "%04d-%02d-%02d %02d:%02d:%02d UTC" % [int(d["year"]), int(d["month"]), int(d["day"]), int(d["hour"]), int(d["minute"]), int(d["second"])]

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "valide"))
	var id_a: String = str(args.get("id", "")).strip_edges()
	match action:
		"valide":
			if id_a == "":
				return {"ok": false, "error": "argument id manquant"}
			if _est_uuid(id_a, "4"):
				return {"ok": true, "type": "uuid_v4", "resultat": "uuid v4 valide"}
			if _est_uuid(id_a, "7"):
				return {"ok": true, "type": "uuid_v7", "resultat": "uuid v7 valide"}
			if _est_ulid(id_a):
				return {"ok": true, "type": "ulid", "resultat": "ulid valide"}
			return {"ok": false, "error": "identifiant non reconnu (uuid v4, v7 ou ulid attendu) : " + id_a}
		"horodatage":
			var ms: int = _horodatage_ms(id_a)
			if ms < 0:
				return {"ok": false, "error": "cet identifiant ne porte pas d horodatage (uuid v7 ou ulid attendu)"}
			var date: String = _date_iso(ms)
			return {"ok": true, "ms": ms, "date": date, "resultat": date}
		"ordre":
			var id_b: String = str(args.get("autre", args.get("b", ""))).strip_edges()
			var ms_a: int = _horodatage_ms(id_a)
			var ms_b: int = _horodatage_ms(id_b)
			if ms_a < 0 or ms_b < 0:
				return {"ok": false, "error": "ordre : deux identifiants horodates requis (uuid v7 ou ulid)"}
			if ms_a < ms_b:
				return {"ok": true, "ordre": [id_a, id_b], "resultat": id_a + " est anterieur a " + id_b}
			if ms_a > ms_b:
				return {"ok": true, "ordre": [id_b, id_a], "resultat": id_b + " est anterieur a " + id_a}
			return {"ok": true, "ordre": [id_a, id_b], "resultat": "memes horodatages, ordre arbitraire"}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (valide, horodatage, ordre)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "valide", "id": "123e4567-e89b-42d3-a456-426614174000"})
	if not bool(r1.get("ok", false)) or str(r1.get("type", "")) != "uuid_v4":
		echecs += 1
		notes.append("valide : uuid v4 bien forme refuse")
	var v7: String = "018f3c2e-7a1b-7abc-9abc-123456789abc"
	var r2: Dictionary = run({"action": "horodatage", "id": v7})
	if not bool(r2.get("ok", false)) or int(r2.get("ms", -1)) != int("018f3c2e7a1b".hex_to_int()):
		echecs += 1
		notes.append("horodatage : ms du uuid v7 incorrects")
	var ulid: String = "01ARZ3NDEKTSV4RRFFQ69G5FAV"
	var r3: Dictionary = run({"action": "horodatage", "id": ulid})
	if not bool(r3.get("ok", false)) or str(r3.get("date", "")).length() != 20:
		echecs += 1
		notes.append("horodatage : date ulid absente ou mal formatee")
	var r4: Dictionary = run({"action": "horodatage", "id": "123e4567-e89b-42d3-a456-426614174000"})
	if bool(r4.get("ok", true)):
		echecs += 1
		notes.append("horodatage : uuid v4 (sans horodatage) accepte")
	var r5: Dictionary = run({"action": "ordre", "id": "017fffff-ffff-7abc-9abc-123456789abc", "autre": v7})
	if not bool(r5.get("ok", false)) or not str(r5.get("resultat", "")).begins_with("017fffff"):
		echecs += 1
		notes.append("ordre : anterieur mal identifie")
	var r6: Dictionary = run({"action": "valide", "id": "pas-un-id"})
	if bool(r6.get("ok", true)):
		echecs += 1
		notes.append("valide : identifiant invalide accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
