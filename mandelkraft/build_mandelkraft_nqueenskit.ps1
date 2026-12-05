# ============================================================================
#  build_mandelkraft_nqueenskit.ps1 - MONOLITHE PROBLEME DES N REINES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL nqueens_solve : premiere solution pour un echiquier n
#  x n (retour arriere, n 1..14). TOOL compagnon nqueens_count :
#  nombre total de solutions (n 1..12, plafond de securite). Calcul
#  pur : aucune ecriture fichier. ascii pur, typage strict, pas de
#  lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "nqueens_solve":
#        var nq_path: String = "res://addons/mandelkrafter/ai/tools/nqueens_solve.gd"
#        if not ResourceLoader.exists(nq_path):
#            return "ERROR: module nqueenskit absent (executez build_mandelkraft_nqueenskit.ps1)."
#        var nq: RefCounted = load(nq_path).new()
#        var nq_res: Dictionary = nq.call("run", args)
#        if not bool(nq_res.get("ok", false)):
#            return "ERROR: " + String(nq_res.get("error", ""))
#        return "OK: " + String(nq_res.get("resultat", ""))
#    "nqueens_count": (meme pattern avec addons/mandelkrafter/ai/tools/nqueens_count.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_nqueenskit-v1-0"
# title: "build_mandelkraft_nqueenskit.ps1 (v1.0)"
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

Write-Host "[NQUEENSKIT] installation du module n reines v1.0..." -ForegroundColor Cyan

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

# 1. nqueens_solve.gd : TOOL nqueens_solve
# ---------------------------------------------------------------------------
$NQueensSolve = @'
extends RefCounted
## nqueens_solve : premiere solution des n reines (module nqueenskit).
## v1.0 : placements[rangee] = colonne, retour arriere par colonnes
## testees dans l ordre. n 1..14. Calcul pur : aucune ecriture
## fichier. ascii pur, typage strict.

const PLAFOND_N: int = 14
var placements: PackedInt32Array = PackedInt32Array()
var trouve: bool = false

## la colonne c en rangee r est-elle sure ? (colonnes + 2 diagonales)
func _sur(r: int, c: int) -> bool:
	for i in range(r):
		var pc: int = placements[i]
		if pc == c or pc - i == c - r or pc + i == c + r:
			return false
	return true

func _placer(r: int, n: int) -> void:
	if r == n:
		trouve = true
		return
	for c in range(n):
		if _sur(r, c):
			placements[r] = c
			_placer(r + 1, n)
			if trouve:
				return

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 8))
	if n < 1 or n > PLAFOND_N:
		return {"ok": false, "error": "n doit etre compris entre 1 et " + str(PLAFOND_N)}
	placements = PackedInt32Array()
	placements.resize(n)
	trouve = false
	_placer(0, n)
	if not trouve:
		return {"ok": true, "solution": [], "resultat": "aucune solution pour n=" + str(n)}
	var dessin: String = _dessiner(n)
	return {"ok": true, "solution": Array(placements), "dessin": dessin, "resultat": "solution pour n=" + str(n) + " : " + str(Array(placements))}

func _dessiner(n: int) -> String:
	var lignes: PackedStringArray = PackedStringArray()
	for r in range(n):
		var l: String = ""
		for c in range(n):
			l += "Q " if placements[r] == c else ". "
		lignes.append(l)
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 8})
	var s: Array = r.get("solution", []) as Array
	if s.size() != 8:
		echecs += 1
		notes.append("8 placements attendus")
	else:
		for i in range(8):
			if not _sur(i, int(s[i])):
				echecs += 1
				notes.append("placement en conflit rangee " + str(i))
	var r6: Dictionary = run({"n": 6})
	if (r6.get("solution", []) as Array) != [1, 3, 5, 0, 2, 4]:
		echecs += 1
		notes.append("n=6 : premiere solution attendue [1,3,5,0,2,4]")
	var e1: Dictionary = run({"n": 15})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n=15 accepte (plafond 14)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/nqueens_solve.gd" $NQueensSolve

# 2. nqueens_count.gd : TOOL nqueens_count (compagnon)
# ---------------------------------------------------------------------------
$NQueensCount = @'
extends RefCounted
## nqueens_count : nombre de solutions des n reines (module nqueenskit).
## v1.0 : retour arriere complet, n 1..12. Colonnes et diagonales
## suivies par tableaux boolean (rapide). Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

const PLAFOND_N: int = 12
var compte: int = 0
var colonnes: PackedByteArray = PackedByteArray()
var diag1: PackedByteArray = PackedByteArray()
var diag2: PackedByteArray = PackedByteArray()

func _compte(r: int, n: int) -> void:
	if r == n:
		compte += 1
		return
	for c in range(n):
		var d1: int = r - c + n - 1
		var d2: int = r + c
		if colonnes[c] == 0 and diag1[d1] == 0 and diag2[d2] == 0:
			colonnes[c] = 1
			diag1[d1] = 1
			diag2[d2] = 1
			_compte(r + 1, n)
			colonnes[c] = 0
			diag1[d1] = 0
			diag2[d2] = 0

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 8))
	if n < 1 or n > PLAFOND_N:
		return {"ok": false, "error": "n doit etre compris entre 1 et " + str(PLAFOND_N) + " (temps de calcul)"}
	compte = 0
	colonnes = PackedByteArray()
	colonnes.resize(n)
	diag1 = PackedByteArray()
	diag1.resize(2 * n - 1)
	diag2 = PackedByteArray()
	diag2.resize(2 * n - 1)
	_compte(0, n)
	return {"ok": true, "solutions": compte, "resultat": "n=" + str(n) + " : " + str(compte) + " solution(s)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if int(run({"n": 8}).get("solutions", -1)) != 92:
		echecs += 1
		notes.append("n=8 attendu 92 solutions")
	if int(run({"n": 10}).get("solutions", -1)) != 724:
		echecs += 1
		notes.append("n=10 attendu 724 solutions")
	if int(run({"n": 1}).get("solutions", -1)) != 1:
		echecs += 1
		notes.append("n=1 attendu 1 solution")
	var e1: Dictionary = run({"n": 13})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n=13 accepte (plafond 12)")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/nqueens_count.gd" $NQueensCount

Write-Host "[NQUEENSKIT] termine." -ForegroundColor Cyan
