class_name DenylistKit
extends RefCounted

# DenyList : liste noire de motifs. Toute cible contenant un
# motif est refusee, avec le motif en cause. Journal plafonne
# des refus.

const PLAFOND_JOURNAL: int = 100

var _motifs: Array = []
var _journal: Array = []

func _init(motifs: Array = []) -> void:
	for m in motifs:
		ajoute(str(m))

func _est_motif_valide(motif: String) -> bool:
	return motif.length() >= 2 and motif.length() <= 64

func ajoute(motif: String) -> Dictionary:
	if not _est_motif_valide(motif):
		return {"ok": false, "resultat": {}, "error": "motif invalide : " + motif}
	if _motifs.find(motif) >= 0:
		return {"ok": false, "resultat": {}, "error": "deja present : " + motif}
	_motifs.append(motif)
	return {"ok": true, "resultat": {"taille": _motifs.size()}, "error": ""}

func retire(motif: String) -> Dictionary:
	var i: int = _motifs.find(motif)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "absent : " + motif}
	_motifs.remove_at(i)
	return {"ok": true, "resultat": {"taille": _motifs.size()}, "error": ""}

func verifie(cible: String) -> Dictionary:
	if cible.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cible vide"}
	for m in _motifs:
		var motif: String = str(m)
		if cible.find(motif) >= 0:
			_journal.append({"cible": cible, "motif": motif})
			while _journal.size() > PLAFOND_JOURNAL:
				_journal.pop_front()
			return {"ok": true, "resultat": {"autorise": false, "motif": motif}, "error": ""}
	return {"ok": true, "resultat": {"autorise": true, "motif": ""}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(motif: String) -> Dictionary", "retire(motif: String) -> Dictionary", "verifie(cible: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "denylistkit", "version": "1.3", "classe": "DenylistKit", "fichiers": ["addons/mandelkrafter/ai/core/denylist.gd", "tests/denylist_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var d: DenylistKit = DenylistKit.new(["secret", "admin"])
	var v1: Dictionary = d.verifie("lire secret.gd")
	resultats.append({"nom": "refuse_souschaine", "ok": not bool(v1.get("resultat", {}).get("autorise", true)) and (v1.get("resultat", {}).get("motif", "") as String) == "secret"})
	var v2: Dictionary = d.verifie("main.gd")
	resultats.append({"nom": "autorise_autre", "ok": bool(v2.get("resultat", {}).get("autorise", false))})
	var v3: Dictionary = d.ajoute("secret")
	resultats.append({"nom": "doublon", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = d.retire("inconnu")
	resultats.append({"nom": "retire_absent", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = d.ajoute("x")
	resultats.append({"nom": "motif_trop_court", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = d.verifie("")
	resultats.append({"nom": "cible_vide", "ok": not bool(v6.get("ok", true))})
	resultats.append({"nom": "journal", "ok": int(d.journal().get("resultat", {}).get("entrees", 0)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
