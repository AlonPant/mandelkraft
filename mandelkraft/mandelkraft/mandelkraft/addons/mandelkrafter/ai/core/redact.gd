class_name RedactKit
extends RefCounted

# Redact : anonymisation d un texte. Les motifs sensibles sont
# remplaces par des jetons << JETON_n >> ; la table de
# correspondance permet la restauration. Plafond de jetons
# distincts par instance.

const PLAFOND_JETONS: int = 50
const MOTIFS: Array = ["[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+", "sk-[A-Za-z0-9]{8,}", "AKIA[A-Z0-9]{12,}", "Bearer [A-Za-z0-9._-]{8,}"]

var _correspondances: Dictionary = {}
var _compteur: int = 0

func _init() -> void:
	pass

func redige(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var sortie: String = texte
	var total: int = 0
	for m in MOTIFS:
		var regex: RegEx = RegEx.new()
		regex.compile(str(m))
		var trouves: Array = regex.search_all(sortie)
		var i: int = trouves.size() - 1
		while i >= 0:
			var trouve: RegExMatch = trouves[i] as RegExMatch
			var valeur: String = trouve.get_string()
			var jeton: String = str(_correspondances.get(valeur, ""))
			if jeton.length() < 1:
				if _correspondances.size() >= PLAFOND_JETONS:
					break
				_compteur += 1
				jeton = "<<JETON_" + str(_compteur) + ">>"
				_correspondances[valeur] = jeton
			sortie = sortie.substr(0, trouve.get_start()) + jeton + sortie.substr(trouve.get_start() + valeur.length())
			total += 1
			i -= 1
	return {"ok": true, "resultat": {"texte": sortie, "masques": total, "jetons": _correspondances.size()}, "error": ""}

func restaure(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var sortie: String = texte
	for valeur in _correspondances.keys():
		var jeton: String = str(_correspondances[valeur])
		sortie = sortie.replace(jeton, str(valeur))
	return {"ok": true, "resultat": {"texte": sortie}, "error": ""}

func reinitialise() -> void:
	_correspondances.clear()
	_compteur = 0

func aide() -> Array:
	var methodes: Array = ["redige(texte: String) -> Dictionary", "restaure(texte: String) -> Dictionary", "reinitialise() -> void", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "redactkit", "version": "1.3", "classe": "RedactKit", "fichiers": ["addons/mandelkrafter/ai/core/redact.gd", "tests/redact_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var r: RedactKit = RedactKit.new()
	var v1: Dictionary = r.redige("ecrire a jules@exemple.com merci")
	var t1: String = v1.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "email_masque", "ok": t1.find("@") < 0 and t1.find("<<JETON_") >= 0})
	var v2: Dictionary = r.redige("cle sk-abcdef12345678 fin")
	var t2: String = v2.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "cle_masquee", "ok": t2.find("sk-") < 0})
	var v3: Dictionary = r.restaure(t1)
	var t3: String = v3.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "restaure", "ok": t3.find("jules@exemple.com") >= 0})
	var v4: Dictionary = r.redige("rien a signaler")
	var r4: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "aucun_motif", "ok": (r4.get("texte", "x") as String) == "rien a signaler" and int(r4.get("masques", 1)) == 0})
	var v5: Dictionary = r.redige("a x@y.com b z@w.com")
	resultats.append({"nom": "jetons_distincts", "ok": int(v5.get("resultat", {}).get("jetons", 0)) == 4})
	resultats.append({"nom": "texte_vide", "ok": not bool(r.redige("").get("ok", true))})
	var p: RedactKit = RedactKit.new()
	var gros: String = ""
	for i in range(60):
		gros += " u" + str(i) + "@mail.com"
	var vp: Dictionary = p.redige(gros)
	resultats.append({"nom": "plafond", "ok": int(vp.get("resultat", {}).get("jetons", 99)) == 50})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
