# ============================================================================
#  build_mandelkraft_railfencekit.ps1 - MONOLITHE CHEMIN DE FER v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL railfence_encode : chiffrement en zigzag (rail fence,
#  2..20 rails). TOOL compagnon railfence_decode : dechiffrement par
#  reconstruction du parcours. Plafond 2000 caracteres. Chiffrement
#  classique : PAS un outil de securite. Calcul pur : aucune ecriture
#  fichier. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "railfence_encode":
#        var re_path: String = "res://addons/mandelkrafter/ai/tools/railfence_encode.gd"
#        if not ResourceLoader.exists(re_path):
#            return "ERROR: module railfencekit absent (executez build_mandelkraft_railfencekit.ps1)."
#        var re: RefCounted = load(re_path).new()
#        var re_res: Dictionary = re.call("run", args)
#        if not bool(re_res.get("ok", false)):
#            return "ERROR: " + String(re_res.get("error", ""))
#        return "OK: " + String(re_res.get("resultat", ""))
#    "railfence_decode": (meme pattern avec addons/mandelkrafter/ai/tools/railfence_decode.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_railfencekit-v1-0"
# title: "build_mandelkraft_railfencekit.ps1 (v1.0)"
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

Write-Host "[RAILFENCEKIT] installation du module chemin de fer v1.0..." -ForegroundColor Cyan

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

# 1. railfence_encode.gd : TOOL railfence_encode
# ---------------------------------------------------------------------------
$RailfenceEncode = @'
extends RefCounted
## railfence_encode : chiffrement rail fence (module railfencekit).
## v1.0 : ecriture en zigzag sur 2..20 rails, lecture ligne par
## ligne. Plafond 2000 caracteres. Calcul pur : aucune ecriture
## fichier. ascii pur, typage strict.

const PLAFOND_TEXTE: int = 2000
const PLAFOND_RAILS: int = 20

## numero de rail du caractere d indice i (zigzag 0..rails-1).
func _rail_de(i: int, rails: int) -> int:
	var cycle: int = 2 * rails - 2
	var pos: int = i % cycle
	if pos < rails:
		return pos
	return cycle - pos

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", ""))
	var rails: int = int(args.get("rails", 3))
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND_TEXTE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_TEXTE) + " caracteres depasse"}
	if rails < 2 or rails > PLAFOND_RAILS:
		return {"ok": false, "error": "rails doit etre compris entre 2 et " + str(PLAFOND_RAILS)}
	if rails >= texte.length() and texte.length() > 1:
		return {"ok": false, "error": "plus de rails que de caracteres : chiffrement sans effet"}
	var lignes: Array = []
	for r in range(rails):
		lignes.append("")
	for i in range(texte.length()):
		var r: int = _rail_de(i, rails)
		lignes[r] = String(lignes[r]) + texte[i]
	var encode: String = "".join(PackedStringArray(lignes))
	return {"ok": true, "encode": encode, "resultat": encode}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "WEAREDISCOVEREDFLEEATONCE", "rails": 3})
	if String(r.get("encode", "")) != "WECRLTEERDSOEEFEAOCAIVDEN":
		echecs += 1
		notes.append("exemple canonique : attendu WECRLTEERDSOEEFEAOCAIVDEN, obtenu " + String(r.get("encode", "")))
	var r2: Dictionary = run({"texte": "AB", "rails": 2})
	if String(r2.get("encode", "")) != "AB":
		echecs += 1
		notes.append("2 caracteres, 2 rails : attendu AB")
	var e1: Dictionary = run({"texte": "abc", "rails": 1})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("1 rail accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/railfence_encode.gd" $RailfenceEncode

# 2. railfence_decode.gd : TOOL railfence_decode (compagnon)
# ---------------------------------------------------------------------------
$RailfenceDecode = @'
extends RefCounted
## railfence_decode : dechiffrement rail fence (module railfencekit).
## v1.0 : reconstruit le parcours zigzag, place les caracteres de
## l encode dans l ordre, puis lit le zigzag. Plafond 2000
## caracteres. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND_TEXTE: int = 2000
const PLAFOND_RAILS: int = 20

func _rail_de(i: int, rails: int) -> int:
	var cycle: int = 2 * rails - 2
	var pos: int = i % cycle
	if pos < rails:
		return pos
	return cycle - pos

func run(args: Dictionary) -> Dictionary:
	var encode: String = String(args.get("encode", ""))
	var rails: int = int(args.get("rails", 3))
	if encode == "":
		return {"ok": false, "error": "argument encode requis"}
	if encode.length() > PLAFOND_TEXTE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_TEXTE) + " caracteres depasse"}
	if rails < 2 or rails > PLAFOND_RAILS:
		return {"ok": false, "error": "rails doit etre compris entre 2 et " + str(PLAFOND_RAILS)}
	var par_rail: PackedInt32Array = PackedInt32Array()
	par_rail.resize(rails)
	for i in range(encode.length()):
		par_rail[_rail_de(i, rails)] += 1
	var decode: String = ""
	var indices: PackedInt32Array = PackedInt32Array()
	indices.resize(rails)
	for i in range(encode.length()):
		var r: int = _rail_de(i, rails)
		decode += encode[indices[r]]
		indices[r] += 1
	return {"ok": true, "texte": decode, "resultat": decode}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"encode": "WECRLTEERDSOEEFEAOCAIVDEN", "rails": 3})
	if String(r.get("texte", "")) != "WEAREDISCOVEREDFLEEATONCE":
		echecs += 1
		notes.append("dechiffrement canonique echoue : " + String(r.get("texte", "")))
	var encodeur: RefCounted = load("res://addons/mandelkrafter/ai/tools/railfence_encode.gd").new()
	var re: Dictionary = (encodeur as Object).call("run", {"texte": "attaque a l aube", "rails": 4})
	var rd: Dictionary = run({"encode": String(re.get("encode", "")), "rails": 4})
	if String(rd.get("texte", "")) != "attaque a l aube":
		echecs += 1
		notes.append("aller-retour 4 rails echoue")
	var e1: Dictionary = run({"encode": "abc", "rails": 25})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("25 rails accepte (plafond 20)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/railfence_decode.gd" $RailfenceDecode

Write-Host "[RAILFENCEKIT] termine." -ForegroundColor Cyan
