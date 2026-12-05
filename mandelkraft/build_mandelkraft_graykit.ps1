# ============================================================================
#  build_mandelkraft_graykit.ps1 - MONOLITHE CODE DE GRAY v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL gray_encode : binaire reflechi (n XOR (n >> 1)), utile
#  pour les encodeurs rotatifs et les parcours de grilles ou une seule
#  case change a chaque pas. TOOL compagnon gray_decode : inverse.
#  Complement de bitkit (BitFlags : ensemble de bits) : ici une
#  transformation de valeur. Plafond 0..2147483647. Calcul pur :
#  aucune ecriture fichier. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "gray_encode":
#        var ge_path: String = "res://addons/mandelkrafter/ai/tools/gray_encode.gd"
#        if not ResourceLoader.exists(ge_path):
#            return "ERROR: module graykit absent (executez build_mandelkraft_graykit.ps1)."
#        var ge: RefCounted = load(ge_path).new()
#        var ge_res: Dictionary = ge.call("run", args)
#        if not bool(ge_res.get("ok", false)):
#            return "ERROR: " + String(ge_res.get("error", ""))
#        return "OK: " + String(ge_res.get("resultat", ""))
#    "gray_decode": (meme pattern avec addons/mandelkrafter/ai/tools/gray_decode.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_graykit-v1-0"
# title: "build_mandelkraft_graykit.ps1 (v1.0)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[GRAYKIT] installation du module code de Gray v1.0..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        if (-not $Forcer) {
            Write-Host "deja present, conserve : $Path (utilisez -Forcer pour remplacer)" -ForegroundColor DarkGray
            return
        }
        Write-Host "remplace : $Path" -ForegroundColor Yellow
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# 1. gray_encode.gd : TOOL gray_encode
# ---------------------------------------------------------------------------
$GrayEncode = @'
extends RefCounted
## gray_encode : binaire reflechi (module graykit).
## v1.0 : gray = n XOR (n >> 1). Plafond 0..2147483647. Retourne la
## valeur et sa representation binaire sur la largeur demandee (1..31).
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", -1))
	if n < 0 or n > 2147483647:
		return {"ok": false, "error": "n hors bornes (0..2147483647) : " + str(n)}
	var bits: int = clampi(int(args.get("bits", 8)), 1, 31)
	var g: int = n ^ (n >> 1)
	var repr: String = ""
	for i in range(bits - 1, -1, -1):
		repr += "1" if ((g >> i) & 1) == 1 else "0"
	return {"ok": true, "gray": g, "binaire": repr, "resultat": str(n) + " -> " + str(g) + " (" + repr + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 0, "bits": 3})
	if int(r.get("gray", -1)) != 0 or String(r.get("binaire", "")) != "000":
		echecs += 1
		notes.append("0 : attendu 000")
	var r2: Dictionary = run({"n": 1, "bits": 3})
	if int(r2.get("gray", -1)) != 1 or String(r2.get("binaire", "")) != "001":
		echecs += 1
		notes.append("1 : attendu 001")
	var r3: Dictionary = run({"n": 2, "bits": 3})
	if int(r3.get("gray", -1)) != 3 or String(r3.get("binaire", "")) != "011":
		echecs += 1
		notes.append("2 : attendu 011")
	var e1: Dictionary = run({"n": -5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("negatif accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/gray_encode.gd" $GrayEncode

# 2. gray_decode.gd : TOOL gray_decode (compagnon)
# ---------------------------------------------------------------------------
$GrayDecode = @'
extends RefCounted
## gray_decode : inverse du binaire reflechi (module graykit).
## v1.0 : propagation XOR des bits de poids fort vers faible.
## Plafond 0..2147483647. Calcul pur : aucune ecriture fichier.
## ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var g: int = int(args.get("gray", -1))
	if g < 0 or g > 2147483647:
		return {"ok": false, "error": "gray hors bornes (0..2147483647) : " + str(g)}
	## methode standard : XOR cumule des decalages de poids fort vers faible.
	var res: int = g
	res = res ^ (res >> 16)
	res = res ^ (res >> 8)
	res = res ^ (res >> 4)
	res = res ^ (res >> 2)
	res = res ^ (res >> 1)
	return {"ok": true, "n": res, "resultat": str(g) + " -> " + str(res)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var ge: RefCounted = load("res://addons/mandelkrafter/ai/tools/gray_encode.gd").new()
	for v in [0, 1, 2, 3, 4, 5, 127, 123456]:
		var enc: Dictionary = (ge as Object).call("run", {"n": v})
		var r: Dictionary = run({"gray": int(enc.get("gray", -1))})
		if int(r.get("n", -1)) != v:
			echecs += 1
			notes.append("aller-retour echoue pour " + str(v))
	var e1: Dictionary = run({"gray": -1})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("negatif accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/gray_decode.gd" $GrayDecode

Write-Host "[GRAYKIT] termine." -ForegroundColor Cyan
