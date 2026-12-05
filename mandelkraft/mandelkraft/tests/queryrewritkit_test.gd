extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_expansion(): echecs += 1
	if not test_simplification(): echecs += 1
	if not test_correction(): echecs += 1
	if not test_type_inconnu(): echecs += 1
	if not test_requete_manquante(): echecs += 1
	if not test_adoption_mesuree(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[QUERYREWRITKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[QUERYREWRITKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_queryrewritkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> QueryRewrit:
	return QueryRewrit.new("user://t_queryrewritkit/etat.json", Callable())

func test_expansion() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "bug rendu", "type": "expansion"})
	if String(r.get("reecrite", "")) != "bug rendu details exemples":
		return false
	return true

func test_simplification() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "mot1 mot2 mot3 mot4 mot5", "type": "simplification"})
	if String(r.get("reecrite", "")) != "mot1 mot2 mot3":
		return false
	return true

func test_correction() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "bug   rendu  ici", "type": "correction"})
	if String(r.get("reecrite", "")) != "bug rendu ici":
		return false
	return true

func test_type_inconnu() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "x", "type": "magie"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_requete_manquante() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "", "type": "expansion"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_adoption_mesuree() -> bool:
	var k: QueryRewrit = _k()
	k.run({"action": "queryrewrit_rewrite", "requete": "a", "type": "expansion", "adopte": true})
	k.run({"action": "queryrewrit_rewrite", "requete": "b", "type": "expansion", "adopte": false})
	var r: Dictionary = k.run({"action": "queryrewrit_stats"})
	if not String(r.get("resultat", "")).contains("expansion : 1/2 (50 pourcent)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_queryrewritkit/persist.json"
	var k1: QueryRewrit = QueryRewrit.new(chemin_etat, Callable())
	k1.run({"action": "queryrewrit_rewrite", "requete": "a", "type": "expansion", "adopte": true})
	var k2: QueryRewrit = QueryRewrit.new(chemin_etat, Callable())
	if not k2.stats_adoption.has("expansion"):
		return false
	return true

func test_self_test() -> bool:
	var k: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "queryrewrit_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "queryrewrit_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "queryrewrit_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "queryrewrit_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "queryrewrit_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
