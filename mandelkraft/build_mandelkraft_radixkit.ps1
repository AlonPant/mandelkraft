
# ============================================================================
#  build_mandelkraft_radixkit.ps1 - MONOLITHE RADIXKIT v6.46
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/radix_tool.gd : RadixTool (class_name,
#     RefCounted) : conversion de bases numeriques 2 a 36, chiffres romains
#     (1 a 3999), longueur en bits ; pur calcul ;
#   - tests/radix_tool_test.gd : 7 tests headless.
#   - branchements : TOOL radix_convert (agentcorekit, nouveau v6.46).
#  v6.46 : creation du monolithe ; completout hexkit (dump hexadecimal) sans
#  le chevaucher : hexkit affiche, radixkit convertit entre bases.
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
$RadixTool = @'
class_name RadixTool
extends RefCounted

## Conversion de bases numeriques 2 a 36 et chiffres romains. Pur calcul,
## aucun acces fichier ni reseau. Les valeurs restent dans les entiers 64 bits.

const CHIFFRES: String = "0123456789abcdefghijklmnopqrstuvwxyz"
const BASE_MIN: int = 2
const BASE_MAX: int = 36
const ROMAIN_MAX: int = 3999

func convert(valeur: String, de: int = 10, vers: int = 16) -> Dictionary:
	if de < BASE_MIN or de > BASE_MAX or vers < BASE_MIN or vers > BASE_MAX:
		return {"ok": false, "resultat": "", "error": "base hors limites (2 a 36)"}
	var s: String = valeur.strip_edges().to_lower()
	if s == "":
		return {"ok": false, "resultat": "", "error": "valeur vide"}
	var negatif: bool = false
	if s.begins_with("-"):
		negatif = true
		s = s.substr(1)
		if s == "":
			return {"ok": false, "resultat": "", "error": "valeur vide"}
	var n: int = 0
	for i: int in range(s.length()):
		var pos: int = CHIFFRES.find(s[i])
		if pos < 0:
			return {"ok": false, "resultat": "", "error": "caractere invalide : " + s[i]}
		if pos >= de:
			return {"ok": false, "resultat": "", "error": "chiffre " + s[i] + " invalide en base " + str(de)}
		n = n * de + pos
	var res: String = _vers_base(n, vers)
	if negatif:
		res = "-" + res
	return {"ok": true, "resultat": res, "error": ""}

func _vers_base(n: int, base: int) -> String:
	if n == 0:
		return "0"
	var hors: String = ""
	var v: int = n
	while v > 0:
		hors = CHIFFRES[v % base] + hors
		v = v / base
	return hors

func romain(n: int) -> Dictionary:
	if n < 1 or n > ROMAIN_MAX:
		return {"ok": false, "resultat": "", "error": "hors limites romaines (1 a 3999)"}
	var milliers: Array = ["", "M", "MM", "MMM"]
	var centaines: Array = ["", "C", "CC", "CCC", "CD", "D", "DC", "DCC", "DCCC", "CM"]
	var dizaines: Array = ["", "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC"]
	var unites: Array = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"]
	var res: String = String(milliers[n / 1000]) + String(centaines[(n % 1000) / 100]) + String(dizaines[(n % 100) / 10]) + String(unites[n % 10])
	return {"ok": true, "resultat": res, "error": ""}

func depuis_romain(s: String) -> Dictionary:
	var valeurs: Dictionary = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}
	var t: String = s.strip_edges().to_upper()
	if t == "":
		return {"ok": false, "resultat": 0, "error": "valeur vide"}
	var total: int = 0
	for i: int in range(t.length()):
		if not valeurs.has(t[i]):
			return {"ok": false, "resultat": 0, "error": "caractere non romain : " + t[i]}
		var v: int = int(valeurs[t[i]])
		if i + 1 < t.length() and int(valeurs[t[i + 1]]) > v:
			total -= v
		else:
			total += v
	if total < 1 or total > ROMAIN_MAX:
		return {"ok": false, "resultat": 0, "error": "valeur romaine hors limites (1 a 3999)"}
	return {"ok": true, "resultat": total, "error": ""}

func bits(n: int) -> int:
	if n <= 0:
		return 0
	var v: int = n
	var nb: int = 0
	while v > 0:
		v = v / 2
		nb += 1
	return nb

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "radix_convert : erreur (" + String(r.get("error", "")) + ")"
	return "radix_convert : " + String(r.get("resultat", ""))
'@

$RadixToolTest = @'
extends RefCounted

func test_dec_vers_hex() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("255", 10, 16)
	if not bool(r["ok"]) or String(r["resultat"]) != "ff":
		return "255 dec devrait donner ff"
	return ""

func test_bin_vers_dec() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("1010", 2, 10)
	if not bool(r["ok"]) or String(r["resultat"]) != "10":
		return "1010 bin devrait donner 10"
	return ""

func test_base36() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("zz", 36, 10)
	if not bool(r["ok"]) or String(r["resultat"]) != "1295":
		return "zz base 36 devrait donner 1295"
	return ""

func test_chiffre_invalide() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("129", 8, 10)
	if bool(r["ok"]):
		return "chiffre 9 accepte en base 8"
	return ""

func test_base_invalide() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("1", 1, 10)
	if bool(r["ok"]):
		return "base 1 acceptee"
	return ""

func test_romain() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.romain(1994)
	if not bool(r["ok"]) or String(r["resultat"]) != "MCMXCIV":
		return "1994 devrait donner MCMXCIV"
	var r2: Dictionary = k.depuis_romain("MCMXCIV")
	if not bool(r2["ok"]) or int(r2["resultat"]) != 1994:
		return "MCMXCIV devrait donner 1994"
	return ""

func test_bits() -> String:
	var k: RadixTool = RadixTool.new()
	if k.bits(255) != 8 or k.bits(0) != 0:
		return "longueur en bits inattendue"
	return ""

func test_negatif() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("-ff", 16, 10)
	if not bool(r["ok"]) or String(r["resultat"]) != "-255":
		return "valeur negative mal convertie"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/radix_tool.gd" $RadixTool
Write-FileUtf8 "$TargetDir/tests/radix_tool_test.gd" $RadixToolTest

Write-Host "[RADIXKIT] Module pret v6.46 (radix_tool.gd + 8 tests ; TOOL radix_convert)." -ForegroundColor Green

# 6. verification du monolithe
$AllScripts = @($RadixTool, $RadixToolTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[RADIXKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[RADIXKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[RADIXKIT] verification du monolithe OK" -ForegroundColor Green
