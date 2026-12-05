extends RefCounted
## tests de SnipVault : aller-retour disque, mise a jour, recherche,
## suppression. aucun reseau, aucun autoload.

const TMP_VAULT: String = "user://tmp_snip_vault_test.json"

func _fresh() -> RefCounted:
	var sv: RefCounted = load("res://addons/mandelkrafter/ai/tools/snip_vault.gd").new()
	sv.set("vault_path", TMP_VAULT)
	return sv

func _clean() -> void:
	DirAccess.remove_absolute(TMP_VAULT)

func test_add_et_get() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	var r: Dictionary = sv.call("add", "tween cam", "var t: Tween = create_tween()", "godot, camera")
	if not bool(r.get("ok", false)):
		_clean()
		return "add attendu ok : " + str(r.get("error", ""))
	var sv2: RefCounted = _fresh()
	var g: Dictionary = sv2.call("get_snippet", "tween cam")
	_clean()
	if not bool(g.get("ok", false)):
		return "snippet attendu apres relecture"
	var sn: Dictionary = g.get("snippet", {})
	if str(sn.get("code", "")) != "var t: Tween = create_tween()":
		return "code attendu apres relecture"
	var tags: Array = sn.get("tags", [])
	if tags.size() != 2 or str(tags[0]) != "godot":
		return "tags attendus : godot, camera"
	return ""

func test_mise_a_jour() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	sv.call("add", "patch", "ancien code", "outils")
	var up: Dictionary = sv.call("add", "patch", "nouveau code", "outils, patchs")
	if not bool(up.get("ok", false)) or not bool(up.get("remplace", false)):
		_clean()
		return "un deuxieme add du meme nom devrait remplacer"
	var l: Dictionary = sv.call("list_all")
	var items: Array = l.get("snippets", [])
	_clean()
	if items.size() != 1:
		return "un seul snippet devrait rester, obtenu : " + str(items.size())
	if str(items[0].get("nom", "")) != "patch":
		return "le snippet patch devrait rester"
	return ""

func test_recherche() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	sv.call("add", "tween cam", "code a", "godot, camera")
	sv.call("add", "levenshtein", "code b", "texte, dico")
	var vide: Dictionary = sv.call("search", "   ")
	if bool(vide.get("ok", false)):
		_clean()
		return "une requete vide devrait etre refusee"
	var par_nom: Dictionary = sv.call("search", "TWEEN")
	var par_tag: Dictionary = sv.call("search", "dico")
	_clean()
	if int(par_nom.get("resultats", []).size()) != 1:
		return "recherche par nom insensible a la casse attendue"
	if int(par_tag.get("resultats", []).size()) != 1 or str(par_tag.get("resultats", [])[0]) != "levenshtein":
		return "recherche par tag attendue"
	return ""

func test_remove_et_liste() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	sv.call("add", "a", "code a", "")
	sv.call("add", "b", "code b", "")
	var bad: Dictionary = sv.call("remove", "inconnu")
	if bool(bad.get("ok", false)):
		_clean()
		return "supprimer un snippet inconnu devrait echouer"
	var r: Dictionary = sv.call("remove", "a")
	if not bool(r.get("ok", false)):
		_clean()
		return "remove attendu ok : " + str(r.get("error", ""))
	var l: Dictionary = sv.call("list_all")
	var items: Array = l.get("snippets", [])
	_clean()
	if items.size() != 1 or str(items[0].get("nom", "")) != "b":
		return "seul le snippet b devrait rester"
	return ""
