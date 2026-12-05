# ============================================================================
#  build_mandelkraft_hanoikit.ps1 - MONOLITHE TOURS DE HANOI v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL hanoi_solve : sequence optimale de coups (recursion,
#  1..15 disques, 32767 coups max). TOOL compagnon hanoi_render :
#  rendu ascii des 3 tours a une etape donnee. Calcul pur : aucune
#  ecriture fichier. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "hanoi_solve":
#        var hs_path: String = "res://addons/mandelkrafter/ai/tools/hanoi_solve.gd"
#        if not ResourceLoader.exists(hs_path):
#            return "ERROR: module hanoikit absent (executez build_mandelkraft_hanoikit.ps1)."
#        var hs: RefCounted = load(hs_path).new()
#        var hs_res: Dictionary = hs.call("run", args)
#        if not bool(hs_res.get("ok", false)):
#            return "ERROR: " + String(hs_res.get("error", ""))
#        return "OK: " + String(hs_res.get("resultat", ""))
#    "hanoi_render": (meme pattern avec addons/mandelkrafter/ai/tools/hanoi_render.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_hanoikit-v1-0"
# title: "build_mandelkraft_hanoikit.ps1 (v1.0)"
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

Write-Host "[HANOIKIT] installation du module tours de hanoi v1.0..." -ForegroundColor Cyan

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

# 1. hanoi_solve.gd : TOOL hanoi_solve
# ---------------------------------------------------------------------------
$HanoiSolve = @'
extends RefCounted
## hanoi_solve : sequence optimale des tours de hanoi (module hanoikit).
## v1.0 : 1..15 disques de A vers C via B, recursion classique, coups
## "A->C". Plafond 15 disques (32767 coups). Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

const PLAFOND_DISQUES: int = 15
var coups: PackedStringArray = PackedStringArray()

## deplace n disques de src vers dst via aux.
func _resoudre(n: int, src: String, aux: String, dst: String) -> void:
	if n == 0:
		return
	_resoudre(n - 1, src, dst, aux)
	coups.append(src + "->" + dst)
	_resoudre(n - 1, aux, src, dst)

func run(args: Dictionary) -> Dictionary:
	var n: int = clampi(int(args.get("disques", 3)), 1, PLAFOND_DISQUES)
	coups = PackedStringArray()
	_resoudre(n, "A", "B", "C")
	return {"ok": true, "coups": Array(coups), "nb_coups": coups.size(), "resultat": str(n) + " disque(s) : " + str(coups.size()) + " coups (optimal = 2^" + str(n) + " - 1)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"disques": 3})
	var c: Array = r.get("coups", []) as Array
	var attendu: Array = ["A->C", "A->B", "C->B", "A->C", "B->A", "B->C", "A->C"]
	if str(c) != str(attendu):
		echecs += 1
		notes.append("sequence a 3 disques incorrecte : " + str(c))
	var r2: Dictionary = run({"disques": 10})
	if int(r2.get("nb_coups", 0)) != 1023:
		echecs += 1
		notes.append("10 disques attendu 1023 coups")
	var e1: Dictionary = run({"disques": 16})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("16 disques accepte (plafond 15)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/hanoi_solve.gd" $HanoiSolve

# 2. hanoi_render.gd : TOOL hanoi_render (compagnon)
# ---------------------------------------------------------------------------
$HanoiRender = @'
extends RefCounted
## hanoi_render : rendu ascii des tours de hanoi (module hanoikit).
## v1.0 : rejoue les k premiers coups de la sequence optimale et
## dessine les 3 tours (largeur max 15 disques, 15 lignes + 1 pied).
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_DISQUES: int = 15

## largeur du disque d (1..n) : 2*d+1 caracteres.
func _ligne(d: int, n: int) -> String:
	if d == 0:
		var vide: String = ""
		for i in range(n):
			vide += " "
		return vide + "|" + vide
	var s: String = ""
	for i in range(n - d + 1):
		s += " "
	for i in range(2 * d - 1):
		s += "="
	for i in range(n - d + 1):
		s += " "
	return s

func run(args: Dictionary) -> Dictionary:
	var n: int = clampi(int(args.get("disques", 3)), 1, PLAFOND_DISQUES)
	var k: int = clampi(int(args.get("etape", 0)), 0, (1 << n) - 1)
	var tours: Array = [[], [], []]
	for d in range(n, 0, -1):
		(tours[0] as Array).append(d)
	var src: String = "A"
	var dst: String = "C"
	var aux: String = "B"
	for coup in range(k):
		_resoudre_coup(n, coup, src, aux, dst, tours)
	var lignes: PackedStringArray = PackedStringArray()
	for niveau in range(n, 0, -1):
		var l: String = ""
		for t in range(3):
			var pile: Array = tours[t] as Array
			var d: int = 0
			if pile.size() >= niveau:
				d = int(pile[pile.size() - niveau])
			l += _ligne(d, n) + " "
		lignes.append(l)
	var pied: String = ""
	for i in range(3 * (2 * n + 1) + 2):
		pied += "-"
	lignes.append(pied)
	lignes.append("   A" + _espaces(2 * n - 1) + "   B" + _espaces(2 * n - 1) + "   C")
	return {"ok": true, "dessin": "\n".join(lignes), "resultat": "tours a l etape " + str(k) + " sur " + str((1 << n) - 1)}

## applique le coup numero idx de la sequence optimale (n disques).
func _resoudre_coup(n: int, idx: int, src: String, aux: String, dst: String, tours: Array) -> void:
	if n == 0:
		return
	var moitie: int = (1 << (n - 1)) - 1
	if idx <= moitie:
		_resoudre_coup(n - 1, idx, src, dst, aux, tours)
	elif idx == moitie + 1:
		_deplacer(src, dst, tours)
	else:
		_resoudre_coup(n - 1, idx - moitie - 1, aux, src, dst, tours)

func _deplacer(src: String, dst: String, tours: Array) -> void:
	var si: int = src.unicode_at(0) - 65
	var di: int = dst.unicode_at(0) - 65
	var pile_s: Array = tours[si] as Array
	var pile_d: Array = tours[di] as Array
	if pile_s.is_empty():
		return
	var d: int = int(pile_s[pile_s.size() - 1])
	pile_s.remove_at(pile_s.size() - 1)
	pile_d.append(d)

func _espaces(nb: int) -> String:
	var s: String = ""
	for i in range(nb):
		s += " "
	return s

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"disques": 3, "etape": 0})
	var lignes: PackedStringArray = (r.get("dessin", "") as String).split("\n")
	if lignes.size() != 6:
		echecs += 1
		notes.append("attendu 3 lignes de tours + pied + legendes, obtenu " + str(lignes.size()))
	if not String(lignes[0]).contains("==="):
		echecs += 1
		notes.append("etape 0 : disque 3 attendu sur A")
	var r2: Dictionary = run({"disques": 3, "etape": 7})
	if not String((r2.get("dessin", "") as String).split("\n")[0]).contains("==="):
		echecs += 1
		notes.append("etape finale : disque 2 attendu sur C")
	var e1: Dictionary = run({"disques": 3, "etape": 99})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("etape hors bornes acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/hanoi_render.gd" $HanoiRender

Write-Host "[HANOIKIT] termine." -ForegroundColor Cyan
