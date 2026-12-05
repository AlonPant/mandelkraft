extends RefCounted

## tests du HealthKit : structure du rapport, verdict, instantane +
## historique, rotation, purge, rapport lisible, valeurs reelles.
## fichier d historique dedie, purge a chaque test.

const TMP_HIST: String = "user://tmp_healthkit_test_historique.json"

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/core/health_kit.gd").new()
	k.set("history_path", TMP_HIST)
	k.call("clear")
	return k

func _purge() -> void:
	if FileAccess.file_exists(TMP_HIST):
		DirAccess.remove_absolute(TMP_HIST)

func test_structure() -> String:
	var k: RefCounted = _make_kit()
	var check: Dictionary = k.call("health_check")
	var cles: Array = ["ram_mo", "fps", "pid", "uptime_s", "objets", "noeuds", "orphelins", "ollama"]
	var i: int = 0
	while i < cles.size():
		if not check.has(cles[i]):
			return "l instantane devrait contenir la cle " + str(cles[i])
		i += 1
	if int(check.get("pid", 0)) <= 0:
		return "le pid du processus devrait etre positif"
	if str(check.get("ollama", "")) == "":
		return "l etat du client ollama devrait etre renseigne"
	k.call("clear")
	return ""

func test_verdict() -> String:
	var k: RefCounted = _make_kit()
	if str(k.call("verdict", {"ram_mo": 4096, "orphelins": 0})) != "OK":
		return "4 Go libres sans orphelin devrait etre OK"
	if not str(k.call("verdict", {"ram_mo": 512, "orphelins": 0})).contains("ALERTE"):
		return "512 Mo libres devrait declencher une alerte"
	if not str(k.call("verdict", {"ram_mo": 4096, "orphelins": 2})).contains("orphelin"):
		return "des noeuds orphelins devraient declencher une alerte"
	if str(k.call("verdict", {})) == "":
		return "un instantane vide devrait rendre un verdict non vide"
	k.call("clear")
	return ""

func test_snapshot_et_history() -> String:
	var k: RefCounted = _make_kit()
	k.call("save_snapshot")
	k.call("save_snapshot")
	var hist: Array = k.call("history")
	if hist.size() != 2:
		return "l historique devrait contenir 2 instantanes"
	var e: Dictionary = hist[0]
	if str(e.get("date", "")) == "":
		return "chaque instantane devrait etre horodate"
	if str(e.get("verdict", "")) == "":
		return "chaque instantane devrait porter un verdict"
	if not FileAccess.file_exists(TMP_HIST):
		return "l historique devrait etre persiste sur disque"
	k.call("clear")
	return ""

func test_rotation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 23:
		k.call("save_snapshot")
		i += 1
	var hist: Array = k.call("history")
	if hist.size() != 20:
		return "l historique circulaire devrait plafonner a 20, obtenu : " + str(hist.size())
	k.call("clear")
	return ""

func test_purge() -> String:
	var k: RefCounted = _make_kit()
	k.call("save_snapshot")
	if not bool(k.call("clear")):
		return "la purge d un historique existant devrait reussir"
	if bool(k.call("clear")):
		return "la purge d un historique deja vide devrait echouer"
	if (k.call("history") as Array).size() != 0:
		return "l historique devrait etre vide apres purge"
	_purge()
	return ""

func test_rapport_lisible() -> String:
	var k: RefCounted = _make_kit()
	var rep: String = str(k.call("report"))
	if not rep.contains("ram"):
		return "le rapport devrait mentionner la ram"
	if not rep.contains("verdict"):
		return "le rapport devrait se terminer par un verdict"
	if not rep.contains("OK") and not rep.contains("ALERTE"):
		return "le verdict devrait etre OK ou ALERTE"
	k.call("clear")
	return ""

func test_valeurs_reelles() -> String:
	var k: RefCounted = _make_kit()
	var check: Dictionary = k.call("health_check")
	if int(check.get("ram_mo", -1)) < 0:
		return "la ram disponible devrait etre positive ou nulle"
	if int(check.get("uptime_s", -1)) < 0:
		return "le temps de marche devrait etre positif ou nul"
	k.call("clear")
	return ""
