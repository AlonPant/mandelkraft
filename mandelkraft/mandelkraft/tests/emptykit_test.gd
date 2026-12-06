extends RefCounted

var tmp: String = "user://zk_empty_test"

func _fixture() -> void:
	DirAccess.remove_absolute(tmp + "/vide.txt")
	DirAccess.remove_absolute(tmp + "/plein.txt")
	DirAccess.remove_absolute(tmp + "/sous")
	DirAccess.remove_absolute(tmp)
	DirAccess.make_dir_recursive_absolute(tmp + "/sous")
	var f1: FileAccess = FileAccess.open(tmp + "/vide.txt", FileAccess.WRITE)
	if f1 != null:
		f1.close()
	var f2: FileAccess = FileAccess.open(tmp + "/plein.txt", FileAccess.WRITE)
	if f2 != null:
		f2.store_string("x")
		f2.close()

func test_empty_run() -> String:
	_fixture()
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "empty_run", "dir": tmp})
	if not bool(r.get("ok", false)): return "empty_run : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "empty_run : resultat vide"
	return ""
func test_empty_bilan() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "empty_bilan", "dir": tmp.get_base_dir(), "jours": 36500, "n": 10})
	if not bool(r.get("ok", false)): return "empty_bilan : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "empty_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1153"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var r: Dictionary = k.run({"action": "recherche", "motif": "empty_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("empty_run"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1153"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["empty_run", "empty_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Empty = Empty.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Empty = Empty.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	_fixture()
	var k1: Empty = Empty.new()
	var r1: Dictionary = k1.run({"action": "empty_run", "dir": tmp})
	var k2: Empty = Empty.new()
	var r2: Dictionary = k2.run({"action": "empty_run", "dir": tmp})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Empty = Empty.new()
	k.run({"action": "empty_run", "dir": tmp})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Empty = Empty.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	_fixture()
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Empty = Empty.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	_fixture()
	var k: Empty = Empty.new()
	for a: String in ["empty_run", "empty_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: Empty = Empty.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""
