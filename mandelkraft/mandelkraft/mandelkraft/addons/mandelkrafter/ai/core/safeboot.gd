class_name SafeBootKit
extends RefCounted

# SafeBoot : demarrage securise. Un etat declare (fichiers
# presents, version, quota) passe une liste de controles ; le
# verdict GO / NOGO est motive, le demarrage est journalise.

const VERSION_MINIMALE: String = "4.7"
const QUOTA_MAX: int = 1000

var _journal: Array = []

func _init() -> void:
	pass

func _version_ok(version: String) -> bool:
	if version.length() < 1:
		return false
	var morceaux_version: PackedStringArray = version.split(".")
	var morceaux_min: PackedStringArray = VERSION_MINIMALE.split(".")
	var i: int = 0
	while i < morceaux_version.size() and i < morceaux_min.size():
		if int(morceaux_version[i]) != int(morceaux_min[i]):
			return int(morceaux_version[i]) > int(morceaux_min[i])
		i += 1
	return morceaux_version.size() >= morceaux_min.size()

func verdict(etat: Dictionary) -> Dictionary:
	var motifs: Array = []
	var fichiers: Array = etat.get("fichiers", []) as Array
	if fichiers.is_empty():
		motifs.append("aucun fichier declare")
	var version: String = str(etat.get("version", ""))
	if not _version_ok(version):
		motifs.append("version incompatible : " + version)
	var quota: int = int(etat.get("quota", 0))
	if quota > QUOTA_MAX:
		motifs.append("quota depasse : " + str(quota))
	var go: bool = motifs.is_empty()
	_journal.append({"go": go, "motifs": motifs})
	while _journal.size() > 100:
		_journal.pop_front()
	return {"ok": true, "resultat": {"go": go, "motifs": motifs}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verdict(etat: Dictionary) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "safebootkit", "version": "1.3", "classe": "SafeBootKit", "fichiers": ["addons/mandelkrafter/ai/core/safeboot.gd", "tests/safeboot_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var s: SafeBootKit = SafeBootKit.new()
	var v1: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 100})
	resultats.append({"nom": "go", "ok": bool(v1.get("resultat", {}).get("go", false))})
	var v2: Dictionary = s.verdict({"fichiers": [], "version": "4.7", "quota": 100})
	resultats.append({"nom": "fichier_absent", "ok": not bool(v2.get("resultat", {}).get("go", true))})
	var v3: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.6", "quota": 100})
	var r3: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "version_incompatible", "ok": not bool(r3.get("go", true)) and int((r3.get("motifs", []) as Array).size()) == 1})
	var v4: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 2000})
	resultats.append({"nom": "quota_depasse", "ok": not bool(v4.get("resultat", {}).get("go", true))})
	var v5: Dictionary = s.verdict({"fichiers": [], "version": "4.0", "quota": 2000})
	resultats.append({"nom": "motifs_cumules", "ok": int((v5.get("resultat", {}).get("motifs", []) as Array).size()) == 3})
	resultats.append({"nom": "journal", "ok": int(s.journal().get("resultat", {}).get("entrees", 0)) == 5})
	var v6: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.7.1", "quota": 1000})
	resultats.append({"nom": "version_limite_ok", "ok": bool(v6.get("resultat", {}).get("go", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
