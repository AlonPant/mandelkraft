# ============================================================================
#  build_mandelkraft_ngramkit.ps1 - MONOLITHE N-GRAMMES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL ngram_make : n-grammes de caracteres d un texte (n
#  1..8). TOOL compagnon ngram_simil : similarite de Jaccard entre les
#  ensembles de n-grammes de deux textes (0.0 a 1.0). Complement de
#  levkit (distance d edition, caractere par caractere) et de
#  semsearch (recherche semantique) : ici similarite lexicale locale,
#  utile pour rapprocher des noms quasi identiques. Plafond 2000
#  caracteres, 5000 n-grammes. Calcul pur : aucune ecriture fichier.
#  ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "ngram_make":
#        var ng_path: String = "res://addons/mandelkrafter/ai/tools/ngram_make.gd"
#        if not ResourceLoader.exists(ng_path):
#            return "ERROR: module ngramkit absent (executez build_mandelkraft_ngramkit.ps1)."
#        var ng: RefCounted = load(ng_path).new()
#        var ng_res: Dictionary = ng.call("run", args)
#        if not bool(ng_res.get("ok", false)):
#            return "ERROR: " + String(ng_res.get("error", ""))
#        return "OK: " + String(ng_res.get("resultat", ""))
#    "ngram_simil": (meme pattern avec addons/mandelkrafter/ai/tools/ngram_simil.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_ngramkit-v1-0"
# title: "build_mandelkraft_ngramkit.ps1 (v1.0)"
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

Write-Host "[NGRAMKIT] installation du module n-grammes v1.0..." -ForegroundColor Cyan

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

# 1. ngram_make.gd : TOOL ngram_make
# ---------------------------------------------------------------------------
$NgramMake = @'
extends RefCounted
## ngram_make : n-grammes de caracteres (module ngramkit).
## v1.0 : n 1..8 (defaut 3), decoupe glissante sur le texte epure
## (minuscules, lettres et chiffres, espaces compactes). Plafond 2000
## caracteres, 5000 n-grammes. Calcul pur : aucune ecriture fichier.
## ascii pur, typage strict.

const PLAFOND_TEXTE: int = 2000
const PLAFOND_NGRAMS: int = 5000

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", ""))
	var n: int = clampi(int(args.get("n", 3)), 1, 8)
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND_TEXTE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_TEXTE) + " caracteres depasse"}
	var epure: String = ""
	var dernier_espace: bool = true
	for c in texte.to_lower():
		var cl: String = String(c)
		if (cl >= "a" and cl <= "z") or (cl >= "0" and cl <= "9"):
			epure += cl
			dernier_espace = false
		elif not dernier_espace:
			epure += " "
			dernier_espace = true
	epure = epure.strip_edges()
	if epure.length() < n:
		return {"ok": false, "error": "texte epure trop court pour n=" + str(n)}
	var ngrams: PackedStringArray = PackedStringArray()
	for i in range(epure.length() - n + 1):
		if ngrams.size() >= PLAFOND_NGRAMS:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_NGRAMS) + " n-grammes depasse"}
		ngrams.append(epure.substr(i, n))
	return {"ok": true, "ngrams": Array(ngrams), "n": n, "resultat": str(ngrams.size()) + " n-gramme(s) (n=" + str(n) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "abcd", "n": 2})
	var g: Array = r.get("ngrams", []) as Array
	if g.size() != 3 or String(g[0]) != "ab" or String(g[2]) != "cd":
		echecs += 1
		notes.append("abcd n=2 : attendu [ab, bc, cd], obtenu " + str(g))
	var r2: Dictionary = run({"texte": "a  b", "n": 1})
	var g2: Array = r2.get("ngrams", []) as Array
	if g2.size() != 2:
		echecs += 1
		notes.append("espaces compactes : attendu 2 unites")
	var e1: Dictionary = run({"texte": "ab", "n": 5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte plus court que n accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/ngram_make.gd" $NgramMake

# 2. ngram_simil.gd : TOOL ngram_simil (compagnon)
# ---------------------------------------------------------------------------
$NgramSimil = @'
extends RefCounted
## ngram_simil : similarite de Jaccard sur n-grammes (module ngramkit).
## v1.0 : |intersection| / |union| des ensembles de n-grammes de deux
## textes. Recharge ngram_make du meme module. Plafonds herites.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var t1: String = String(args.get("texte1", ""))
	var t2: String = String(args.get("texte2", ""))
	var n: int = clampi(int(args.get("n", 3)), 1, 8)
	if t1 == "" or t2 == "":
		return {"ok": false, "error": "arguments texte1 et texte2 requis"}
	var maker: RefCounted = load("res://addons/mandelkrafter/ai/tools/ngram_make.gd").new()
	var r1: Dictionary = (maker as Object).call("run", {"texte": t1, "n": n})
	if not bool(r1.get("ok", false)):
		return r1
	var r2: Dictionary = (maker as Object).call("run", {"texte": t2, "n": n})
	if not bool(r2.get("ok", false)):
		return r2
	var s1: Dictionary = {}
	for g in r1.get("ngrams", []) as Array:
		s1[String(g)] = true
	var s2: Dictionary = {}
	for g in r2.get("ngrams", []) as Array:
		s2[String(g)] = true
	var inter: int = 0
	for g in s1:
		if s2.has(String(g)):
			inter += 1
	var union: int = s1.size() + s2.size() - inter
	var jaccard: float = 0.0 if union == 0 else float(inter) / float(union)
	return {"ok": true, "jaccard": snappedf(jaccard, 0.001), "resultat": "jaccard=" + str(snappedf(jaccard, 0.001)) + " (" + str(inter) + "/" + str(union) + ", n=" + str(n) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte1": "mandelkraft", "texte2": "mandelkraft", "n": 3})
	if float(r.get("jaccard", -1.0)) != 1.0:
		echecs += 1
		notes.append("textes identiques : jaccard attendu 1.0")
	var r2: Dictionary = run({"texte1": "mandelkraft", "texte2": "mandelkraf", "n": 3})
	if float(r2.get("jaccard", 0.0)) < 0.5:
		echecs += 1
		notes.append("textes proches : jaccard devrait etre eleve")
	var r3: Dictionary = run({"texte1": "abc", "texte2": "xyz", "n": 2})
	if float(r3.get("jaccard", 1.0)) != 0.0:
		echecs += 1
		notes.append("textes disjoints : jaccard attendu 0.0")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/ngram_simil.gd" $NgramSimil

Write-Host "[NGRAMKIT] termine." -ForegroundColor Cyan
