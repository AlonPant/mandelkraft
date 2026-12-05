# ============================================================================
#  build_mandelkraft_rollkit-v6-50.ps1 - MONOLITHE ROLLKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 4) :
#   - addons/mandelkrafter/ai/core/rolling_stats.gd : RollingStats
#     (class_name, RefCounted) : statistiques glissantes sans allocation :
#     anneau de valeurs pre-alloue (1024 max, fenetre reglable 2-1024),
#     enregistrer O(1), moyenne / ecart-type / min / max calcules en une
#     seconde passe bornee par la fenetre, aucune liste intermediaire ;
#   - tests/rolling_stats_test.gd : 9 tests headless.
#   - branchements : TOOL roll_stats (agentcorekit), commande /roll
#     (ui), menu 152.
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
$RollingStats = @'
class_name RollingStats
extends RefCounted

## Statistiques glissantes sans allocation. Les valeurs vivent dans un
## anneau pre-alloue : enregistrer n alloue rien, ecrase la plus ancienne
## quand la fenetre est pleine. Moyenne, ecart-type, min et max sont
## calcules en une seconde passe bornee par la fenetre : aucune liste
## intermediaire, aucun objet alloue.

const MAX_FENETRE: int = 1024

var _valeurs: PackedFloat64Array = PackedFloat64Array()
var _tete: int = 0
var _nb: int = 0
var _fenetre: int = 64

func _init(fenetre: int = 64) -> void:
	_fenetre = clampi(fenetre, 2, MAX_FENETRE)
	_valeurs.resize(_fenetre)
	for i: int in range(_fenetre):
		_valeurs[i] = 0.0

func enregistrer(v: float) -> void:
	## enregistre une valeur O(1) (ecrasement de la plus ancienne).
	_valeurs[_tete] = clampf(v, -1000000000.0, 1000000000.0)
	_tete = (_tete + 1) % _fenetre
	if _nb < _fenetre:
		_nb += 1

func moyenne() -> float:
	if _nb == 0:
		return 0.0
	var somme: float = 0.0
	for i: int in range(_nb):
		somme += _valeurs[i]
	return somme / float(_nb)

func ecart_type() -> float:
	## ecart-type de population sur la fenetre courante.
	if _nb == 0:
		return 0.0
	var m: float = moyenne()
	var somme: float = 0.0
	for i: int in range(_nb):
		var d: float = _valeurs[i] - m
		somme += d * d
	return sqrt(somme / float(_nb))

func min_v() -> float:
	if _nb == 0:
		return 0.0
	var m: float = _valeurs[0]
	for i: int in range(1, _nb):
		if _valeurs[i] < m:
			m = _valeurs[i]
	return m

func max_v() -> float:
	if _nb == 0:
		return 0.0
	var m: float = _valeurs[0]
	for i: int in range(1, _nb):
		if _valeurs[i] > m:
			m = _valeurs[i]
	return m

func count() -> int:
	return _nb

func fenetre() -> int:
	return _fenetre

func vider() -> void:
	for i: int in range(_fenetre):
		_valeurs[i] = 0.0
	_tete = 0
	_nb = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_valeurs"] = Array(_valeurs)
	d["_tete"] = _tete
	d["_nb"] = _nb
	d["_fenetre"] = _fenetre
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_valeurs", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(d.get("_tete", null)) != TYPE_INT:
		return false
	if typeof(d.get("_nb", null)) != TYPE_INT:
		return false
	if typeof(d.get("_fenetre", null)) != TYPE_INT:
		return false
	_valeurs = _conv_f64(v)
	_tete = int(d.get("_tete"))
	_nb = int(d.get("_nb"))
	_fenetre = int(d.get("_fenetre"))
	return true

func _conv_f64(a: Variant) -> PackedFloat64Array:
	var r: PackedFloat64Array = PackedFloat64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r
func rapport() -> String:
	return "stats glissantes : " + str(_nb) + "/" + str(_fenetre) + " valeur(s), moyenne " + String.num(moyenne(), 2) + ", ecart-type " + String.num(ecart_type(), 2)
'@

$RollingStatsTest = @'
extends RefCounted

func _r(f: int = 64) -> RollingStats:
	var r: RollingStats = RollingStats.new(f)
	return r

func test_instantane_aller_retour() -> String:
	var r: RollingStats = _r(8)
	r.enregistrer(2.0)
	var snap: Dictionary = r.vers_dico()
	r.enregistrer(8.0)
	if not r.charger_dico(snap):
		return "la restauration devrait reussir"
	if r.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if absf(r.moyenne() - 2.0) > 0.0001:
		return "la moyenne devrait etre restauree"
	return ""
func test_moyenne() -> String:
	var r: RollingStats = _r()
	r.enregistrer(10.0)
	r.enregistrer(20.0)
	r.enregistrer(30.0)
	if absf(r.moyenne() - 20.0) > 0.0001:
		return "la moyenne devrait valoir 20"
	return ""

func test_ecart_type_connu() -> String:
	var r: RollingStats = _r(16)
	r.enregistrer(2.0)
	r.enregistrer(4.0)
	r.enregistrer(4.0)
	r.enregistrer(4.0)
	r.enregistrer(5.0)
	r.enregistrer(5.0)
	r.enregistrer(7.0)
	r.enregistrer(9.0)
	if absf(r.ecart_type() - 2.0) > 0.0001:
		return "l ecart-type attendu est 2"
	return ""

func test_fenetre_glissante() -> String:
	var r: RollingStats = _r(4)
	r.enregistrer(100.0)
	r.enregistrer(1.0)
	r.enregistrer(1.0)
	r.enregistrer(1.0)
	if r.count() != 4:
		return "la fenetre devrait etre pleine"
	r.enregistrer(1.0)
	if r.count() != 4:
		return "la fenetre devrait rester a 4"
	if r.max_v() != 1.0:
		return "le 100 devrait avoir ete ecrase"
	return ""

func test_min_max() -> String:
	var r: RollingStats = _r()
	r.enregistrer(3.0)
	r.enregistrer(-2.0)
	r.enregistrer(8.0)
	if r.min_v() != -2.0:
		return "le min devrait valoir -2"
	if r.max_v() != 8.0:
		return "le max devrait valoir 8"
	return ""

func test_vide() -> String:
	var r: RollingStats = _r()
	if r.moyenne() != 0.0 or r.ecart_type() != 0.0:
		return "un etat vide devrait rendre zero"
	if r.min_v() != 0.0 or r.max_v() != 0.0:
		return "un etat vide devrait rendre zero partout"
	return ""

func test_fenetre_bornee() -> String:
	var r: RollingStats = _r(5000)
	if r.fenetre() != RollingStats.MAX_FENETRE:
		return "la fenetre devrait etre bornee a 1024"
	var r2: RollingStats = _r(1)
	if r2.fenetre() != 2:
		return "la fenetre devrait etre bornee a 2"
	return ""

func test_vider() -> String:
	var r: RollingStats = _r()
	r.enregistrer(5.0)
	r.vider()
	if r.count() != 0:
		return "apres vidage la fenetre devrait etre vide"
	if String(r.rapport()).find("0/64") < 0:
		return "le rapport devrait montrer la fenetre vide"
	return ""

func test_rapport() -> String:
	var r: RollingStats = _r()
	r.enregistrer(4.0)
	r.enregistrer(6.0)
	if String(r.rapport()).find("moyenne 5") < 0:
		return "le rapport devrait donner la moyenne"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/rolling_stats.gd" $RollingStats
Write-FileUtf8 "$TargetDir/tests/rolling_stats_test.gd" $RollingStatsTest

Write-Host "[ROLLKIT] Module pret v6.50 (rolling_stats.gd + 9 tests ; TOOL roll_stats, commande /roll, menu 152)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($RollingStats, $RollingStatsTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[ROLLKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[ROLLKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[ROLLKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[ROLLKIT] verification du monolithe OK" -ForegroundColor Green
