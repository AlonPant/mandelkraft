# ============================================================
# build_mandelkraft_contrastkit.ps1 - MONOLITHE CONTRAST v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : contraste accessible : niveaux de gris des couleurs
#        texte et fond, ratio de contraste simplifie, verdict
#        conforme (ratio >= 4.5), suggestion de niveau de gris
#        oppose, valeurs hexadecimales validees.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/contrast.gd    (Contrast, class_name ContrastKit)
#   - tests/contrast_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : contrast_verdict, contrast_suggestion
# Commande : /contrast
# Cles i18n : contrast.titre, contrast.conforme, contrast.insuffisant, contrast.ratio
# Ligne TOOL protocolkit/uidocs :
#   contrast_verdict(texte, fond) -> verdict (ratio, conforme)
#   contrast_suggestion(fond) -> niveau de gris texte suggere
# COMMANDS cmdkit : contrast_verdict, contrast_suggestion ; menu ui : Contrast
# BRANCHE DISPATCH (agentcorekit) :
#   var contrast_path: String = "res://addons/mandelkrafter/ai/core/contrast.gd"
#   if not ResourceLoader.exists(contrast_path):
#       contrast_path = ""
#   "contrast_verdict": if contrast_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-contrastkit
# title: Mandelkraft - Contrast v1.4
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
		Write-Host "[CONTRASTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[CONTRASTKIT] ecrit : $RelPath"
}

$core = @'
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
'@

$test = @'

extends SceneTree

# Harnais headless pour Contrast (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/contrast.gd").new()

func _verifier_ratio_noir_blanc() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#000000", "#ffffff")
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_couleur_validee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#808080", "#ffffff")
	return bool(v.get("ok", false))

func _verifier_hex_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("zzz", "#ffffff")
	return not bool(v.get("ok", true))

func _verifier_insuffisant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#777777", "#888888")
	return not bool(v.get("resultat", {}).get("conforme", true))

func _verifier_suggestion() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.suggestion("#eeeeee")
	return (v.get("resultat", {}).get("texte", "") as String) == "#000000"

func _verifier_noir_sur_noir() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#0a0a0a", "#050505")
	return not bool(v.get("resultat", {}).get("conforme", true))

func _verifier_seuil() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#303030", "#ffffff")
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ratio_noir_blanc", _verifier_ratio_noir_blanc],
		["couleur_validee", _verifier_couleur_validee],
		["hex_invalide", _verifier_hex_invalide],
		["insuffisant", _verifier_insuffisant],
		["suggestion", _verifier_suggestion],
		["noir_sur_noir", _verifier_noir_sur_noir],
		["seuil", _verifier_seuil],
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
	print("contrast_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/contrast.gd" $core
Write-FileUtf8 "tests/contrast_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/contrast.gd", "tests/contrast_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[CONTRASTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[CONTRASTKIT] termine."
