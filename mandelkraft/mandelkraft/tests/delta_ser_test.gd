extends RefCounted
## tests de DeltaSer : aller-retour, valeurs repetees, negatifs, vide,
## troncature, entete invalide, plafond.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/delta_ser.gd").replace("class_name DeltaSer\n", "")
	g.reload()
	return g.new()

func test_aller_retour() -> String:
	var d: RefCounted = _fresh()
	var valeurs: PackedInt64Array = PackedInt64Array([10, 14, 14, 9, 1000])
	var r: Dictionary = d.call("decode", d.call("encode", valeurs))
	if not bool(r.get("ok", false)):
		return "le decode devrait reussir : " + str(r)
	if (r.get("valeurs", null) as PackedInt64Array) != valeurs:
		return "le decode devrait restituer les valeurs : " + str(r)
	return ""

func test_valeurs_repetees() -> String:
	var d: RefCounted = _fresh()
	var valeurs: PackedInt64Array = PackedInt64Array([7, 7, 7, 7])
	var octets: PackedByteArray = d.call("encode", valeurs)
	for i: int in 3:
		if octets.decode_s64(4 + (i + 1) * 8) != 0:
			return "les valeurs repetees devraient encoder en XOR nul"
	return ""

func test_negatifs() -> String:
	var d: RefCounted = _fresh()
	var valeurs: PackedInt64Array = PackedInt64Array([-1, -5, 3])
	var r: Dictionary = d.call("decode", d.call("encode", valeurs))
	if (r.get("valeurs", null) as PackedInt64Array) != valeurs:
		return "les valeurs negatives devraient traverser l encodage : " + str(r)
	return ""

func test_vide() -> String:
	var d: RefCounted = _fresh()
	var r: Dictionary = d.call("decode", d.call("encode", PackedInt64Array()))
	if not bool(r.get("ok", false)) or (r.get("valeurs", null) as PackedInt64Array).size() != 0:
		return "un tableau vide devrait encoder et decoder : " + str(r)
	return ""

func test_tronque() -> String:
	var d: RefCounted = _fresh()
	var octets: PackedByteArray = d.call("encode", PackedInt64Array([1, 2, 3]))
	var coupe: PackedByteArray = octets.slice(0, octets.size() - 4)
	if bool(d.call("decode", coupe).get("ok", false)):
		return "des donnees tronquees devraient etre refusees"
	return ""

func test_entete_invalide() -> String:
	var d: RefCounted = _fresh()
	if bool(d.call("decode", PackedByteArray()).get("ok", false)):
		return "un flux vide devrait etre refuse (entete absent)"
	var faux: PackedByteArray = PackedByteArray()
	faux.resize(12)
	faux.encode_s32(0, 999999)
	if bool(d.call("decode", faux).get("ok", false)):
		return "un nombre d elements invalide devrait etre refuse"
	return ""

func test_plafond() -> String:
	var d: RefCounted = _fresh()
	var trop: PackedInt64Array = PackedInt64Array()
	trop.resize(4097)
	if (d.call("encode", trop) as PackedByteArray).size() != 0:
		return "un encodage de 4097 elements devrait renvoyer vide (max 4096)"
	return ""

