# ============================================================
# build_mandelkraft_waypointkit.ps1 - MONOLITHE WAYPOINT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : jalons : points de controle declares avec criteres
#        mesurables, franchissement horodate, alerte de jalon en
#        retard, historique plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/waypoint.gd         (Waypoint, class_name WaypointKit)
#   - tests/waypoint_test.gd      (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : waypoint_add, waypoint_check
# Commande : /waypoint
# Cles i18n : waypoint.titre, waypoint.add_ok, waypoint.franchi, waypoint.retard
# Ligne TOOL protocolkit/uidocs :
#   waypoint_add(nom, critere, echeance) -> declare un jalon
#   waypoint_check(nom, valeur) -> verifie le critere du jalon
# COMMANDS cmdkit : waypoint_add, waypoint_check ; menu ui : Waypoint
# BRANCHE DISPATCH (agentcorekit) :
#   var waypoint_path: String = "res://addons/mandelkrafter/ai/core/waypoint.gd"
#   if not ResourceLoader.exists(waypoint_path):
#       waypoint_path = ""
#   "waypoint_add": if waypoint_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-waypointkit
# title: Mandelkraft - Waypoint v1.4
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
		Write-Host "[WAYPOINTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[WAYPOINTKIT] ecrit : $RelPath"
}

$core = @'
class_name WaypointKit
extends RefCounted

# Waypoint : jalons horodes. Chaque jalon declare un critere
# mesurable (seuil minimum) et une echeance (secondes depuis
# l origine). Franchissement horodate, alerte de retard,
# historique plafonne. Horloge injectable.

const PLAFOND_JALONS: int = 64
const PLAFOND_HISTORIQUE: int = 100
const PLAFOND_SEUIL: int = 1000000

enum EtatJalon { ATTENTE, FRANCHI, RETARD }

var _horloge: Object
var _origine: float
var _jalons: Dictionary = {}
var _historique: Array = []

func _init(horloge: Object = null, origine: float = -1.0) -> void:
	_horloge = horloge
	if origine >= 0.0:
		_origine = origine
	else:
		_origine = Time.get_unix_time_from_system()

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

func add(nom: String, critere: String, seuil: float, echeance_s: float) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de jalon invalide"}
	if _jalons.size() >= PLAFOND_JALONS and not _jalons.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond de jalons atteint"}
	if critere.length() < 1 or critere.length() > 200:
		return {"ok": false, "resultat": {}, "error": "critere invalide"}
	if seuil < 0.0 or seuil > float(PLAFOND_SEUIL):
		return {"ok": false, "resultat": {}, "error": "seuil hors bornes"}
	if echeance_s <= 0.0 or echeance_s > 31536000.0:
		return {"ok": false, "resultat": {}, "error": "echeance hors bornes"}
	_jalons[nom] = {"critere": critere, "seuil": seuil, "echeance_s": echeance_s, "franchi": false, "horodatage": "", "valeur": 0.0}
	return {"ok": true, "resultat": {"nom": nom, "seuil": seuil, "echeance_s": echeance_s}, "error": ""}

func check(nom: String, valeur: float) -> Dictionary:
	if not _jalons.has(nom):
		return {"ok": false, "resultat": {}, "error": "jalon inconnu : " + nom}
	var jalon: Dictionary = _jalons[nom] as Dictionary
	if bool(jalon.get("franchi", true)):
		return {"ok": false, "resultat": {}, "error": "jalon deja franchi"}
	if valeur < 0.0 or valeur > float(PLAFOND_SEUIL):
		return {"ok": false, "resultat": {}, "error": "valeur hors bornes"}
	jalon["valeur"] = valeur
	if valeur >= float(jalon.get("seuil", 0.0)):
		jalon["franchi"] = true
		jalon["horodatage"] = str(_maintenant())
		_historique.append({"nom": nom, "horodatage": jalon["horodatage"], "valeur": valeur})
		while _historique.size() > PLAFOND_HISTORIQUE:
			_historique.pop_front()
		return {"ok": true, "resultat": {"franchi": true, "nom": nom}, "error": ""}
	return {"ok": true, "resultat": {"franchi": false, "nom": nom}, "error": ""}

func alertes_retard() -> Dictionary:
	var maintenant: float = _maintenant()
	var retard: Array = []
	for nom in _jalons.keys():
		var jalon: Dictionary = _jalons[nom] as Dictionary
		if not bool(jalon.get("franchi", true)):
			var ecoule: float = maintenant - _origine
			if ecoule > float(jalon.get("echeance_s", 0.0)):
				retard.append({"nom": nom, "ecoule_s": ecoule, "echeance_s": float(jalon.get("echeance_s", 0.0))})
	return {"ok": true, "resultat": {"retards": retard, "total": retard.size()}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(nom: String, critere: String, seuil: float, echeance_s: float) -> Dictionary", "check(nom: String, valeur: float) -> Dictionary", "alertes_retard() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "waypointkit", "version": "1.3", "classe": "WaypointKit", "fichiers": ["addons/mandelkrafter/ai/core/waypoint.gd", "tests/waypoint_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var w: WaypointKit = WaypointKit.new(horloge_factice, 0.0)
	var v1: Dictionary = w.add("jalon_a", "tests verts", 3.0, 100.0)
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = w.add("jalon invalide", "c", 1.0, 10.0)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = w.add("jalon_b", "c", -1.0, 10.0)
	resultats.append({"nom": "seuil_negatif_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = w.check("inconnu", 1.0)
	resultats.append({"nom": "jalon_inconnu_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = w.check("jalon_a", 2.0)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "sous_seuil_non_franchi", "ok": not bool(v5_res.get("franchi", true))})
	var v6: Dictionary = w.check("jalon_a", 3.0)
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "franchissement", "ok": bool(v6_res.get("franchi", false))})
	var v7: Dictionary = w.check("jalon_a", 4.0)
	resultats.append({"nom": "double_franchissement_refuse", "ok": not bool(v7.get("ok", true))})
	var h: Dictionary = w.historique()
	var h_res: Dictionary = h.get("resultat", {}) as Dictionary
	resultats.append({"nom": "historique_une_entree", "ok": int(h_res.get("entrees", 0)) == 1})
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
'@

$test = @'
extends SceneTree

# Harnais headless pour Waypoint (8 tests). Sans class_name. Sans reseau.

class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer(origine: float, maintenant: float) -> Object:
	return load("res://addons/mandelkrafter/ai/core/waypoint.gd").new(HorlogeFactice.new(maintenant), origine)

func _verifier_add() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var v: Dictionary = w.add("j1", "c", 1.0, 10.0)
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var v: Dictionary = w.add("", "c", 1.0, 10.0)
	return not bool(v.get("ok", true))

func _verifier_echeance_invalide() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var v: Dictionary = w.add("j1", "c", 1.0, 0.0)
	return not bool(v.get("ok", true))

func _verifier_franchissement() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	w.add("j1", "c", 5.0, 10.0)
	var v: Dictionary = w.check("j1", 5.0)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("franchi", false))

func _verifier_sous_seuil() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	w.add("j1", "c", 5.0, 10.0)
	var v: Dictionary = w.check("j1", 4.0)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("franchi", true))

func _verifier_double() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	w.add("j1", "c", 1.0, 10.0)
	w.check("j1", 1.0)
	var v: Dictionary = w.check("j1", 2.0)
	return not bool(v.get("ok", true))

func _verifier_retard() -> bool:
	var w: Object = _fabriquer(0.0, 100.0)
	w.add("j1", "c", 1.0, 10.0)
	var a: Dictionary = w.alertes_retard()
	var res: Dictionary = a.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 1

func _verifier_self_test() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var st: Dictionary = w.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add", _verifier_add],
		["nom_invalide", _verifier_nom_invalide],
		["echeance_invalide", _verifier_echeance_invalide],
		["franchissement", _verifier_franchissement],
		["sous_seuil", _verifier_sous_seuil],
		["double", _verifier_double],
		["retard", _verifier_retard],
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
	print("waypoint_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/waypoint.gd" $core
Write-FileUtf8 "tests/waypoint_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/waypoint.gd", "tests/waypoint_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[WAYPOINTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[WAYPOINTKIT] termine."
