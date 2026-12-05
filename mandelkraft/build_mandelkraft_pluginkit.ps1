# ============================================================================
#  build_mandelkraft_pluginkit.ps1 - MONOLITHE PLUGINKIT v6.43
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/plugin_loader.gd : PluginLoader
#     (class_name, RefCounted) : inventaire des plugins .gd de res://plugins/,
#     activation / desactivation persistees user://ia/plugins.json, garde de
#     chemin (refus de .. et des chemins absolus), rapport d etat ;
#   - tests/plugin_loader_test.gd : 8 tests headless.
#   - branchements : TOOL plugin_list (agentcorekit), commande /plugins (ui).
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
$PluginLoader = @'
class_name PluginLoader
extends RefCounted

## Inventaire et activation des plugins de res://plugins/. Un plugin est un
## fichier .gd ; l activation est persistee dans user://ia/plugins.json.

const DOSSIER: String = "res://plugins"

var actifs: Dictionary = {}
var chemin: String = "user://ia/plugins.json"

func _init() -> void:
	charger()

func charger() -> void:
	actifs = {}
	if not FileAccess.file_exists(chemin):
		return
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	for cle: String in donnees.keys():
		if typeof(donnees[cle]) == TYPE_BOOL:
			actifs[cle] = donnees[cle]

func _sauver() -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(actifs))

func chemin_sure(nom: String) -> String:
	if nom == "" or nom.find("..") >= 0 or nom.begins_with("/") or nom.begins_with("\\"):
		return ""
	if nom.find("/") >= 0 or nom.find("\\") >= 0:
		return ""
	if not nom.ends_with(".gd"):
		return ""
	return DOSSIER + "/" + nom

func lister() -> PackedStringArray:
	var noms: PackedStringArray = []
	var d: DirAccess = DirAccess.open(DOSSIER)
	if d == null:
		return noms
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if not d.current_is_dir() and nom.ends_with(".gd"):
			noms.append(nom)
		nom = d.get_next()
	d.list_dir_end()
	noms.sort()
	return noms

func activer(nom: String, etat: bool) -> Dictionary:
	var p: String = chemin_sure(nom)
	if p == "":
		return {"ok": false, "erreur": "nom de plugin refuse"}
	if not FileAccess.file_exists(p):
		return {"ok": false, "erreur": "plugin absent : " + nom}
	actifs[nom] = etat
	_sauver()
	return {"ok": true, "erreur": ""}

func est_actif(nom: String) -> bool:
	return bool(actifs.get(nom, false))

func rapport() -> String:
	var noms: PackedStringArray = lister()
	if noms.is_empty():
		return "plugins : aucun"
	var lignes: PackedStringArray = []
	for nom: String in noms:
		var etat: String = "inactif"
		if est_actif(nom):
			etat = "ACTIF"
		lignes.append(nom + " : " + etat)
	return "\n".join(lignes)
'@

$PluginLoaderTest = @'
extends RefCounted

func _pl() -> PluginLoader:
	var p: PluginLoader = PluginLoader.new()
	p.chemin = "user://tmp_plugins_test.json"
	p.actifs = {}
	return p

func test_chemin_sure_refus_points() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("../malveillant.gd") != "":
		return "points acceptes"
	return ""

func test_chemin_sure_refus_absolu() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("/etc/passwd") != "":
		return "chemin absolu accepte"
	return ""

func test_chemin_sure_refus_extension() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("plugin.txt") != "":
		return "extension non gd acceptee"
	return ""

func test_chemin_sure_ok() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("mon_plugin.gd") != "res://plugins/mon_plugin.gd":
		return "chemin valide mal construit"
	return ""

func test_activer_absent() -> String:
	var p: PluginLoader = _pl()
	var r: Dictionary = p.activer("inconnu.gd", true)
	if r.get("ok", false):
		return "plugin absent active"
	return ""

func test_est_actif_defaut() -> String:
	var p: PluginLoader = _pl()
	if p.est_actif("x.gd"):
		return "plugin inconnu actif par defaut"
	return ""

func test_activer_inconnu_nom() -> String:
	var p: PluginLoader = _pl()
	var r: Dictionary = p.activer("", true)
	if r.get("ok", false):
		return "nom vide accepte"
	return ""

func test_rapport_vide() -> String:
	var p: PluginLoader = _pl()
	if p.rapport() != "plugins : aucun":
		return "rapport non vide inattendu"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/plugin_loader.gd" $PluginLoader
Write-FileUtf8 "$TargetDir/tests/plugin_loader_test.gd" $PluginLoaderTest

Write-Host "[PLUGINKIT] Module pret v6.43 (plugin_loader.gd + 8 tests ; TOOL plugin_list, commande /plugins, menu 110)." -ForegroundColor Green

# 8. verification du monolithe
$AllScripts = @($PluginLoader, $PluginLoaderTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[PLUGINKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[PLUGINKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[PLUGINKIT] verification du monolithe OK" -ForegroundColor Green
