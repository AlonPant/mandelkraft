extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_propose_reformulation(): echecs += 1
	if not test_propose_reorder(): echecs += 1
	if not test_mutation_inconnue(): echecs += 1
	if not test_gagnant_conditionne(): echecs += 1
	if not test_adopt_ecarte_refuse(): echecs += 1
	if not test_adopt_gagnant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROMPTEVOLVEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROMPTEVOLVEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_promptevolvekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> PromptEvolve:
	return PromptEvolve.new("user://t_promptevolvekit/etat.json", Callable())

func test_propose_reformulation() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "prompt": "ligne1\nligne2", "mutation": "reformulation"})
	var c: Dictionary = k.candidats[String(r.get("id", ""))] as Dictionary
	if not String(c.get("texte", "")).begins_with("REFORMULE:"):
		return false
	return true

func test_propose_reorder() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "prompt": "a\nb\nc", "mutation": "reorder"})
	var c: Dictionary = k.candidats[String(r.get("id", ""))] as Dictionary
	if String(c.get("texte", "")) != "c\nb\na":
		return false
	return true

func test_mutation_inconnue() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "prompt": "x", "mutation": "magie"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_prompt_manquant() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "mutation": "reformulation"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_gagnant_conditionne() -> bool:
	var k: PromptEvolve = _k()
	k.run({"action": "promptevolve_propose", "prompt": "p", "mutation": "reformulation"})
	var r1: Dictionary = k.run({"action": "promptevolve_test", "id": "c1", "score_base": 3, "score_variante": 5, "valide": false})
	if String(r1.get("etat", "")) != "ecarte":
		return false
	var r2: Dictionary = k.run({"action": "promptevolve_test", "id": "c1", "score_base": 3, "score_variante": 3, "valide": true})
	if String(r2.get("etat", "")) != "ecarte":
		return false
	var r3: Dictionary = k.run({"action": "promptevolve_test", "id": "c1", "score_base": 3, "score_variante": 5, "valide": true})
	if String(r3.get("etat", "")) != "gagnant":
		return false
	return true

func test_adopt_ecarte_refuse() -> bool:
	var k: PromptEvolve = _k()
	k.run({"action": "promptevolve_propose", "prompt": "p", "mutation": "reformulation"})
	k.run({"action": "promptevolve_test", "id": "c1", "score_base": 5, "score_variante": 1, "valide": true})
	var r: Dictionary = k.run({"action": "promptevolve_adopt", "id": "c1"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_adopt_gagnant() -> bool:
	var k: PromptEvolve = _k()
	k.run({"action": "promptevolve_propose", "prompt": "base\nsections", "mutation": "reorder"})
	k.run({"action": "promptevolve_test", "id": "c1", "score_base": 1, "score_variante": 4, "valide": true})
	var r: Dictionary = k.run({"action": "promptevolve_adopt", "id": "c1"})
	if not bool(r.get("ok", false)):
		return false
	if k.prompt_base != "sections\nbase":
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_promptevolvekit/persist.json"
	var k1: PromptEvolve = PromptEvolve.new(chemin_etat, Callable())
	k1.run({"action": "promptevolve_propose", "prompt": "p", "mutation": "reformulation"})
	var k2: PromptEvolve = PromptEvolve.new(chemin_etat, Callable())
	if not k2.candidats.has("c1"):
		return false
	return true

func test_self_test() -> bool:
	var k: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "promptevolve_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "promptevolve_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "promptevolve_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "promptevolve_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "promptevolve_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
