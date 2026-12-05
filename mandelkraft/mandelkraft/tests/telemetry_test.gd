extends RefCounted
## tests de TelemTelemetry : declaration, bouclage du tampon circulaire,
## compteurs, metrique inconnue, plafond, instantane, vidage atomique.

const TMP: String = "user://tmp_telemetry_test/"

func _clean() -> void:
	DirAccess.remove_absolute(TMP + "telemetry.json")
	DirAccess.remove_absolute(TMP)

func _init() -> void:
	_clean()

func test_declare_et_record() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	if not bool(t.call("declare", "fps")):
		return "la declaration devrait reussir"
	if not bool(t.call("record", "fps", 60.0)):
		return "l enregistrement devrait reussir"
	if float(t.call("last", "fps")) != 60.0:
		return "dernier echantillon attendu 60.0"
	if int(t.call("count", "fps")) != 1:
		return "un echantillon attendu"
	return ""

func test_anneau() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	t.call("declare", "m")
	var i: int = 0
	while i < 266:
		t.call("record", "m", float(i))
		i += 1
	if int(t.call("count", "m")) != 256:
		return "le tampon devrait etre sature a 256 echantillons"
	if float(t.call("last", "m")) != 265.0:
		return "dernier echantillon attendu 265.0"
	var moyenne: float = float(t.call("mean", "m"))
	if moyenne < 137.0 or moyenne > 138.0:
		return "moyenne des 256 derniers (10 a 265) attendue 137.5 : " + String.num(moyenne, 2)
	var moyenne10: float = float(t.call("mean", "m", 10))
	if moyenne10 < 260.0 or moyenne10 > 261.0:
		return "moyenne de la fenetre 10 (256 a 265) attendue 260.5 : " + String.num(moyenne10, 2)
	return ""

func test_compteur() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	if int(t.call("counter", "erreurs")) != 1:
		return "premier increment attendu 1"
	if int(t.call("counter", "erreurs", 4)) != 5:
		return "increment de 4 attendu, total 5"
	if int(t.call("counter_value", "erreurs")) != 5:
		return "valeur de compteur attendue 5"
	return ""

func test_metrique_inconnue() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	if bool(t.call("record", "absente_xyz", 1.0)):
		return "l enregistrement d une metrique inconnue devrait echouer"
	if float(t.call("last", "absente_xyz")) != 0.0:
		return "dernier attendu 0.0 pour une metrique inconnue"
	if float(t.call("mean", "absente_xyz")) != 0.0:
		return "moyenne attendue 0.0 pour une metrique inconnue"
	if int(t.call("reset", "absente_xyz")) != 0:
		return "le reset d une metrique inconnue devrait echouer"
	return ""

func test_plafond() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	var i: int = 0
	while i < 16:
		if not bool(t.call("declare", "metrique_" + str(i))):
			return "la declaration " + str(i) + " devrait reussir"
		i += 1
	if bool(t.call("declare", "metrique_16")):
		return "la 17e metrique devrait etre refusee (plafond 16)"
	return ""

func test_instantane() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	t.call("declare", "fps")
	t.call("record", "fps", 60.0)
	t.call("counter", "sauvegardes", 2)
	var snap: Dictionary = t.call("snapshot")
	if not snap.has("fps"):
		return "fps attendu dans l instantane"
	if not snap.has("sauvegardes"):
		return "sauvegardes attendu dans l instantane"
	var e: Dictionary = snap["fps"]
	if int(e.get("echantillons", 0)) != 1:
		return "un echantillon attendu pour fps"
	return ""

func test_dump() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	t.call("declare", "fps")
	t.call("record", "fps", 60.0)
	var r1: Dictionary = t.call("dump", "res://interdit.json")
	if bool(r1.get("ok", true)):
		return "un vidage hors user:// devrait etre refuse"
	DirAccess.make_dir_recursive_absolute(TMP)
	var r2: Dictionary = t.call("dump", TMP + "telemetry.json")
	if not bool(r2.get("ok", false)):
		return "vidage attendu ok : " + str(r2.get("error", ""))
	var f: FileAccess = FileAccess.open(TMP + "telemetry.json", FileAccess.READ)
	if f == null:
		return "le fichier vide devrait exister"
	var parse: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parse) != TYPE_DICTIONARY:
		return "le vidage devrait etre un json valide"
	if not (parse as Dictionary).has("fps"):
		return "fps attendu dans le vidage"
	return ""
