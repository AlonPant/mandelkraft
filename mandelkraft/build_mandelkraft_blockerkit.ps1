# ============================================================
# build_mandelkraft_blockerkit.ps1 - MONOLITHE BLOCKER v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : blocages declares : tache bloquee avec cause,
#        responsable de deblocage, severite (mineur, majeur,
#        critique), delai d'attente plafonne, escalade
#        automatique, rapport des blocages ouverts.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/blocker.gd         (Blocker, class_name BlockerKit)
#   - tests/blocker_test.gd      (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : blocker_declare, blocker_list
# Commande : /blocker
# Cles i18n : blocker.titre, blocker.declare_ok, blocker.escalade, blocker.resolu
# Ligne TOOL protocolkit/uidocs :
#   blocker_declare(nom, cause, responsable, severite, delai_s) -> declare un blocage
#   blocker_list() -> blocages ouverts avec duree d'attente et escalades
# COMMANDS cmdkit : blocker_declare, blocker_list ; menu ui : Blocker
# BRANCHE DISPATCH (agentcorekit) :
#   var blocker_path: String = "res://addons/mandelkrafter/ai/core/blocker.gd"
#   if not ResourceLoader.exists(blocker_path):
#       blocker_path = ""
#   "blocker_declare": if blocker_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-blockerkit
# title: Mandelkraft - Blocker v1.4
# type: code
# language: powershell

param([switch]$Forcer)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

function Write-FileUtf8 {
	param([string]$RelPath, [string]$Content)
	$FullPath = Join-Path $TargetDir $RelPath
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path $Parent)) {
		New-Item -ItemType Directory -Path $Parent -Force | Out-Null
	}
	if ((Test-Path $FullPath) -and (-not $Forcer)) {
		Write-Host "[BLOCKERKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[BLOCKERKIT] ecrit : $RelPath"
}

$core = @'
class_name BlockerKit
extends RefCounted

# Blocker : blocages declares. Une tache bloquee porte une cause,
# un responsable de deblocage et une severite (mineur, majeur,
# critique). Duree d'attente calculee, escalade automatique au-dela
# du delai declare, historique plafonne. Horloge injectable.

const PLAFOND_BLOCAGES: int = 64
const PLAFOND_HISTORIQUE: int = 100
const SEVERITES: Array = ["mineur", "majeur", "critique"]

var _horloge: Object
var _blocages: Dictionary = {}
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func declare(nom: String, cause: String, responsable: String, severite: String, delai_s: float) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de blocage invalide"}
	if _blocages.has(nom):
		return {"ok": false, "resultat": {}, "error": "blocage deja declare : " + nom}
	if _blocages.size() >= PLAFOND_BLOCAGES:
		return {"ok": false, "resultat": {}, "error": "plafond de blocages atteint"}
	if cause.length() < 1 or cause.length() > 200:
		return {"ok": false, "resultat": {}, "error": "cause invalide"}
	if responsable.length() < 1 or responsable.length() > 32:
		return {"ok": false, "resultat": {}, "error": "responsable invalide"}
	if not SEVERITES.has(severite):
		return {"ok": false, "resultat": {}, "error": "severite inconnue : " + severite}
	if delai_s <= 0.0 or delai_s > 31536000.0:
		return {"ok": false, "resultat": {}, "error": "delai hors bornes"}
	_blocages[nom] = {"cause": cause, "responsable": responsable, "severite": severite, "delai_s": delai_s, "debut": _maintenant()}
	return {"ok": true, "resultat": {"nom": nom, "severite": severite}, "error": ""}

func list() -> Dictionary:
	var maintenant: float = _maintenant()
	var ouverts: Array = []
	var escalades: Array = []
	for nom in _blocages.keys():
		var b: Dictionary = _blocages[nom] as Dictionary
		var attente: float = maintenant - float(b.get("debut", 0.0))
		if attente > float(b.get("delai_s", 0.0)):
			escalades.append(nom)
		ouverts.append({"nom": nom, "severite": b.get("severite", ""), "attente_s": attente})
	return {"ok": true, "resultat": {"ouverts": ouverts, "escalades": escalades, "total": ouverts.size()}, "error": ""}

func resoudre(nom: String) -> Dictionary:
	if not _blocages.has(nom):
		return {"ok": false, "resultat": {}, "error": "blocage inconnu : " + nom}
	var b: Dictionary = _blocages[nom] as Dictionary
	var duree: float = _maintenant() - float(b.get("debut", 0.0))
	_historique.append({"nom": nom, "duree_s": duree, "severite": b.get("severite", "")})
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	_blocages.erase(nom)
	return {"ok": true, "resultat": {"nom": nom, "duree_s": duree}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare(nom: String, cause: String, responsable: String, severite: String, delai_s: float) -> Dictionary", "list() -> Dictionary", "resoudre(nom: String) -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "blockerkit", "version": "1.3", "classe": "BlockerKit", "fichiers": ["addons/mandelkrafter/ai/core/blocker.gd", "tests/blocker_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge: Object = _FabriqueHorloge.new(1000.0)
	var b: BlockerKit = BlockerKit.new(horloge)
	var v1: Dictionary = b.declare("bloq_a", "dependance absente", "jules", "mineur", 200.0)
	resultats.append({"nom": "declare_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = b.declare("b invalide", "c", "j", "mineur", 10.0)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = b.declare("bloq_b", "c", "j", "grave", 10.0)
	resultats.append({"nom": "severite_inconnue_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = b.declare("bloq_a", "c", "j", "mineur", 10.0)
	resultats.append({"nom": "doublon_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = b.declare("bloq_e", "silence", "jules", "critique", 10.0)
	horloge.avancer(100.0)
	var l: Dictionary = b.list()
	var l_res: Dictionary = l.get("resultat", {}) as Dictionary
	var escalades: Array = l_res.get("escalades", []) as Array
	resultats.append({"nom": "escalade_apres_delai", "ok": bool(v5.get("ok", false)) and escalades.size() == 1})
	var v6: Dictionary = b.resoudre("bloq_a")
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "resoudre_duree", "ok": float(v6_res.get("duree_s", 0.0)) == 100.0})
	b.resoudre("bloq_e")
	var v7: Dictionary = b.list()
	var v7_res: Dictionary = v7.get("resultat", {}) as Dictionary
	resultats.append({"nom": "liste_vide_apres_resolution", "ok": int(v7_res.get("total", 1)) == 0})
	var h: Dictionary = b.historique()
	var h_res: Dictionary = h.get("resultat", {}) as Dictionary
	resultats.append({"nom": "historique_deux_entrees", "ok": int(h_res.get("entrees", 0)) == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class _FabriqueHorloge:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t
	func avancer(delta: float) -> void:
		_t += delta
'@

$test = @'

extends SceneTree

# Harnais headless pour Blocker (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t
	func avancer(delta: float) -> void:
		_t += delta

func _fabriquer(maintenant: float) -> Object:
	return load("res://addons/mandelkrafter/ai/core/blocker.gd").new(HorlogeFactice.new(maintenant))

func _verifier_declare() -> bool:
	var b: Object = _fabriquer(1.0)
	var v: Dictionary = b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var b: Object = _fabriquer(1.0)
	var v: Dictionary = b.declare("", "cause", "jules", "mineur", 60.0)
	return not bool(v.get("ok", true))

func _verifier_severite_invalide() -> bool:
	var b: Object = _fabriquer(1.0)
	var v: Dictionary = b.declare("bloq_a", "cause", "jules", "grave", 60.0)
	return not bool(v.get("ok", true))

func _verifier_doublon() -> bool:
	var b: Object = _fabriquer(1.0)
	b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	var v: Dictionary = b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	return not bool(v.get("ok", true))

func _verifier_liste_escalade() -> bool:
	var horloge: HorlogeFactice = HorlogeFactice.new(1.0)
	var b: Object = load("res://addons/mandelkrafter/ai/core/blocker.gd").new(horloge)
	b.declare("bloq_a", "cause", "jules", "critique", 10.0)
	horloge.avancer(100.0)
	var l: Dictionary = b.list()
	var res: Dictionary = l.get("resultat", {}) as Dictionary
	var escalades: Array = res.get("escalades", []) as Array
	return int(res.get("total", 0)) == 1 and escalades.size() == 1

func _verifier_resoudre() -> bool:
	var b: Object = _fabriquer(1.0)
	b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	var v: Dictionary = b.resoudre("bloq_a")
	return bool(v.get("ok", false))

func _verifier_historique() -> bool:
	var b: Object = _fabriquer(1.0)
	b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	b.resoudre("bloq_a")
	var h: Dictionary = b.historique()
	var res: Dictionary = h.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var b: Object = _fabriquer(1.0)
	var st: Dictionary = b.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["severite_invalide", _verifier_severite_invalide],
		["doublon", _verifier_doublon],
		["liste_escalade", _verifier_liste_escalade],
		["resoudre", _verifier_resoudre],
		["historique", _verifier_historique],
		["self_test", _verifier_self_test],
	]
	var echecs: int = 0
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("blocker_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/blocker.gd" $core
Write-FileUtf8 "tests/blocker_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/blocker.gd", "tests/blocker_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[BLOCKERKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[BLOCKERKIT] termine."
