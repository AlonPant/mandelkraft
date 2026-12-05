# ============================================================================
#  build_mandelkraft_primekit.ps1 - MONOLITHE NOMBRES PREMIERS v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL prime_sieve : crible d Eratosthene (tous les premiers
#  <= limite, plafond 100000). TOOL compagnon prime_check : test de
#  primalite par division d essai jusqu a racine carree, avec plus
#  petit facteur. Complement de numkit (statistiques) et rngkit :
#  aucune ecriture fichier. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "prime_sieve":
#        var ps_path: String = "res://addons/mandelkrafter/ai/tools/prime_sieve.gd"
#        if not ResourceLoader.exists(ps_path):
#            return "ERROR: module primekit absent (executez build_mandelkraft_primekit.ps1)."
#        var ps: RefCounted = load(ps_path).new()
#        var ps_res: Dictionary = ps.call("run", args)
#        if not bool(ps_res.get("ok", false)):
#            return "ERROR: " + String(ps_res.get("error", ""))
#        return "OK: " + String(ps_res.get("resultat", ""))
#    "prime_check": (meme pattern avec addons/mandelkrafter/ai/tools/prime_check.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_primekit-v1-0"
# title: "build_mandelkraft_primekit.ps1 (v1.0)"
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

Write-Host "[PRIMEKIT] installation du module nombres premiers v1.0..." -ForegroundColor Cyan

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

# 1. prime_sieve.gd : TOOL prime_sieve
# ---------------------------------------------------------------------------
$PrimeSieve = @'
extends RefCounted
## prime_sieve : crible d Eratosthene (module primekit).
## v1.0 : tous les nombres premiers <= limite (defaut 100, plafond
## 100000). Calcul pur : aucune ecriture fichier. ascii pur, typage
## strict.

const PLAFOND_LIMITE: int = 100000

func run(args: Dictionary) -> Dictionary:
	var limite: int = clampi(int(args.get("limite", 100)), 2, PLAFOND_LIMITE)
	var raye: PackedByteArray = PackedByteArray()
	raye.resize(limite + 1)
	var premiers: PackedInt32Array = PackedInt32Array()
	var i: int = 2
	while i <= limite:
		if raye[i] == 0:
			premiers.append(i)
			var j: int = i * i
			while j <= limite:
				raye[j] = 1
				j += i
		i += 1
	return {"ok": true, "premiers": Array(premiers), "compte": premiers.size(), "resultat": str(premiers.size()) + " premier(s) <= " + str(limite)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"limite": 30})
	var p: Array = r.get("premiers", []) as Array
	if p.size() != 10:
		echecs += 1
		notes.append("10 premiers attendus <= 30, obtenu " + str(p.size()))
	if p.size() >= 3 and (int(p[0]) != 2 or int(p[1]) != 3 or int(p[2]) != 5):
		echecs += 1
		notes.append("debut attendu 2, 3, 5")
	var r2: Dictionary = run({"limite": 30})
	if str(r.get("premiers")) != str(r2.get("premiers")):
		echecs += 1
		notes.append("crible non deterministe")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/prime_sieve.gd" $PrimeSieve

# 2. prime_check.gd : TOOL prime_check (compagnon)
# ---------------------------------------------------------------------------
$PrimeCheck = @'
extends RefCounted
## prime_check : test de primalite (module primekit).
## v1.0 : division d essai jusqu a racine carree (isqrt), n entre 0
## et 9007199254740991 (2^53-1). Retourne le verdict et le plus petit
## facteur si compose. Calcul pur : aucune ecriture fichier. ascii
## pur, typage strict.

const PLAFOND_N: int = 9007199254740991

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", -1))
	if n < 0 or n > PLAFOND_N:
		return {"ok": false, "error": "n doit etre compris entre 0 et " + str(PLAFOND_N)}
	if n < 2:
		return {"ok": true, "premier": false, "facteur": 0, "resultat": str(n) + " n est pas premier"}
	if n == 2 or n == 3:
		return {"ok": true, "premier": true, "facteur": 0, "resultat": str(n) + " est premier"}
	if n % 2 == 0:
		return {"ok": true, "premier": false, "facteur": 2, "resultat": str(n) + " = 2 * " + str(n / 2)}
	var d: int = 3
	while d * d <= n:
		if n % d == 0:
			return {"ok": true, "premier": false, "facteur": d, "resultat": str(n) + " = " + str(d) + " * " + str(n / d)}
		d += 2
	return {"ok": true, "premier": true, "facteur": 0, "resultat": str(n) + " est premier"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if not bool(run({"n": 7919}).get("premier", false)):
		echecs += 1
		notes.append("7919 (1000e premier) rejete")
	if bool(run({"n": 7917}).get("premier", true)):
		echecs += 1
		notes.append("7917 = 3 * 2639 accepte")
	var r: Dictionary = run({"n": 104729})
	if not bool(r.get("premier", false)) or int(r.get("facteur", -1)) != 0:
		echecs += 1
		notes.append("104729 (10000e premier) rejete")
	var e1: Dictionary = run({"n": -5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n negatif accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/prime_check.gd" $PrimeCheck

Write-Host "[PRIMEKIT] termine." -ForegroundColor Cyan
