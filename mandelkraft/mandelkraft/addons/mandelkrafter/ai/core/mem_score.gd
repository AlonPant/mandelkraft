class_name MemScore
extends RefCounted
# Mandelkraft v6.0 - kit 707/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const CLES_MAX: int = 128
const SCORE_MAX: int = 1000
const RECLASSE_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/mem_score_etat.json"
const OUTILS: Array = [{"nom": "memscore_ops", "genre": "process"}]
var _scores: Dictionary = {}
func note(cle: String, decision: bool) -> bool:
	if cle.is_empty(): return false
	if not _scores.has(cle) and _scores.size() >= CLES_MAX: return false
	var s: Dictionary = {"usage": 0, "decision": 0, "ms": Time.get_ticks_msec()}
	if _scores.has(cle):
		var ancien: Dictionary = _scores[cle]
		s["usage"] = int(ancien["usage"])
		s["decision"] = int(ancien["decision"])
		s["ms"] = int(ancien["ms"])
	if decision: s["decision"] = 1
	_scores[cle] = s
	emit_signal("change", "note", cle)
	return true
func consulte(cle: String) -> int:
	if not _scores.has(cle): return -1
	var s: Dictionary = _scores[cle]
	s["usage"] = int(s["usage"]) + 1
	emit_signal("change", "consulte", cle)
	return int(s["usage"])
func score(cle: String) -> int:
	if not _scores.has(cle): return -1
	var s: Dictionary = _scores[cle]
	var brut: int = int(s["usage"]) * 10 + int(s["decision"]) * 100
	if brut > SCORE_MAX: brut = SCORE_MAX
	return brut
func reclasse(nb: int) -> Array:
	var resultats: Array = []
	if nb <= 0: return resultats
	var triees: Array = []
	for cle in _scores.keys(): triees.append({"cle": String(cle), "score": score(String(cle)), "ms": int(_scores[cle]["ms"])})
	triees.sort_custom(func(a, b): return int(a["score"]) > int(b["score"]) or (int(a["score"]) == int(b["score"]) and int(a["ms"]) < int(b["ms"])))
	for i in range(triees.size()):
		if resultats.size() >= nb or resultats.size() >= RECLASSE_MAX: break
		resultats.append(String(triees[i]["cle"]))
	return resultats
func oublie(cle: String) -> bool:
	if not _scores.has(cle): return false
	_scores.erase(cle)
	emit_signal("change", "oublie", cle)
	return true
func rapport() -> Dictionary:
	var decisions: int = 0
	var consultations: int = 0
	for cle in _scores.keys():
		decisions = decisions + int(_scores[cle]["decision"])
		consultations = consultations + int(_scores[cle]["usage"])
	return {"cles": _scores.size(), "plafond": CLES_MAX, "decisions": decisions, "consultations": consultations, "score_max": SCORE_MAX}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "scores": _scores}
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
	if not (donnees is Dictionary) or not donnees.has("scores"): return 0
	var etat: Dictionary = donnees["scores"]
	if etat.size() > CLES_MAX: return 0
	_scores = etat
	return _scores.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memscore_ops", "genre": "process", "usage": "outil memscore_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["note", "consulte", "score", "reclasse", "oublie", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memscore_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "note":
		var fait: bool = note(String(args.get("cle", "")), bool(args.get("decision", false)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "reclasse":
		var cles: Array = reclasse(int(args.get("nb", 0)))
		return {"ok": true, "resultat": cles, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "note": return note(String(args.get("cle", "")), bool(args.get("decision", false)))
	if action == "consulte": return consulte(String(args.get("cle", "")))
	if action == "score": return score(String(args.get("cle", "")))
	if action == "reclasse": return reclasse(int(args.get("nb", 0)))
	if action == "oublie": return oublie(String(args.get("cle", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memscore_ops":
			return memscore_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_note", "test_score", "test_reclasse", "test_plafonds", "test_rapport", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_note() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.note("a", true) and frache.note("b", false) and not frache.note("", true)
	ok = ok and frache.consulte("a") == 1 and frache.consulte("a") == 2 and frache.consulte("absente") == -1
	ok = ok and frache.note("a", false) and int(frache.rapport()["consultations"]) == 2
	return ok and frache.note("a", true) and int(frache.rapport()["decisions"]) == 1
func test_score() -> bool:
	var frache = get_script().new()
	frache.note("a", true)
	frache.note("b", false)
	for i in range(3): frache.consulte("a")
	for i in range(5): frache.consulte("b")
	var ok: bool = frache.score("a") == 130 and frache.score("b") == 50 and frache.score("absente") == -1
	for i in range(200): frache.consulte("b")
	return ok and frache.score("b") == SCORE_MAX and frache.score("a") < frache.score("b")
func test_reclasse() -> bool:
	var frache = get_script().new()
	frache.note("faible", false)
	frache.note("fort", true)
	frache.note("moyen", false)
	frache.consulte("fort")
	frache.consulte("fort")
	frache.consulte("moyen")
	var cles: Array = frache.reclasse(3)
	var ok: bool = cles.size() == 3 and String(cles[0]) == "fort" and String(cles[1]) == "moyen" and String(cles[2]) == "faible"
	ok = ok and frache.reclasse(0).is_empty() and frache.reclasse(-1).is_empty() and frache.reclasse(100).size() == 3
	return ok and frache.oublie("fort") and String(frache.reclasse(3)[0]) == "moyen" and not frache.oublie("fort")
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(CLES_MAX):
		if not frache.note("k" + str(i), false):
			return false
	var ok: bool = int(frache.rapport()["cles"]) == CLES_MAX and not frache.note("trop", false)
	ok = ok and frache.note("k0", true) and frache.score("k0") >= 100
	return ok and int(frache.rapport()["cles"]) == CLES_MAX and frache.reclasse(CLES_MAX).size() == RECLASSE_MAX
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.note("a", true)
	frache.consulte("a")
	var r: Dictionary = frache.rapport()
	return int(r["cles"]) == 1 and int(r["decisions"]) == 1 and int(r["consultations"]) == 1 and int(r["plafond"]) == CLES_MAX and int(r["score_max"]) == SCORE_MAX
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.note("persiste", true)
	frache.consulte("persiste")
	frache.consulte("persiste")
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and autre.score("persiste") == 120 and autre.consulte("persiste") == 3 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memscore_ops", {"action": "note", "cle": "k", "decision": true})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memscore_ops", {"action": "reclasse", "nb": 5})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 1
	var mauvais = frache.run("memscore_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memscore_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("note") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and frache.run("consulte", {"cle": "k"}) == 1 and frache.run("score", {"cle": "k"}) == 110 and frache.run("oublie", {"cle": "k"}) == true
