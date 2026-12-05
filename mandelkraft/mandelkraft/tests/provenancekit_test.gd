extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declaration(): echecs += 1
	if not test_champs_manquants(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_historique(): echecs += 1
	if not test_sans_provenance(): echecs += 1
	if not test_registre_taille(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROVENANCEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROVENANCEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_provenancekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Provenance:
	return Provenance.new("user://t_provenancekit/etat.json", Callable())

func test_declaration() -> bool:
	var k: Provenance = _k()
	var r: Dictionary = k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	if not String(r.get("resultat", "")).contains("f.gd <- m1"):
		return false
	return true

func test_champs_manquants() -> bool:
	var k: Provenance = _k()
	var r: Dictionary = k.run({"action": "provenance_lookup", "fichier": "", "monolithe": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: Provenance = _k()
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1", "version": "v2", "mission": "mx"})
	var r: Dictionary = k.run({"action": "provenance_report", "fichier": "f.gd"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("monolithe : m1") or not texte.contains("version : v2") or not texte.contains("mission : mx"):
		return false
	return true

func test_historique() -> bool:
	var k: Provenance = _k()
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m2"})
	var r: Dictionary = k.run({"action": "provenance_report", "fichier": "f.gd"})
	if not String(r.get("resultat", "")).contains("revisions : 2") or not String(r.get("resultat", "")).contains("monolithe : m2"):
		return false
	return true

func test_sans_provenance() -> bool:
	var k: Provenance = _k()
	var r: Dictionary = k.run({"action": "provenance_report", "fichier": "zz.gd"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_registre_taille() -> bool:
	var k: Provenance = _k()
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	if not String(k.rapport()).contains("fichiers suivis : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_provenancekit/persist.json"
	var k1: Provenance = Provenance.new(chemin_etat, Callable())
	k1.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	var k2: Provenance = Provenance.new(chemin_etat, Callable())
	if not k2.registre.has("f.gd"):
		return false
	return true

func test_self_test() -> bool:
	var k: Provenance = Provenance.new("user://t_provenancekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Provenance = Provenance.new("user://t_provenancekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "provenance_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Provenance = Provenance.new("user://t_provenancekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "provenance_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "provenance_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Provenance = Provenance.new("user://t_provenancekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "provenance_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "provenance_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
