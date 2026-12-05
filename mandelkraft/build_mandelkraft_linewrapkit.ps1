# ============================================================
# build_mandelkraft_linewrapkit.ps1 - MONOLITHE LINEWRAP v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : retour a la ligne automatique : decoupe un texte en
#        lignes de largeur maximale en cassant aux espaces, mots
#        plus longs que la largeur coupes, compte de lignes,
#        largeur validee.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/line_wrap.gd    (LineWrap, class_name LinewrapKit)
#   - tests/line_wrap_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : linewrap_decoupe, linewrap_compte
# Commande : /linewrap
# Cles i18n : linewrap.titre, linewrap.largeur, linewrap.lignes, linewrap.mot_long
# Ligne TOOL protocolkit/uidocs :
#   linewrap_decoupe(texte, largeur) -> lignes repliees
#   linewrap_compte(texte, largeur) -> nombre de lignes apres repli
# COMMANDS cmdkit : linewrap_decoupe, linewrap_compte ; menu ui : LineWrap
# BRANCHE DISPATCH (agentcorekit) :
#   var linewrap_path: String = "res://addons/mandelkrafter/ai/core/line_wrap.gd"
#   if not ResourceLoader.exists(linewrap_path):
#       linewrap_path = ""
#   "linewrap_decoupe": if linewrap_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-linewrapkit
# title: Mandelkraft - LineWrap v1.4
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
		Write-Host "[LINEWRAPKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[LINEWRAPKIT] ecrit : $RelPath"
}

$core = @'
class_name LinewrapKit
extends RefCounted

# LineWrap : retour a la ligne automatique. Le texte est replie
# a une largeur maximale en cassant de preference aux espaces ;
# un mot plus long que la largeur est coupe. Lignes vides
# conservees comme separateurs.

func _init() -> void:
	pass

func _replie_ligne(ligne: String, largeur: int) -> Array:
	var sorties: Array = []
	var courante: String = ""
	var mots: PackedStringArray = ligne.split(" ")
	for m in mots:
		var mot: String = m
		while mot.length() > largeur:
			if courante.length() > 0:
				sorties.append(courante)
				courante = ""
			sorties.append(mot.substr(0, largeur))
			mot = mot.substr(largeur)
		if courante.length() == 0:
			courante = mot
		elif courante.length() + 1 + mot.length() <= largeur:
			courante += " " + mot
		else:
			sorties.append(courante)
			courante = mot
	sorties.append(courante)
	return sorties

func decoupe(texte: String, largeur: int) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	if largeur < 4 or largeur > 200:
		return {"ok": false, "resultat": {}, "error": "largeur invalide : " + str(largeur)}
	var sorties: Array = []
	var lignes: PackedStringArray = texte.split("\n")
	var premiere: bool = true
	for l in lignes:
		if not premiere:
			sorties.append("")
		var morceaux: Array = _replie_ligne(l, largeur)
		for m in morceaux:
			sorties.append(m)
		premiere = false
	return {"ok": true, "resultat": {"lignes": sorties, "total": sorties.size()}, "error": ""}

func compte(texte: String, largeur: int) -> Dictionary:
	var v: Dictionary = decoupe(texte, largeur)
	if not bool(v.get("ok", true)):
		return v
	return {"ok": true, "resultat": {"total": int(v.get("resultat", {}).get("total", 0))}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["decoupe(texte: String, largeur: int) -> Dictionary", "compte(texte: String, largeur: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "linewrapkit", "version": "1.3", "classe": "LinewrapKit", "fichiers": ["addons/mandelkrafter/ai/core/line_wrap.gd", "tests/line_wrap_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LinewrapKit = LinewrapKit.new()
	var v1: Dictionary = k.decoupe("un deux trois quatre", 8)
	var lignes: Array = v1.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "replie_aux_espaces", "ok": str(lignes[0]) == "un deux" and int(v1.get("resultat", {}).get("total", 0)) == 2})
	var v2: Dictionary = k.decoupe("abcdefghij", 4)
	var lignes2: Array = v2.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "mot_coupe", "ok": str(lignes2[0]) == "abcd" and str(lignes2[1]) == "efgh" and str(lignes2[2]) == "ij"})
	var v3: Dictionary = k.decoupe("a\n\nb", 10)
	resultats.append({"nom": "ligne_vide", "ok": int(v3.get("resultat", {}).get("total", 0)) == 4})
	var v4: Dictionary = k.decoupe("texte", 2)
	resultats.append({"nom": "largeur_invalide", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = k.compte("un deux trois quatre", 8)
	resultats.append({"nom": "compte", "ok": int(v5.get("resultat", {}).get("total", 0)) == 2})
	var v6: Dictionary = k.decoupe("court", 10)
	resultats.append({"nom": "une_seule_ligne", "ok": int(v6.get("resultat", {}).get("total", 0)) == 1})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.decoupe("", 10).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour LineWrap (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/line_wrap.gd").new()

func _verifier_replie_aux_espaces() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("un deux trois quatre", 8)
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]) == "un deux" and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_mot_coupe() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("abcdefghij", 4)
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]) == "abcd" and str(lignes[1]) == "efgh" and str(lignes[2]) == "ij"

func _verifier_ligne_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("a\n\nb", 10)
	return int(v.get("resultat", {}).get("total", 0)) == 4

func _verifier_largeur_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("texte", 2)
	return not bool(v.get("ok", true))

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compte("un deux trois quatre", 8)
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_une_seule_ligne() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("court", 10)
	return int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.decoupe("", 10)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["replie_aux_espaces", _verifier_replie_aux_espaces],
		["mot_coupe", _verifier_mot_coupe],
		["ligne_vide", _verifier_ligne_vide],
		["largeur_invalide", _verifier_largeur_invalide],
		["compte", _verifier_compte],
		["une_seule_ligne", _verifier_une_seule_ligne],
		["texte_vide", _verifier_texte_vide],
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
	print("linewrap_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/line_wrap.gd" $core
Write-FileUtf8 "tests/line_wrap_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/line_wrap.gd", "tests/line_wrap_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[LINEWRAPKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[LINEWRAPKIT] termine."
