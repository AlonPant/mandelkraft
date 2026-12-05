# ============================================================================
#  build_mandelkraft_natokit.ps1 - MONOLITHE ALPHABET OCSAN v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL nato_encode : epelle un texte dans l alphabet OCSAN
#  (nato) : Alfa, Bravo, Charlie... chiffres en mots. TOOL compagnon
#  nato_decode : inverse (accepte majuscules/minuscules). Utile pour
#  dicter des identifiants sans erreur dans les notes et les journaux.
#  Plafond 500 caracteres. Calcul pur : aucune ecriture fichier.
#  ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "nato_encode":
#        var ne_path: String = "res://addons/mandelkrafter/ai/tools/nato_encode.gd"
#        if not ResourceLoader.exists(ne_path):
#            return "ERROR: module natokit absent (executez build_mandelkraft_natokit.ps1)."
#        var ne: RefCounted = load(ne_path).new()
#        var ne_res: Dictionary = ne.call("run", args)
#        if not bool(ne_res.get("ok", false)):
#            return "ERROR: " + String(ne_res.get("error", ""))
#        return "OK: " + String(ne_res.get("resultat", ""))
#    "nato_decode": (meme pattern avec addons/mandelkrafter/ai/tools/nato_decode.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_natokit-v1-0"
# title: "build_mandelkraft_natokit.ps1 (v1.0)"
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

Write-Host "[NATOKIT] installation du module alphabet OCSAN v1.0..." -ForegroundColor Cyan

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

# 1. nato_encode.gd : TOOL nato_encode
# ---------------------------------------------------------------------------
$NatoEncode = @'
extends RefCounted
## nato_encode : epelage OCSAN (module natokit).
## v1.0 : A-Z -> Alfa..Zulu, 0-9 -> Zero..Niner, autres caracteres
## ignores (compteur retourne). Plafond 500 caracteres. Calcul pur :
## aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 500
const LETTRES: PackedStringArray = ["Alfa", "Bravo", "Charlie", "Delta", "Echo", "Foxtrot", "Golf", "Hotel", "India", "Juliett", "Kilo", "Lima", "Mike", "November", "Oscar", "Papa", "Quebec", "Romeo", "Sierra", "Tango", "Uniform", "Victor", "Whiskey", "X-ray", "Yankee", "Zulu"]
const CHIFFRES: PackedStringArray = ["Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Niner"]

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).to_upper()
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var mots: PackedStringArray = PackedStringArray()
	var ignores: int = 0
	for c in texte:
		var code: int = c.unicode_at(0)
		if code >= 65 and code <= 90:
			mots.append(LETTRES[code - 65])
		elif code >= 48 and code <= 57:
			mots.append(CHIFFRES[code - 48])
		else:
			ignores += 1
	if mots.is_empty():
		return {"ok": false, "error": "aucun caractere encodable"}
	var rendu: String = " ".join(mots)
	return {"ok": true, "mots": Array(mots), "ignores": ignores, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "AB"})
	if String(r.get("resultat", "")) != "Alfa Bravo":
		echecs += 1
		notes.append("AB : attendu 'Alfa Bravo'")
	var r2: Dictionary = run({"texte": "Z9"})
	if String(r2.get("resultat", "")) != "Zulu Niner":
		echecs += 1
		notes.append("Z9 : attendu 'Zulu Niner'")
	var r3: Dictionary = run({"texte": "a-1"})
	if int(r3.get("ignores", -1)) != 1:
		echecs += 1
		notes.append("tiret : devrait etre compte comme ignore")
	var e1: Dictionary = run({"texte": "!!!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte non encodable accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/nato_encode.gd" $NatoEncode

# 2. nato_decode.gd : TOOL nato_decode (compagnon)
# ---------------------------------------------------------------------------
$NatoDecode = @'
extends RefCounted
## nato_decode : inverse de l epelage OCSAN (module natokit).
## v1.0 : accepte la casse quelconque, mots separes par des espaces,
## mots inconnus ignores (compteur retourne). Plafond 500 mots.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 500
const TABLE: Dictionary = {
	"alfa": "A", "bravo": "B", "charlie": "C", "delta": "D", "echo": "E", "foxtrot": "F", "golf": "G", "hotel": "H", "india": "I", "juliett": "J",
	"kilo": "K", "lima": "L", "mike": "M", "november": "N", "oscar": "O", "papa": "P", "quebec": "Q", "romeo": "R", "sierra": "S", "tango": "T",
	"uniform": "U", "victor": "V", "whiskey": "W", "x-ray": "X", "yankee": "Y", "zulu": "Z",
	"zero": "0", "one": "1", "two": "2", "three": "3", "four": "4", "five": "5", "six": "6", "seven": "7", "eight": "8", "niner": "9"
}

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).strip_edges()
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	var mots: PackedStringArray = texte.to_lower().split(" ", false)
	if mots.size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " mots depasse"}
	var sortie: String = ""
	var ignores: int = 0
	for mot in mots:
		if TABLE.has(String(mot)):
			sortie += String(TABLE[String(mot)])
		else:
			ignores += 1
	if sortie == "":
		return {"ok": false, "error": "aucun mot OCSAN reconnu"}
	return {"ok": true, "texte": sortie, "ignores": ignores, "resultat": sortie}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "Alfa Bravo Charlie"})
	if String(r.get("texte", "")) != "ABC":
		echecs += 1
		notes.append("attendu ABC, obtenu " + String(r.get("texte", "")))
	var r2: Dictionary = run({"texte": "zulu niner"})
	if String(r2.get("texte", "")) != "Z9":
		echecs += 1
		notes.append("attendu Z9, obtenu " + String(r2.get("texte", "")))
	var r3: Dictionary = run({"texte": "alfa inconnu bravo"})
	if int(r3.get("ignores", -1)) != 1:
		echecs += 1
		notes.append("mot inconnu mal compte")
	var e1: Dictionary = run({"texte": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/nato_decode.gd" $NatoDecode

Write-Host "[NATOKIT] termine." -ForegroundColor Cyan
