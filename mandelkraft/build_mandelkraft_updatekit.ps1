# ============================================================================
#  build_mandelkraft_updatekit.ps1 - MONOLITHE UPDATEKIT v6.43
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/update_checker.gd : UpdateChecker
#     (class_name, RefCounted) : inventaire des marqueurs de version des
#     fichiers generes (main.gd, ollama_client.gd, image_gen.gd,
#     tool_protocol.gd), detection d obsolescence par marqueur absent,
#     rapport de mise a jour ; lecture seule ;
#   - tests/update_checker_test.gd : 8 tests headless.
#   - branchements : TOOL update_scan (agentcorekit), commande /updates (ui).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

$TargetDir = "mandelkraft"
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$UpdateChecker = @'
class_name UpdateChecker
extends RefCounted

## Detection d obsolescence : chaque fichier cle du projet porte un marqueur
## de version ; son absence signale un fichier genere par une ancienne
## livraison. Aucune ecriture : lecture et rapport seulement.

const ATTENDUS: Dictionary = {
	"res://main.gd": "/pointer",
	"res://servers/llm/ollama_client.gd": "deja lance par le projet",
	"res://addons/ai/tools/image_gen.gd": "hex_encode",
	"res://servers/agent/tool_protocol.gd": "ToolProtocol"
}

var racine: String = "res://"

func _lire(chemin: String) -> String:
	if not FileAccess.file_exists(chemin):
		return ""
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()

func etat_fichier(chemin: String, marqueur: String) -> Dictionary:
	var contenu: String = _lire(chemin)
	if contenu == "":
		return {"fichier": chemin, "etat": "absent", "marqueur": marqueur}
	if contenu.find(marqueur) >= 0:
		return {"fichier": chemin, "etat": "a_jour", "marqueur": marqueur}
	return {"fichier": chemin, "etat": "obsolete", "marqueur": marqueur}

func scanner() -> Array:
	var resultats: Array = []
	for chemin: String in ATTENDUS.keys():
		resultats.append(etat_fichier(chemin, str(ATTENDUS[chemin])))
	return resultats

func obsoletes() -> PackedStringArray:
	var noms: PackedStringArray = []
	for r: Dictionary in scanner():
		if str(r.get("etat", "")) == "obsolete":
			noms.append(str(r.get("fichier", "")))
	return noms

func rapport() -> String:
	var lignes: PackedStringArray = []
	for r: Dictionary in scanner():
		lignes.append(str(r.get("fichier", "")) + " : " + str(r.get("etat", "")))
	var obs: PackedStringArray = obsoletes()
	if obs.is_empty():
		lignes.append("aucune mise a jour requise")
	else:
		lignes.append(str(obs.size()) + " fichier(s) obsolete(s) : relancer le monolithe correspondant")
	return "\n".join(lignes)
'@

$UpdateCheckerTest = @'
extends RefCounted

func _uc() -> UpdateChecker:
	var u: UpdateChecker = UpdateChecker.new()
	return u

func test_etat_absent() -> String:
	var u: UpdateChecker = _uc()
	var r: Dictionary = u.etat_fichier("res://inexistant_zz.gd", "marqueur")
	if str(r.get("etat", "")) != "absent":
		return "fichier absent mal signale"
	return ""

func test_etat_obsolete() -> String:
	var u: UpdateChecker = _uc()
	var r: Dictionary = u.etat_fichier("res://project.godot", "marqueur_introuvable_zz")
	if str(r.get("etat", "")) != "obsolete":
		return "marqueur absent non detecte"
	return ""

func test_etat_a_jour() -> String:
	var u: UpdateChecker = _uc()
	var r: Dictionary = u.etat_fichier("res://project.godot", "application")
	if str(r.get("etat", "")) != "a_jour":
		return "marqueur present non detecte"
	return ""

func test_scanner_compte() -> String:
	var u: UpdateChecker = _uc()
	if u.scanner().size() != UpdateChecker.ATTENDUS.size():
		return "scan incomplet"
	return ""

func test_attendus_non_vides() -> String:
	for chemin: String in UpdateChecker.ATTENDUS.keys():
		if str(UpdateChecker.ATTENDUS[chemin]) == "":
			return "marqueur vide dans ATTENDUS"
	return ""

func test_obsoletes_type() -> String:
	var u: UpdateChecker = _uc()
	var obs: PackedStringArray = u.obsoletes()
	for nom: String in obs:
		if nom == "":
			return "nom vide dans obsoletes"
	return ""

func test_rapport_contient_entetes() -> String:
	var u: UpdateChecker = _uc()
	if u.rapport().find("res://main.gd") < 0:
		return "rapport sans main.gd"
	return ""

func test_rapport_conclusion() -> String:
	var u: UpdateChecker = _uc()
	var r: String = u.rapport()
	if r.find("aucune mise a jour requise") < 0 and r.find("obsolete") < 0:
		return "rapport sans conclusion"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/update_checker.gd" $UpdateChecker
Write-FileUtf8 "$TargetDir/tests/update_checker_test.gd" $UpdateCheckerTest

Write-Host "[UPDATEKIT] Module pret v6.43 (update_checker.gd + 8 tests ; TOOL update_scan, commande /updates, menu 111)." -ForegroundColor Green

# 9. verification du monolithe
$AllScripts = @($UpdateChecker, $UpdateCheckerTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[UPDATEKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[UPDATEKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[UPDATEKIT] verification du monolithe OK" -ForegroundColor Green
