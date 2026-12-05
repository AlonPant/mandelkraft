# ============================================================
# build_mandelkraft_inventguardkit.ps1 - MONOLITHE INVENTGUARD v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : detection d'inventions : references citees inexistantes
#        (fichiers, symboles, commandes), noms proches suggeres
#        via distance de Levenshtein bornee, rapport plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/invent_guard.gd   (InventGuard, class_name InventGuardKit)
#   - tests/invent_guard_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : inventguard_scan
# Commande : /inventguard
# Cles i18n : inventguard.titre, inventguard.invente, inventguard.suggestion, inventguard.rapport
# Ligne TOOL protocolkit/uidocs :
#   inventguard_scan(references) -> references existantes et inventees avec suggestion
# COMMANDS cmdkit : inventguard_scan ; menu ui : InventGuard
# BRANCHE DISPATCH (agentcorekit) :
#   var inventguard_path: String = "res://addons/mandelkrafter/ai/tools/invent_guard.gd"
#   if not ResourceLoader.exists(inventguard_path):
#       inventguard_path = ""
#   "inventguard_scan": if inventguard_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-inventguardkit
# title: Mandelkraft - InventGuard v1.4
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
		Write-Host "[INVENTGUARDKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[INVENTGUARDKIT] ecrit : $RelPath"
}

$core = @'
class_name InventGuardKit
extends RefCounted

# InventGuard : detection d'inventions. Un inventaire de noms
# existants est declare (fichiers, symboles, commandes) ; chaque
# reference citee est verifiee ; une reference inexistante est
# signalee avec, si possible, un nom proche suggere (distance de
# Levenshtein bornee). Jamais de correction automatique.

const PLAFOND_INVENTAIRE: int = 256
const PLAFOND_REFERENCES: int = 256
const TAILLE_NOM_MAX: int = 64
const DISTANCE_MAX: int = 2

var _inventaire: Array = []

func declare_inventaire(noms: Array) -> Dictionary:
	if noms.size() > PLAFOND_INVENTAIRE:
		return {"ok": false, "resultat": {}, "error": "inventaire trop grand"}
	for e in noms:
		if not (e is String):
			return {"ok": false, "resultat": {}, "error": "nom non textuel"}
		var nom: String = e as String
		if nom.length() < 1 or nom.length() > TAILLE_NOM_MAX:
			return {"ok": false, "resultat": {}, "error": "nom invalide"}
	_inventaire = noms
	return {"ok": true, "resultat": {"noms": noms.size()}, "error": ""}

func _distance(a: String, b: String) -> int:
	var n: int = a.length()
	var m: int = b.length()
	if n - m > DISTANCE_MAX or m - n > DISTANCE_MAX:
		return DISTANCE_MAX + 1
	var prec: Array = []
	for j in range(m + 1):
		prec.append(j)
	for i in range(1, n + 1):
		var cour: Array = [i]
		for j in range(1, m + 1):
			var cout: int = 1
			if a.substr(i - 1, 1) == b.substr(j - 1, 1):
				cout = 0
			var v: int = int(prec[j]) + 1
			var v2: int = int(cour[j - 1]) + 1
			var v3: int = int(prec[j - 1]) + cout
			if v2 < v:
				v = v2
			if v3 < v:
				v = v3
			cour.append(v)
		prec = cour
	return int(prec[m])

func _suggestion(ref: String) -> String:
	var meilleure: String = ""
	var dist_min: int = DISTANCE_MAX + 1
	for e in _inventaire:
		var nom: String = e as String
		var d: int = _distance(ref, nom)
		if d < dist_min:
			dist_min = d
			meilleure = nom
	if dist_min > DISTANCE_MAX:
		return ""
	return meilleure

func scan(references: Array) -> Dictionary:
	if references.size() > PLAFOND_REFERENCES:
		return {"ok": false, "resultat": {}, "error": "trop de references"}
	var existants: Array = []
	var inventes: Array = []
	for e in references:
		if not (e is String):
			return {"ok": false, "resultat": {}, "error": "reference non textuelle"}
		var ref: String = e as String
		if ref.length() < 1 or ref.length() > TAILLE_NOM_MAX:
			return {"ok": false, "resultat": {}, "error": "reference invalide"}
		if _inventaire.has(ref):
			existants.append(ref)
		else:
			inventes.append({"ref": ref, "suggestion": _suggestion(ref)})
	return {"ok": true, "resultat": {"existants": existants, "inventes": inventes, "total": references.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_inventaire(noms: Array) -> Dictionary", "scan(references: Array) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "inventguardkit", "version": "1.3", "classe": "InventGuardKit", "fichiers": ["addons/mandelkrafter/ai/tools/invent_guard.gd", "tests/invent_guard_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var g: InventGuardKit = InventGuardKit.new()
	var v1: Dictionary = g.declare_inventaire(["scope", "blocker", "waypoint"])
	resultats.append({"nom": "declare_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = g.declare_inventaire([""])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var s1: Dictionary = g.scan(["scope"])
	var s1_res: Dictionary = s1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "existant_ok", "ok": int(s1_res.get("total", 0)) == 1 and (s1_res.get("inventes", []) as Array).is_empty()})
	var s2: Dictionary = g.scan(["zzzzzzzzzzzz"])
	var s2_res: Dictionary = s2.get("resultat", {}) as Dictionary
	var inv2: Array = s2_res.get("inventes", []) as Array
	var sans_suggestion: bool = true
	if inv2.size() == 1:
		sans_suggestion = ((inv2[0] as Dictionary).get("suggestion", "x") as String) == ""
	resultats.append({"nom": "invente_sans_suggestion", "ok": sans_suggestion})
	var s3: Dictionary = g.scan(["scoep"])
	var s3_res: Dictionary = s3.get("resultat", {}) as Dictionary
	var inv3: Array = s3_res.get("inventes", []) as Array
	var avec_suggestion: bool = false
	if inv3.size() == 1:
		avec_suggestion = ((inv3[0] as Dictionary).get("suggestion", "") as String) == "scope"
	resultats.append({"nom": "invente_avec_suggestion", "ok": avec_suggestion})
	var vide: InventGuardKit = InventGuardKit.new()
	var s4: Dictionary = vide.scan(["scope"])
	var s4_res: Dictionary = s4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "inventaire_vide", "ok": (s4_res.get("inventes", []) as Array).size() == 1})
	var s5: Dictionary = g.scan(["scope", "blocker", "scoep"])
	var s5_res: Dictionary = s5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "scan_mixte", "ok": int(s5_res.get("total", 0)) == 3 and (s5_res.get("existants", []) as Array).size() == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour InventGuard (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var g: Object = load("res://addons/mandelkrafter/ai/tools/invent_guard.gd").new()
	g.declare_inventaire(["scope", "blocker", "waypoint"])
	return g

func _verifier_declare_ok() -> bool:
	var g: Object = _fabriquer()
	return g._inventaire.size() == 3

func _verifier_ref_invalide() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan([""])
	return not bool(v.get("ok", true))

func _verifier_existant_ok() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan(["scope"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("existants", []) as Array).size() == 1

func _verifier_invente_sans_suggestion() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan(["zzzzzzzzzzzz"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var inv: Array = res.get("inventes", []) as Array
	if inv.size() != 1:
		return false
	return ((inv[0] as Dictionary).get("suggestion", "x") as String) == ""

func _verifier_invente_avec_suggestion() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan(["scoep"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var inv: Array = res.get("inventes", []) as Array
	if inv.size() != 1:
		return false
	return ((inv[0] as Dictionary).get("suggestion", "") as String) == "scope"

func _verifier_inventaire_vide() -> bool:
	var g: Object = load("res://addons/mandelkrafter/ai/tools/invent_guard.gd").new()
	var v: Dictionary = g.scan(["scope"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("inventes", []) as Array).size() == 1

func _verifier_scan_plafonne() -> bool:
	var g: Object = _fabriquer()
	var refs: Array = []
	for i in range(300):
		refs.append("ref" + str(i))
	var v: Dictionary = g.scan(refs)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var g: Object = _fabriquer()
	var st: Dictionary = g.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare_ok", _verifier_declare_ok],
		["ref_invalide", _verifier_ref_invalide],
		["existant_ok", _verifier_existant_ok],
		["invente_sans_suggestion", _verifier_invente_sans_suggestion],
		["invente_avec_suggestion", _verifier_invente_avec_suggestion],
		["inventaire_vide", _verifier_inventaire_vide],
		["scan_plafonne", _verifier_scan_plafonne],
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
	print("inventguard_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/invent_guard.gd" $core
Write-FileUtf8 "tests/invent_guard_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/invent_guard.gd", "tests/invent_guard_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[INVENTGUARDKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[INVENTGUARDKIT] termine."
