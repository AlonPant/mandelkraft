extends RefCounted

func _sp() -> SharePack:
	var s: SharePack = SharePack.new()
	s.dossier = "user://tmp_share_test"
	return s

func test_nom_invalide() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.exporter("../mal", {"a": "b"})
	if r.get("ok", false):
		return "nom dangereux accepte"
	return ""

func test_export_vide() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.exporter("p1", {})
	if r.get("ok", false):
		return "paquet vide accepte"
	return ""

func test_export_ok() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.exporter("p1", {"prefs.cfg": "x=1"})
	if not r.get("ok", false) or int(r.get("fichiers", 0)) != 1:
		return "export valide refuse"
	return ""

func test_verifier_inconnu() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.verifier("inconnu")
	if r.get("ok", false):
		return "paquet inconnu valide"
	return ""

func test_aller_retour() -> String:
	var s: SharePack = _sp()
	s.exporter("p1", {"prefs.cfg": "x=1"})
	var r: Dictionary = s.verifier("p1")
	if not r.get("ok", false):
		return "paquet valide refuse"
	if str(r.get("manifest", "")).find("prefs.cfg") < 0:
		return "manifest incomplet"
	return ""

func test_version() -> String:
	if SharePack.VERSION == "":
		return "version vide"
	return ""

func test_lister() -> String:
	var s: SharePack = _sp()
	s.exporter("b", {"a": "1"})
	s.exporter("a", {"b": "2"})
	var l: PackedStringArray = s.lister()
	if l.size() != 2 or l[0] != "a":
		return "liste erronee"
	return ""

func test_rapport() -> String:
	var s: SharePack = _sp()
	if s.rapport() != "share : aucun paquet":
		return "rapport vide inattendu"
	return ""
