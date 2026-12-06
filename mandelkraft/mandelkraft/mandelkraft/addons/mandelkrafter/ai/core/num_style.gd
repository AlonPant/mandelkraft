class_name NumstyleKit
extends RefCounted

# NumStyle : mise en forme de nombres. Milliers separes par des
# espaces ; pourcentage arrondi ; octets en Ko / Mo / Go
# lisibles ; negatifs et zero geres ; valeur trop grande
# refusee.

const PLAFOND_VALEUR: int = 999999999999

func _init() -> void:
	pass

func milliers(n: int) -> Dictionary:
	if n > PLAFOND_VALEUR or n < -PLAFOND_VALEUR:
		return {"ok": false, "resultat": {}, "error": "valeur trop grande : " + str(n)}
	var negatif: bool = n < 0
	var v: int = n
	if negatif:
		v = -v
	var chiffres: String = str(v)
	var sortie: String = ""
	var compte: int = 0
	var i: int = chiffres.length() - 1
	while i >= 0:
		sortie = chiffres[i] + sortie
		compte += 1
		if compte % 3 == 0 and i > 0:
			sortie = " " + sortie
		i -= 1
	if negatif:
		sortie = "-" + sortie
	return {"ok": true, "resultat": {"texte": sortie}, "error": ""}

func pourcent(partie: int, total: int) -> Dictionary:
	if total <= 0:
		return {"ok": false, "resultat": {}, "error": "total invalide : " + str(total)}
	if partie < 0 or partie > total:
		return {"ok": false, "resultat": {}, "error": "partie invalide : " + str(partie)}
	var p: int = int(partie * 100 / total)
	return {"ok": true, "resultat": {"pourcent": p}, "error": ""}

func octets(n: int) -> Dictionary:
	if n < 0 or n > PLAFOND_VALEUR:
		return {"ok": false, "resultat": {}, "error": "taille invalide : " + str(n)}
	var valeur: int = n
	if valeur < 1024:
		return {"ok": true, "resultat": {"texte": str(valeur) + " o"}, "error": ""}
	var ko: int = int(valeur / 1024)
	if ko < 1024:
		return {"ok": true, "resultat": {"texte": str(ko) + " Ko"}, "error": ""}
	var mo: int = int(ko / 1024)
	if mo < 1024:
		return {"ok": true, "resultat": {"texte": str(mo) + " Mo"}, "error": ""}
	var go: int = int(mo / 1024)
	return {"ok": true, "resultat": {"texte": str(go) + " Go"}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["milliers(n: int) -> Dictionary", "pourcent(partie: int, total: int) -> Dictionary", "octets(n: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "numstylekit", "version": "1.3", "classe": "NumstyleKit", "fichiers": ["addons/mandelkrafter/ai/core/num_style.gd", "tests/num_style_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NumstyleKit = NumstyleKit.new()
	resultats.append({"nom": "milliers", "ok": str(k.milliers(1234567).get("resultat", {}).get("texte", "")) == "1 234 567"})
	resultats.append({"nom": "petit_nombre", "ok": str(k.milliers(42).get("resultat", {}).get("texte", "")) == "42"})
	resultats.append({"nom": "negatif", "ok": str(k.milliers(-9876).get("resultat", {}).get("texte", "")) == "-9 876"})
	resultats.append({"nom": "zero", "ok": str(k.milliers(0).get("resultat", {}).get("texte", "")) == "0"})
	resultats.append({"nom": "pourcent", "ok": int(k.pourcent(1, 3).get("resultat", {}).get("pourcent", 0)) == 33 and int(k.pourcent(2, 4).get("resultat", {}).get("pourcent", 0)) == 50})
	resultats.append({"nom": "octets_ko", "ok": str(k.octets(2048).get("resultat", {}).get("texte", "")) == "2 Ko"})
	resultats.append({"nom": "octets_mo", "ok": str(k.octets(3145728).get("resultat", {}).get("texte", "")) == "3 Mo"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
