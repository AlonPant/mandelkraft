# ============================================================================
#  build_mandelkraft_rationkit-v6-51.ps1 - MONOLITHE RATIONKIT v6.51
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche utilitaires purs, lot 5) :
#   - addons/mandelkrafter/ai/tools/rational_tool.gd : RationalTool
#     (class_name, RefCounted) : fractions exactes en Dictionary num/den,
#     reduction par le pgcd d Euclide, signe porte par le numerateur,
#     somme, produit, comparaison, valeur flottante, rendu texte ;
#   - tests/rational_tool_test.gd : 9 tests headless.
#   - branchements : TOOL rational (agentcorekit), commande /rational
#     (ui), menu 160.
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
$RationalTool = @'
class_name RationalTool
extends RefCounted

## Fractions exactes en Dictionary avec cles num et den (entiers).
## Le denominateur n est JAMAIS nul et toujours positif, le signe est
## porte par le numerateur, et toute fraction rendue est reduite par le
## pgcd d Euclide. Aucune perte de precision, aucun flottant intermediaire.

func fabriquer(num: int, den: int) -> Dictionary:
	## fraction reduite a partir de deux entiers (denominateur nul refuse).
	if den == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	return reduire({"num": num, "den": den})

func reduire(r: Dictionary) -> Dictionary:
	## fraction ramenee a sa forme irreductible canonique.
	if not _est_fraction(r):
		return {"ok": false, "erreur": "fraction invalide", "num": 0, "den": 1}
	var num: int = int(r["num"])
	var den: int = int(r["den"])
	if den == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	if den < 0:
		num = -num
		den = -den
	var g: int = _pgcd(num, den)
	if g > 1:
		num = num / g
		den = den / g
	return {"ok": true, "erreur": "", "num": num, "den": den}

func ajouter(a: Dictionary, b: Dictionary) -> Dictionary:
	## a sur b plus c sur d : (a x d + c x b) sur (b x d), reduite.
	if not _est_fraction(a) or not _est_fraction(b):
		return {"ok": false, "erreur": "fraction invalide", "num": 0, "den": 1}
	if int(a["den"]) == 0 or int(b["den"]) == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	var num: int = int(a["num"]) * int(b["den"]) + int(b["num"]) * int(a["den"])
	var den: int = int(a["den"]) * int(b["den"])
	return reduire({"num": num, "den": den})

func multiplier(a: Dictionary, b: Dictionary) -> Dictionary:
	## a sur b fois c sur d : (a x c) sur (b x d), reduite.
	if not _est_fraction(a) or not _est_fraction(b):
		return {"ok": false, "erreur": "fraction invalide", "num": 0, "den": 1}
	if int(a["den"]) == 0 or int(b["den"]) == 0:
		return {"ok": false, "erreur": "denominateur nul", "num": 0, "den": 1}
	var num: int = int(a["num"]) * int(b["num"])
	var den: int = int(a["den"]) * int(b["den"])
	return reduire({"num": num, "den": den})

func comparer(a: Dictionary, b: Dictionary) -> int:
	## -1 si a plus petit que b, 0 si egaux, 1 si a plus grand (-2 invalide).
	if not _est_fraction(a) or not _est_fraction(b):
		return -2
	if int(a["den"]) == 0 or int(b["den"]) == 0:
		return -2
	var gauche: int = int(a["num"]) * int(b["den"])
	var droite: int = int(b["num"]) * int(a["den"])
	if gauche < droite:
		return -1
	if gauche > droite:
		return 1
	return 0

func vers_flottant(r: Dictionary) -> float:
	## valeur decimale approchee (0.0 si invalide).
	if not _est_fraction(r):
		return 0.0
	if int(r["den"]) == 0:
		return 0.0
	return float(int(r["num"])) / float(int(r["den"]))

func rendre(r: Dictionary) -> String:
	## rendu lisible : 3/4, ou 5 si le denominateur vaut 1 (vide si invalide).
	var red: Dictionary = reduire(r)
	if not bool(red["ok"]):
		return ""
	if int(red["den"]) == 1:
		return str(int(red["num"]))
	return str(int(red["num"])) + "/" + str(int(red["den"]))

func _est_fraction(r: Dictionary) -> bool:
	if not r.has("num") or not r.has("den"):
		return false
	var tn: int = typeof(r["num"])
	var td: int = typeof(r["den"])
	if tn != TYPE_INT and tn != TYPE_FLOAT:
		return false
	if td != TYPE_INT and td != TYPE_FLOAT:
		return false
	return true

func _pgcd(a: int, b: int) -> int:
	## plus grand commun diviseur par l algorithme d Euclide.
	var x: int = absi(a)
	var y: int = absi(b)
	while y != 0:
		var t: int = y
		y = x % y
		x = t
	return x

func rapport() -> String:
	return "fractions pret : reduction par pgcd, somme, produit, comparaison, rendu"
'@

$RationalToolTest = @'
extends RefCounted

func _c() -> RationalTool:
	var t: RationalTool = RationalTool.new()
	return t

func test_fabriquer_reduit() -> String:
	var t: RationalTool = _c()
	var r: Dictionary = t.fabriquer(4, 8)
	if int(r["num"]) != 1 or int(r["den"]) != 2:
		return "4 sur 8 devrait se reduire en 1 sur 2"
	return ""

func test_signe() -> String:
	var t: RationalTool = _c()
	var r: Dictionary = t.fabriquer(1, -2)
	if int(r["num"]) != -1 or int(r["den"]) != 2:
		return "le signe devrait porter sur le numerateur"
	var r2: Dictionary = t.fabriquer(-1, -2)
	if int(r2["num"]) != 1 or int(r2["den"]) != 2:
		return "deux signes negatifs devraient s annuler"
	return ""

func test_denominateur_nul() -> String:
	var t: RationalTool = _c()
	if bool(t.fabriquer(1, 0)["ok"]):
		return "un denominateur nul devrait etre refuse"
	return ""

func test_ajouter() -> String:
	var t: RationalTool = _c()
	var a: Dictionary = t.fabriquer(1, 2)
	var b: Dictionary = t.fabriquer(1, 3)
	var r: Dictionary = t.ajouter(a, b)
	if int(r["num"]) != 5 or int(r["den"]) != 6:
		return "un demi plus un tiers devrait faire cinq sixiemes"
	return ""

func test_multiplier() -> String:
	var t: RationalTool = _c()
	var a: Dictionary = t.fabriquer(2, 3)
	var b: Dictionary = t.fabriquer(3, 4)
	var r: Dictionary = t.multiplier(a, b)
	if int(r["num"]) != 1 or int(r["den"]) != 2:
		return "deux tiers fois trois quarts devrait faire un demi"
	return ""

func test_comparer() -> String:
	var t: RationalTool = _c()
	var a: Dictionary = t.fabriquer(1, 2)
	var b: Dictionary = t.fabriquer(2, 3)
	if t.comparer(a, b) != -1:
		return "un demi devrait etre plus petit que deux tiers"
	if t.comparer(b, a) != 1:
		return "deux tiers devrait etre plus grand qu un demi"
	if t.comparer(a, t.fabriquer(2, 4)) != 0:
		return "un demi devrait egaler deux quarts"
	return ""

func test_vers_flottant() -> String:
	var t: RationalTool = _c()
	var r: Dictionary = t.fabriquer(1, 4)
	if absf(t.vers_flottant(r) - 0.25) > 0.0000001:
		return "un quart devrait valoir 0.25"
	return ""

func test_rendre() -> String:
	var t: RationalTool = _c()
	if t.rendre(t.fabriquer(3, 4)) != "3/4":
		return "le rendu attendu est 3/4"
	if t.rendre(t.fabriquer(5, 1)) != "5":
		return "le rendu attendu est 5"
	if t.rendre(t.fabriquer(-2, 4)) != "-1/2":
		return "le rendu attendu est -1/2"
	if t.rendre({"num": 1}) != "":
		return "une fraction incomplete devrait rendre une chaine vide"
	return ""

func test_rapport() -> String:
	var t: RationalTool = _c()
	if String(t.rapport()).find("fractions") < 0:
		return "le rapport devrait annoncer fractions"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/rational_tool.gd" $RationalTool
Write-FileUtf8 "$TargetDir/tests/rational_tool_test.gd" $RationalToolTest

Write-Host "[RATIONKIT] Module pret v6.51 (rational_tool.gd + 9 tests ; TOOL rational, commande /rational, menu 160)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($RationalTool, $RationalToolTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[RATIONKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[RATIONKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[RATIONKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[RATIONKIT] verification du monolithe OK" -ForegroundColor Green
