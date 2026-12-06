class_name CsvFlowKit
extends RefCounted

# CsvFlow : CSV simples avec entetes. Guillemets doubles respectes
# (un champ cite peut contenir le separateur), separateur
# configurable, lignes de longueur inegale completees par des
# champs vides et signalees, plafond de lignes.

const PLAFOND_LIGNES: int = 500

func _init() -> void:
	pass

func _decoupe_ligne(ligne: String, separateur: String) -> Array:
	var champs: Array = []
	var courant: String = ""
	var cite: bool = false
	var i: int = 0
	while i < ligne.length():
		var c: String = ligne[i]
		if cite:
			if c == "\"":
				if i + 1 < ligne.length() and ligne[i + 1] == "\"":
					courant += "\""
					i += 1
				else:
					cite = false
			else:
				courant += c
		elif c == "\"":
			cite = true
		elif c == separateur:
			champs.append(courant)
			courant = ""
		else:
			courant += c
		i += 1
	champs.append(courant)
	return champs

func lit(texte: String, separateur: String = ",") -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	if separateur.length() != 1:
		return {"ok": false, "resultat": {}, "error": "separateur invalide"}
	var lignes_brutes: PackedStringArray = texte.split("\n")
	var entetes: Array = []
	var lignes: Array = []
	var inegales: int = 0
	var premiere: bool = true
	for l in lignes_brutes:
		var ligne: String = l.strip_edges()
		if ligne.length() < 1:
			continue
		var champs: Array = _decoupe_ligne(ligne, separateur)
		if premiere:
			entetes = champs
			premiere = false
			continue
		if lignes.size() >= PLAFOND_LIGNES:
			return {"ok": false, "resultat": {}, "error": "plafond de lignes depasse"}
		if champs.size() != entetes.size():
			inegales += 1
		var objet: Dictionary = {}
		var i: int = 0
		while i < entetes.size():
			var cle: String = str(entetes[i])
			objet[cle] = str(champs[i]) if i < champs.size() else ""
			i += 1
		lignes.append(objet)
	return {"ok": true, "resultat": {"entetes": entetes, "lignes": lignes, "total": lignes.size(), "inegales": inegales}, "error": ""}

func ecrit(entetes: Array, lignes: Array, separateur: String = ",") -> Dictionary:
	if entetes.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune entete"}
	if separateur.length() != 1:
		return {"ok": false, "resultat": {}, "error": "separateur invalide"}
	var sorties: Array = []
	var ligne_entete: String = ""
	for e in entetes:
		ligne_entete += str(e) + separateur
	sorties.append(ligne_entete.left(ligne_entete.length() - 1))
	for l in lignes:
		var objet: Dictionary = l as Dictionary
		var ligne: String = ""
		for e in entetes:
			ligne += str(objet.get(str(e), "")) + separateur
		sorties.append(ligne.left(ligne.length() - 1))
	return {"ok": true, "resultat": {"texte": "\n".join(sorties) + "\n", "lignes": sorties.size() - 1}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lit(texte: String, separateur: String = ',') -> Dictionary", "ecrit(entetes: Array, lignes: Array, separateur: String = ',') -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "csvflowkit", "version": "1.3", "classe": "CsvFlowKit", "fichiers": ["addons/mandelkrafter/ai/core/csv_flow.gd", "tests/csv_flow_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: CsvFlowKit = CsvFlowKit.new()
	var v1: Dictionary = k.lit("nom,age\nalice,30\nbob,25\n")
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "lit_ok", "ok": bool(v1.get("ok", false)) and int(r1.get("total", 0)) == 2})
	var v2: Dictionary = k.lit("nom,note\n\"Durand, Jean\",15\n")
	var lignes2: Array = v2.get("resultat", {}).get("lignes", []) as Array
	var nom2: String = ""
	if lignes2.size() == 1:
		nom2 = str((lignes2[0] as Dictionary).get("nom", ""))
	resultats.append({"nom": "guillemets", "ok": nom2 == "Durand, Jean"})
	var v3: Dictionary = k.lit("a;b\n1;2\n", ";")
	resultats.append({"nom": "separateur", "ok": int(v3.get("resultat", {}).get("total", 0)) == 1 and ((v3.get("resultat", {}).get("entetes", []) as Array).size()) == 2})
	var v4: Dictionary = k.lit("a,b\n1\n2,3\n")
	resultats.append({"nom": "ligne_inegale", "ok": int(v4.get("resultat", {}).get("inegales", 0)) == 2 and int(v4.get("resultat", {}).get("total", 0)) == 2})
	var v5: Dictionary = k.ecrit(["nom", "age"], [{"nom": "alice", "age": "30"}])
	var t5: String = v5.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "ecrit_ok", "ok": bool(v5.get("ok", false)) and t5.begins_with("nom,age\nalice,30")})
	var e: Dictionary = k.ecrit(["a", "b"], [{"a": "1", "b": "2"}])
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var _retour: Dictionary = k.lit(t)
	var lignes: Array = _retour.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "aller_retour", "ok": bool(_retour.get("ok", false)) and str((lignes[0] as Dictionary).get("a", "")) == "1"})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.lit("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
