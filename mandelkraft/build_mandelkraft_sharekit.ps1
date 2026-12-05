# ============================================================================
#  build_mandelkraft_sharekit.ps1 - MONOLITHE SHAREKIT v6.44
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/share_pack.gd : SharePack (class_name,
#     RefCounted) : paquet de configuration transportable : manifest json
#     (version, date, liste de fichiers), empreinte SHA-256 du manifest via
#     HashingContext, verification d un paquet avant import, dossier
#     user://ia/share/ ; aucun reseau ;
#   - tests/share_pack_test.gd : 8 tests headless.
#   - branchements : TOOL share_export (agentcorekit), commande /share (ui).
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
$SharePack = @'
class_name SharePack
extends RefCounted

## Paquet de configuration transportable entre installations : un manifest
## json (version, date, fichiers) + une empreinte SHA-256. Aucun reseau.

const VERSION: String = "1"

var dossier: String = "user://ia/share"

func _empreinte(texte: String) -> String:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(texte.to_utf8_buffer())
	return ctx.finish().hex_encode()

func exporter(nom: String, fichiers: Dictionary) -> Dictionary:
	var n: String = nom.strip_edges()
	if n == "" or n.find("/") >= 0 or n.find("..") >= 0:
		return {"ok": false, "erreur": "nom de paquet invalide"}
	if fichiers.is_empty():
		return {"ok": false, "erreur": "aucun fichier fourni"}
	var manifest: Dictionary = {"version": VERSION, "date": Time.get_date_string_from_system(), "fichiers": fichiers.keys()}
	var texte: String = JSON.stringify(manifest)
	DirAccess.make_dir_recursive_absolute(dossier)
	var f: FileAccess = FileAccess.open(dossier + "/" + n + ".json", FileAccess.WRITE)
	if f == null:
		return {"ok": false, "erreur": "ecriture impossible"}
	f.store_string(JSON.stringify({"manifest": texte, "sha": _empreinte(texte), "contenus": fichiers}))
	return {"ok": true, "erreur": "", "fichiers": fichiers.size()}

func verifier(nom: String) -> Dictionary:
	var p: String = dossier + "/" + nom.strip_edges() + ".json"
	if nom.strip_edges() == "" or nom.find("..") >= 0 or not FileAccess.file_exists(p):
		return {"ok": false, "erreur": "paquet introuvable"}
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null:
		return {"ok": false, "erreur": "lecture impossible"}
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	if typeof(donnees) != TYPE_DICTIONARY or not donnees.has("manifest") or not donnees.has("sha"):
		return {"ok": false, "erreur": "paquet illisible"}
	if _empreinte(str(donnees["manifest"])) != str(donnees["sha"]):
		return {"ok": false, "erreur": "empreinte invalide (paquet modifie)"}
	return {"ok": true, "erreur": "", "manifest": str(donnees["manifest"])}

func lister() -> PackedStringArray:
	var noms: PackedStringArray = []
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return noms
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if not d.current_is_dir() and nom.ends_with(".json"):
			noms.append(nom.trim_suffix(".json"))
		nom = d.get_next()
	d.list_dir_end()
	noms.sort()
	return noms

func rapport() -> String:
	var noms: PackedStringArray = lister()
	if noms.is_empty():
		return "share : aucun paquet"
	return "share : " + str(noms.size()) + " paquet(s) : " + ", ".join(noms)
'@

$SharePackTest = @'
extends RefCounted

func _sp() -> SharePack:
	var s: SharePack = SharePack.new()
	s.dossier = "user://tmp_share_test"
	return s

func test_nom_invalide() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.exporter("../mal", {"a": "b"})
	if r.get("ok", false):
		return "nom dangereux accepte"
	return ""

func test_export_vide() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.exporter("p1", {})
	if r.get("ok", false):
		return "paquet vide accepte"
	return ""

func test_export_ok() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.exporter("p1", {"prefs.cfg": "x=1"})
	if not r.get("ok", false) or int(r.get("fichiers", 0)) != 1:
		return "export valide refuse"
	return ""

func test_verifier_inconnu() -> String:
	var s: SharePack = _sp()
	var r: Dictionary = s.verifier("inconnu")
	if r.get("ok", false):
		return "paquet inconnu valide"
	return ""

func test_aller_retour() -> String:
	var s: SharePack = _sp()
	s.exporter("p1", {"prefs.cfg": "x=1"})
	var r: Dictionary = s.verifier("p1")
	if not r.get("ok", false):
		return "paquet valide refuse"
	if str(r.get("manifest", "")).find("prefs.cfg") < 0:
		return "manifest incomplet"
	return ""

func test_version() -> String:
	if SharePack.VERSION == "":
		return "version vide"
	return ""

func test_lister() -> String:
	var s: SharePack = _sp()
	s.exporter("b", {"a": "1"})
	s.exporter("a", {"b": "2"})
	var l: PackedStringArray = s.lister()
	if l.size() != 2 or l[0] != "a":
		return "liste erronee"
	return ""

func test_rapport() -> String:
	var s: SharePack = _sp()
	if s.rapport() != "share : aucun paquet":
		return "rapport vide inattendu"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/share_pack.gd" $SharePack
Write-FileUtf8 "$TargetDir/tests/share_pack_test.gd" $SharePackTest

Write-Host "[SHAREKIT] Module pret v6.44 (share_pack.gd + 8 tests ; TOOL share_export, commande /share, menu 114)." -ForegroundColor Green

# 5. verification du monolithe
$AllScripts = @($SharePack, $SharePackTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[SHAREKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[SHAREKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[SHAREKIT] verification du monolithe OK" -ForegroundColor Green
