class_name MemReplay
extends RefCounted
# Mandelkraft v6.0 - kit 705/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const ETAPES_MAX: int = 256
const ETAT_MAX: int = 128
const CHEMIN_ETAT: String = "user://mandelkraft/mem_replay_etat.json"
const OUTILS: Array = [{"nom": "memreplay_ops", "genre": "process"}]
var _etapes: Array = []
func enregistre(t: int, etat: String) -> bool:
	var texte: String = etat.strip_edges()
	if texte.is_empty() or texte.length() > ETAT_MAX: return false
	if _etapes.size() >= ETAPES_MAX: return false
	if t < 0: return false
	var horodatage: int = t
	if _etapes.size() > 0 and t < int(_etapes[_etapes.size() - 1]["t"]): horodatage = int(_etapes[_etapes.size() - 1]["t"])
	_etapes.append({"t": horodatage, "etat": texte})
	emit_signal("change", "enregistre", str(_etapes.size()))
	return true
func coherence() -> bool:
	for i in range(1, _etapes.size()):
		if int(_etapes[i]["t"]) < int(_etapes[i - 1]["t"]): return false
	return true
func rejoue() -> Dictionary:
	if _etapes.is_empty(): return {"ok": false, "etapes": 0, "coherent": false, "duree_ms": 0, "error": "aucune etape"}
	var duree: int = 0
	if _etapes.size() > 1: duree = int(_etapes[_etapes.size() - 1]["t"]) - int(_etapes[0]["t"])
	return {"ok": true, "etapes": _etapes.size(), "coherent": coherence(), "duree_ms": duree, "error": ""}
func etape(i: int):
	if i < 0 or i >= _etapes.size(): return null
	return (_etapes[i] as Dictionary).duplicate(true)
func vide() -> int:
	var n: int = _etapes.size()
	_etapes = []
	emit_signal("change", "vide", str(n))
	return n
func rapport() -> Dictionary:
	var duree: int = 0
	if _etapes.size() > 1: duree = int(_etapes[_etapes.size() - 1]["t"]) - int(_etapes[0]["t"])
	return {"etapes": _etapes.size(), "plafond": ETAPES_MAX, "coherent": coherence(), "duree_ms": duree}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "etapes": _etapes}
	var fichier = FileAccess.open(chemin_tmp, FileAccess.WRITE)
	if fichier == null: return false
	fichier.store_string(JSON.stringify(donnees))
	fichier.close()
	DirAccess.remove_absolute(CHEMIN_ETAT)
	var erreur = DirAccess.rename_absolute(chemin_tmp, CHEMIN_ETAT)
	return erreur == OK
func charge_etat() -> int:
	var fichier = FileAccess.open(CHEMIN_ETAT, FileAccess.READ)
	if fichier == null: return 0
	var texte_etat: String = fichier.get_as_text()
	fichier.close()
	var donnees = JSON.parse_string(texte_etat)
	if not (donnees is Dictionary) or not donnees.has("etapes"): return 0
	var etat: Array = donnees["etapes"]
	if etat.size() > ETAPES_MAX: return 0
	for e in etat:
		if not (e is Dictionary) or not e.has("t") or not e.has("etat"): return 0
	_etapes = etat
	return _etapes.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memreplay_ops", "genre": "process", "usage": "outil memreplay_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["enregistre", "coherence", "rejoue", "etape", "vide", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memreplay_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "enregistre":
		var fait: bool = enregistre(int(args.get("t", 0)), String(args.get("etat", "")))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "rejoue":
		var rapport_rejoue: Dictionary = rejoue()
		return {"ok": bool(rapport_rejoue["ok"]), "resultat": rapport_rejoue, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"coherence": coherence, "rejoue": rejoue, "vide": vide, "rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "enregistre": return enregistre(int(args.get("t", 0)), String(args.get("etat", "")))
	if action == "etape": return etape(int(args.get("i", -1)))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memreplay_ops":
			return memreplay_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_enregistre", "test_coherence", "test_rejoue", "test_etape", "test_plafonds", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_enregistre() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.enregistre(100, "debut") and not frache.enregistre(150, "  ") and not frache.enregistre(200, "x".repeat(ETAT_MAX + 1)) and not frache.enregistre(-1, "negatif")
	ok = ok and frache.enregistre(50, "retour") and int(frache.etape(1)["t"]) == 100
	ok = ok and frache.enregistre(200, " fin ") and String(frache.etape(2)["etat"]) == "fin"
	return ok and int(frache.rapport()["etapes"]) == 3
func test_coherence() -> bool:
	var frache = get_script().new()
	frache.enregistre(10, "a")
	frache.enregistre(20, "b")
	var ok: bool = frache.coherence() and bool(frache.rejoue()["coherent"])
	ok = ok and frache.enregistre(15, "c") and frache.coherence()
	frache._etapes.append({"t": 5, "etat": "casse"})
	ok = ok and not frache.coherence() and not bool(frache.rejoue()["coherent"])
	return ok and frache.vide() == 4 and frache.coherence() and frache.rejoue().has("error")
func test_rejoue() -> bool:
	var frache = get_script().new()
	var vide_r = frache.rejoue()
	var ok: bool = (vide_r is Dictionary) and not bool(vide_r["ok"]) and String(vide_r["error"]) == "aucune etape"
	frache.enregistre(1000, "etape un")
	frache.enregistre(3500, "etape deux")
	var r: Dictionary = frache.rejoue()
	ok = ok and bool(r["ok"]) and int(r["etapes"]) == 2 and bool(r["coherent"]) and int(r["duree_ms"]) == 2500
	return ok and int(frache.etape(0)["t"]) == 1000 and frache.etape(5) == null and frache.etape(-1) == null
func test_etape() -> bool:
	var frache = get_script().new()
	frache.enregistre(5, "unique")
	var e = frache.etape(0)
	var ok: bool = (e is Dictionary) and int(e["t"]) == 5 and String(e["etat"]) == "unique"
	ok = ok and frache.etape(1) == null and frache.etape(-2) == null
	e["etat"] = "modifie"
	return ok and String(frache.etape(0)["etat"]) == "unique"
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(ETAPES_MAX):
		if not frache.enregistre(i, "e" + str(i)):
			return false
	var ok: bool = int(frache.rapport()["etapes"]) == ETAPES_MAX and not frache.enregistre(ETAPES_MAX + 10, "trop")
	ok = ok and int(frache.etape(ETAPES_MAX - 1)["t"]) == ETAPES_MAX - 1
	return ok and frache.vide() == ETAPES_MAX and int(frache.rapport()["etapes"]) == 0
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.enregistre(10, "persiste")
	frache.enregistre(20, "aussi")
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 2 and String(autre.etape(1)["etat"]) == "aussi" and bool(autre.rejoue()["coherent"]) and autre.charge_etat() == 2
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memreplay_ops", {"action": "enregistre", "t": 100, "etat": "essai"})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memreplay_ops", {"action": "rejoue"})
	ok = ok and (c is Dictionary) and bool(c["ok"]) and int(c["resultat"]["etapes"]) == 1
	var mauvais = frache.run("memreplay_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memreplay_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("enregistre") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and frache.run("enregistre", {"t": 200, "etat": "suite"}) == true and frache.run("coherence", {}) == true and int(frache.run("rapport", {})["etapes"]) == 2
