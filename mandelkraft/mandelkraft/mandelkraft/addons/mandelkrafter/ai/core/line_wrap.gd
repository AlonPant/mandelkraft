class_name LinewrapKit
extends RefCounted

# LineWrap : retour a la ligne automatique. Le texte est replie
# a une largeur maximale en cassant de preference aux espaces ;
# un mot plus long que la largeur est coupe. Lignes vides
# conservees comme separateurs.

func _init() -> void:
	pass

func _replie_ligne(ligne: String, largeur: int) -> Array:
	var sorties: Array = []
	var courante: String = ""
	var mots: PackedStringArray = ligne.split(" ")
	for m in mots:
		var mot: String = m
		while mot.length() > largeur:
			if courante.length() > 0:
				sorties.append(courante)
				courante = ""
			sorties.append(mot.substr(0, largeur))
			mot = mot.substr(largeur)
		if courante.length() == 0:
			courante = mot
		elif courante.length() + 1 + mot.length() <= largeur:
			courante += " " + mot
		else:
			sorties.append(courante)
			courante = mot
	sorties.append(courante)
	return sorties

func decoupe(texte: String, largeur: int) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	if largeur < 4 or largeur > 200:
		return {"ok": false, "resultat": {}, "error": "largeur invalide : " + str(largeur)}
	var sorties: Array = []
	var lignes: PackedStringArray = texte.split("\n")
	var premiere: bool = true
	for l in lignes:
		if not premiere:
			sorties.append("")
		var morceaux: Array = _replie_ligne(l, largeur)
		for m in morceaux:
			sorties.append(m)
		premiere = false
	return {"ok": true, "resultat": {"lignes": sorties, "total": sorties.size()}, "error": ""}

func compte(texte: String, largeur: int) -> Dictionary:
	var v: Dictionary = decoupe(texte, largeur)
	if not bool(v.get("ok", true)):
		return v
	return {"ok": true, "resultat": {"total": int(v.get("resultat", {}).get("total", 0))}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["decoupe(texte: String, largeur: int) -> Dictionary", "compte(texte: String, largeur: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "linewrapkit", "version": "1.3", "classe": "LinewrapKit", "fichiers": ["addons/mandelkrafter/ai/core/line_wrap.gd", "tests/line_wrap_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LinewrapKit = LinewrapKit.new()
	var v1: Dictionary = k.decoupe("un deux trois quatre", 8)
	var lignes: Array = v1.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "replie_aux_espaces", "ok": str(lignes[0]) == "un deux" and int(v1.get("resultat", {}).get("total", 0)) == 2})
	var v2: Dictionary = k.decoupe("abcdefghij", 4)
	var lignes2: Array = v2.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "mot_coupe", "ok": str(lignes2[0]) == "abcd" and str(lignes2[1]) == "efgh" and str(lignes2[2]) == "ij"})
	var v3: Dictionary = k.decoupe("a\n\nb", 10)
	resultats.append({"nom": "ligne_vide", "ok": int(v3.get("resultat", {}).get("total", 0)) == 4})
	var v4: Dictionary = k.decoupe("texte", 2)
	resultats.append({"nom": "largeur_invalide", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = k.compte("un deux trois quatre", 8)
	resultats.append({"nom": "compte", "ok": int(v5.get("resultat", {}).get("total", 0)) == 2})
	var v6: Dictionary = k.decoupe("court", 10)
	resultats.append({"nom": "une_seule_ligne", "ok": int(v6.get("resultat", {}).get("total", 0)) == 1})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.decoupe("", 10).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
