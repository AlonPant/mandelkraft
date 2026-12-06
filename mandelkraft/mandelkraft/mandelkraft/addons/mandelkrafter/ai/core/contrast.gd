class_name ContrastKit
extends RefCounted

# Contrast : contraste accessible, version simplifiee. Chaque
# couleur hexadecimale est reduite a un niveau de gris ; le ratio
# est celui des deux niveaux (clair / sombre). Conforme si le
# ratio atteint 4.5. Suggestion d un niveau de gris oppose.

const SEUIL: float = 4.5

func _init() -> void:
	pass

func _est_hex(couleur: String) -> bool:
	if couleur.length() != 7 or not couleur.begins_with("#"):
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^#[0-9a-fA-F]{6}$")
	return regex.search(couleur) != null

func _gris(couleur: String) -> int:
	var r: int = couleur.substr(1, 2).hex_to_int()
	var v: int = couleur.substr(3, 2).hex_to_int()
	var b: int = couleur.substr(5, 2).hex_to_int()
	return int(0.299 * float(r) + 0.587 * float(v) + 0.114 * float(b))

func verdict(texte: String, fond: String) -> Dictionary:
	if not _est_hex(texte):
		return {"ok": false, "resultat": {}, "error": "couleur texte invalide : " + texte}
	if not _est_hex(fond):
		return {"ok": false, "resultat": {}, "error": "couleur fond invalide : " + fond}
	var gris_texte: int = _gris(texte)
	var gris_fond: int = _gris(fond)
	var clair: float = float(maxi(gris_texte, gris_fond)) + 1.0
	var sombre: float = float(mini(gris_texte, gris_fond)) + 1.0
	var ratio: float = clair / sombre
	return {"ok": true, "resultat": {"ratio": ratio, "conforme": ratio >= SEUIL}, "error": ""}

func suggestion(fond: String) -> Dictionary:
	if not _est_hex(fond):
		return {"ok": false, "resultat": {}, "error": "couleur fond invalide : " + fond}
	var gris_fond: int = _gris(fond)
	var texte: String = "#ffffff"
	if gris_fond > 127:
		texte = "#000000"
	return {"ok": true, "resultat": {"texte": texte, "fond": fond}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verdict(texte: String, fond: String) -> Dictionary", "suggestion(fond: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "contrastkit", "version": "1.3", "classe": "ContrastKit", "fichiers": ["addons/mandelkrafter/ai/core/contrast.gd", "tests/contrast_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ContrastKit = ContrastKit.new()
	var v1: Dictionary = k.verdict("#000000", "#ffffff")
	resultats.append({"nom": "ratio_noir_blanc", "ok": int(v1.get("resultat", {}).get("ratio", 0) * 100) == 25600 and bool(v1.get("resultat", {}).get("conforme", false))})
	var v2: Dictionary = k.verdict("#202020", "#ffffff")
	resultats.append({"nom": "couleur_validee", "ok": bool(v2.get("ok", false)) and bool(v2.get("resultat", {}).get("conforme", false))})
	var v3: Dictionary = k.verdict("zzz", "#ffffff")
	resultats.append({"nom": "hex_invalide", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = k.verdict("#777777", "#888888")
	resultats.append({"nom": "insuffisant", "ok": not bool(v4.get("resultat", {}).get("conforme", true))})
	var v5: Dictionary = k.suggestion("#eeeeee")
	resultats.append({"nom": "suggestion", "ok": (v5.get("resultat", {}).get("texte", "") as String) == "#000000"})
	var v6: Dictionary = k.verdict("#0a0a0a", "#050505")
	resultats.append({"nom": "noir_sur_noir", "ok": not bool(v6.get("resultat", {}).get("conforme", true))})
	var v7: Dictionary = k.verdict("#303030", "#ffffff")
	resultats.append({"nom": "seuil", "ok": bool(v7.get("resultat", {}).get("conforme", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
