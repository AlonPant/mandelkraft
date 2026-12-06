class_name LeakScanKit
extends RefCounted

# LeakScan : detection de fuites dans un texte. Motifs surveilles :
# cle d api, email, chemin prive, jeton porteur. Score de risque
# par correspondance, rapport tronque (jamais la valeur complete).

const SEUIL_RISQUE: int = 3
const RAPPORT_MAX: int = 5

var _motifs: Array = []

func _init() -> void:
	_motifs.append({"nom": "cle_api", "regex": "sk-[A-Za-z0-9]{8,}", "risque": 3})
	_motifs.append({"nom": "email", "regex": "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+", "risque": 1})
	_motifs.append({"nom": "jeton_porteur", "regex": "Bearer [A-Za-z0-9._-]{8,}", "risque": 3})
	_motifs.append({"nom": "chemin_prive", "regex": "/home/[a-zA-Z0-9_]+/[a-zA-Z0-9_./-]+", "risque": 2})

func motifs() -> Dictionary:
	var noms: Array = []
	for m in _motifs:
		noms.append(str((m as Dictionary).get("nom", "")))
	return {"ok": true, "resultat": {"noms": noms}, "error": ""}

func scan(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var correspondances: Array = []
	var score: int = 0
	for m in _motifs:
		var def: Dictionary = m as Dictionary
		var regex: RegEx = RegEx.new()
		regex.compile(str(def.get("regex", "")))
		var trouves: Array = regex.search_all(texte)
		for t in trouves:
			var trouve: RegExMatch = t as RegExMatch
			var valeur: String = trouve.get_string()
			var extrait: String = valeur.substr(0, 4) + "..."
			score += int(def.get("risque", 0))
			correspondances.append({"motif": str(def.get("nom", "")), "extrait": extrait, "position": trouve.get_start()})
	var propre: bool = correspondances.is_empty()
	var rapport: Array = []
	var i: int = 0
	for c in correspondances:
		if i >= RAPPORT_MAX:
			break
		rapport.append(c)
		i += 1
	return {"ok": true, "resultat": {"propre": propre, "score": score, "total": correspondances.size(), "rapport": rapport}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["motifs() -> Dictionary", "scan(texte: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "leakscankit", "version": "1.3", "classe": "LeakScanKit", "fichiers": ["addons/mandelkrafter/ai/core/leakscan.gd", "tests/leakscan_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LeakScanKit = LeakScanKit.new()
	var v1: Dictionary = k.scan("ma cle est sk-abcdef12345678 ok")
	resultats.append({"nom": "detecte_cle", "ok": not bool(v1.get("resultat", {}).get("propre", true)) and int(v1.get("resultat", {}).get("score", 0)) >= 3})
	var v2: Dictionary = k.scan("ecrire a jules@exemple.com")
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "detecte_email", "ok": not bool(r2.get("propre", true)) and int(r2.get("score", 0)) == 1})
	var v3: Dictionary = k.scan("voir /home/jules/projet/main.gd")
	resultats.append({"nom": "detecte_chemin", "ok": not bool(v3.get("resultat", {}).get("propre", true))})
	var v4: Dictionary = k.scan("rien a signaler ici")
	resultats.append({"nom": "texte_propre", "ok": bool(v4.get("resultat", {}).get("propre", false)) and int(v4.get("resultat", {}).get("score", 1)) == 0})
	var v5: Dictionary = k.scan("cle sk-aaaaaaaa11111111 et sk-bbbbbbbb22222222 et sk-cccccccc33333333")
	resultats.append({"nom": "score", "ok": int(v5.get("resultat", {}).get("score", 0)) == 9})
	var gros: String = ""
	for i in range(8):
		gros += " u" + str(i) + "@mail.com"
	var v6: Dictionary = k.scan(gros)
	resultats.append({"nom": "rapport_tronque", "ok": int(v6.get("resultat", {}).get("total", 0)) == 8 and int((v6.get("resultat", {}).get("rapport", []) as Array).size()) == 5})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.scan("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
