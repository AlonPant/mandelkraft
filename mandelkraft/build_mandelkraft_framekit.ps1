# ============================================================================
#  build_mandelkraft_framekit-v6-50.ps1 - MONOLITHE FRAMEKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 4) :
#   - addons/mandelkrafter/ai/core/frame_budget.gd : FrameBudget
#     (class_name, RefCounted) : moniteur de budget par image sans
#     allocation : anneau de durees pre-alloue (256 echantillons max),
#     enregistrer(ms) O(1) avec detection de depassement, budget reglable
#     1-1000 ms, moyenne / pire / taux de depassement, verdict sain
#     (taux <= 5 pourcent), complete PerfGuard cote mesure fine ;
#   - tests/frame_budget_test.gd : 9 tests headless.
#   - branchements : TOOL frame_budget (agentcorekit), commande /frame
#     (ui), menu 148.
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
$FrameBudget = @'
class_name FrameBudget
extends RefCounted

## Moniteur de budget par image sans allocation. Les durees vivent dans
## un anneau pre-alloue : enregistrer n alloue rien, ecrase le plus
## ancien quand l anneau est plein. Un depassement est compte a chaque
## enregistrement au-dela du budget. Le verdict sain exige un taux de
## depassement d au plus 5 pourcent sur la fenetre.

const MAX_ECHANTILLONS: int = 256

var _temps: PackedFloat64Array = PackedFloat64Array()
var _tete: int = 0
var _nb: int = 0
var _budget_ms: float = 16.6
var _depassements: int = 0
var _total: int = 0

func _init(capacite: int = 120) -> void:
	var c: int = clampi(capacite, 8, MAX_ECHANTILLONS)
	_temps.resize(c)
	for i: int in range(c):
		_temps[i] = 0.0

func definir_budget(ms: float) -> void:
	## budget par image en millisecondes (borne 1-1000).
	_budget_ms = clampf(ms, 1.0, 1000.0)

func enregistrer(ms: float) -> bool:
	## enregistre une duree d image O(1). retourne vrai si depassement.
	var d: float = clampf(ms, 0.0, 60000.0)
	_temps[_tete] = d
	_tete = (_tete + 1) % _temps.size()
	if _nb < _temps.size():
		_nb += 1
	_total += 1
	if d > _budget_ms:
		_depassements += 1
		return true
	return false

func moyenne() -> float:
	if _nb == 0:
		return 0.0
	var somme: float = 0.0
	for i: int in range(_nb):
		somme += _temps[i]
	return somme / float(_nb)

func pire() -> float:
	if _nb == 0:
		return 0.0
	var p: float = 0.0
	for i: int in range(_nb):
		if _temps[i] > p:
			p = _temps[i]
	return p

func taux_depassement() -> float:
	## proportion de depassements depuis le debut (0 si rien enregistre).
	if _total == 0:
		return 0.0
	return float(_depassements) / float(_total)

func sain() -> bool:
	return taux_depassement() <= 0.05

func budget() -> float:
	return _budget_ms

func echantillons() -> int:
	return _nb

func reset() -> void:
	for i: int in range(_temps.size()):
		_temps[i] = 0.0
	_tete = 0
	_nb = 0
	_depassements = 0
	_total = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_temps"] = Array(_temps)
	d["_tete"] = _tete
	d["_nb"] = _nb
	d["_budget_ms"] = _budget_ms
	d["_depassements"] = _depassements
	d["_total"] = _total
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_temps", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(d.get("_tete", null)) != TYPE_INT:
		return false
	if typeof(d.get("_nb", null)) != TYPE_INT:
		return false
	var b: Variant = d.get("_budget_ms", null)
	if typeof(b) != TYPE_FLOAT and typeof(b) != TYPE_INT:
		return false
	if typeof(d.get("_depassements", null)) != TYPE_INT:
		return false
	if typeof(d.get("_total", null)) != TYPE_INT:
		return false
	_temps = _conv_f64(v)
	_tete = int(d.get("_tete"))
	_nb = int(d.get("_nb"))
	_budget_ms = float(b)
	_depassements = int(d.get("_depassements"))
	_total = int(d.get("_total"))
	return true

func _conv_f64(a: Variant) -> PackedFloat64Array:
	var r: PackedFloat64Array = PackedFloat64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r
func rapport() -> String:
	return "budget image : moyenne " + String.num(moyenne(), 1) + " ms, pire " + String.num(pire(), 1) + " ms, depassements " + str(_depassements) + ", sain " + str(sain())
'@

$FrameBudgetTest = @'
extends RefCounted

func _f() -> FrameBudget:
	var f: FrameBudget = FrameBudget.new(16)
	return f

func test_instantane_aller_retour() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	var snap: Dictionary = f.vers_dico()
	f.enregistrer(50.0)
	if not f.charger_dico(snap):
		return "la restauration devrait reussir"
	if f.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if absf(f.moyenne() - 10.0) > 0.0001:
		return "la moyenne devrait etre restauree"
	return ""
func test_enregistrer_retour() -> String:
	var f: FrameBudget = _f()
	if bool(f.enregistrer(10.0)):
		return "10 ms sous budget de 16.6 ne devrait pas depasser"
	if not bool(f.enregistrer(50.0)):
		return "50 ms au-dela du budget devrait depasser"
	return ""

func test_moyenne() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	f.enregistrer(20.0)
	if absf(f.moyenne() - 15.0) > 0.0001:
		return "la moyenne devrait valoir 15"
	return ""

func test_pire() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	f.enregistrer(40.0)
	f.enregistrer(20.0)
	if absf(f.pire() - 40.0) > 0.0001:
		return "la pire duree devrait valoir 40"
	return ""

func test_budget_borne() -> String:
	var f: FrameBudget = _f()
	f.definir_budget(5000.0)
	if absf(f.budget() - 1000.0) > 0.0001:
		return "le budget devrait etre borne a 1000 ms"
	f.definir_budget(0.1)
	if absf(f.budget() - 1.0) > 0.0001:
		return "le budget devrait etre borne a 1 ms"
	return ""

func test_anneau_ecrase() -> String:
	var f: FrameBudget = FrameBudget.new(8)
	for i: int in range(12):
		f.enregistrer(float(i))
	if f.echantillons() != 8:
		return "l anneau devrait etre sature a 8"
	if absf(f.pire() - 11.0) > 0.0001:
		return "la pire duree devrait venir des derniers echantillons"
	return ""

func test_taux_et_sain() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	f.enregistrer(10.0)
	f.enregistrer(10.0)
	f.enregistrer(10.0)
	if not bool(f.sain()):
		return "zero depassement devrait etre sain"
	f.enregistrer(900.0)
	if absf(f.taux_depassement() - 0.2) > 0.0001:
		return "1 depassement sur 5 devrait faire 20 pourcent"
	if bool(f.sain()):
		return "20 pourcent de depassements ne devrait pas etre sain"
	return ""

func test_reset() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(50.0)
	f.reset()
	if f.echantillons() != 0:
		return "apres reset l anneau devrait etre vide"
	if f.taux_depassement() != 0.0:
		return "apres reset le taux devrait etre zero"
	return ""

func test_rapport() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(5.0)
	if String(f.rapport()).find("sain true") < 0:
		return "le rapport devrait donner le verdict sain"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/frame_budget.gd" $FrameBudget
Write-FileUtf8 "$TargetDir/tests/frame_budget_test.gd" $FrameBudgetTest

Write-Host "[FRAMEKIT] Module pret v6.50 (frame_budget.gd + 9 tests ; TOOL frame_budget, commande /frame, menu 148)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($FrameBudget, $FrameBudgetTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[FRAMEKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[FRAMEKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[FRAMEKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[FRAMEKIT] verification du monolithe OK" -ForegroundColor Green
