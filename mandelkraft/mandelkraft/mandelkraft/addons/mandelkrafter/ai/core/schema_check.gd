class_name SchemacheckKit
extends RefCounted

# SchemaCheck : verification d un objet contre un schema declare.
# Schema = dictionnaire champ -> {"type": "texte"|"nombre"|"booleen",
# "obligatoire": bool}. Liste des ecarts (manquant, type faux,
# surplus), plafond d ecarts rapportes.

const ECARTS_MAX: int = 20

var _schema: Dictionary = {}
var _derniers_ecarts: Array = []

func _init(schema: Dictionary = {}) -> void:
	_schema = schema

func _type_ok(valeur, type_attendu: String) -> bool:
	if type_attendu == "texte":
		return valeur is String
	if type_attendu == "nombre":
		return valeur is int or valeur is float
	if type_attendu == "booleen":
		return valeur is bool
	return false

func verifie(objet: Dictionary) -> Dictionary:
	_derniers_ecarts = []
	for champ in _schema.keys():
		var definition: Dictionary = _schema[champ] as Dictionary
		var obligatoire: bool = bool(definition.get("obligatoire", false))
		var type_attendu: String = str(definition.get("type", "texte"))
		if not objet.has(champ):
			if obligatoire:
				_derniers_ecarts.append({"champ": str(champ), "ecart": "manquant"})
			continue
		if not _type_ok(objet[champ], type_attendu):
			_derniers_ecarts.append({"champ": str(champ), "ecart": "type attendu : " + type_attendu})
	for champ in objet.keys():
		if not _schema.has(champ):
			_derniers_ecarts.append({"champ": str(champ), "ecart": "champ surplus"})
	while _derniers_ecarts.size() > ECARTS_MAX:
		_derniers_ecarts.pop_front()
	return {"ok": true, "resultat": {"valide": _derniers_ecarts.is_empty(), "ecarts": _derniers_ecarts.size()}, "error": ""}

func ecarts() -> Dictionary:
	return {"ok": true, "resultat": {"ecarts": _derniers_ecarts}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verifie(objet: Dictionary) -> Dictionary", "ecarts() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "schemacheckkit", "version": "1.3", "classe": "SchemacheckKit", "fichiers": ["addons/mandelkrafter/ai/core/schema_check.gd", "tests/schema_check_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var schema: Dictionary = {
		"nom": {"type": "texte", "obligatoire": true},
		"age": {"type": "nombre", "obligatoire": false},
		"actif": {"type": "booleen", "obligatoire": true}
	}
	var k: SchemacheckKit = SchemacheckKit.new(schema)
	var v1: Dictionary = k.verifie({"nom": "alice", "actif": true})
	resultats.append({"nom": "valide", "ok": bool(v1.get("resultat", {}).get("valide", false))})
	var v2: Dictionary = k.verifie({"actif": true})
	var e2: Array = k.ecarts().get("resultat", {}).get("ecarts", []) as Array
	resultats.append({"nom": "champ_manquant", "ok": not bool(v2.get("resultat", {}).get("valide", true)) and e2.size() == 1 and str((e2[0] as Dictionary).get("champ", "")) == "nom"})
	var v3: Dictionary = k.verifie({"nom": "alice", "actif": true, "age": "trente"})
	var e3: Array = k.ecarts().get("resultat", {}).get("ecarts", []) as Array
	resultats.append({"nom": "type_faux", "ok": e3.size() == 1 and (e3[0] as Dictionary).get("ecart", "").find("nombre") >= 0})
	var v4: Dictionary = k.verifie({"nom": "alice", "actif": true, "xyz": 1})
	var e4: Array = k.ecarts().get("resultat", {}).get("ecarts", []) as Array
	resultats.append({"nom": "champ_surplus", "ok": e4.size() == 1 and str((e4[0] as Dictionary).get("ecart", "")) == "champ surplus"})
	var v5: Dictionary = k.verifie({"nom": "alice", "actif": true, "age": 30})
	resultats.append({"nom": "optionnel", "ok": bool(v5.get("resultat", {}).get("valide", false))})
	var schema_min: Dictionary = {"a": {"type": "texte", "obligatoire": true}}
	var p: SchemacheckKit = SchemacheckKit.new(schema_min)
	var gros: Dictionary = {}
	for i in range(25):
		gros["champ" + str(i)] = 1
	p.verifie(gros)
	resultats.append({"nom": "ecarts_plafonnes", "ok": int(p.ecarts().get("resultat", {}).get("ecarts", []).size()) == 20})
	var vide: SchemacheckKit = SchemacheckKit.new()
	var v6: Dictionary = vide.verifie({"nimporte": 1})
	resultats.append({"nom": "schema_vide", "ok": not bool(v6.get("resultat", {}).get("valide", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
