# ============================================================================
#  build_mandelkraft_morsekit.ps1 - MONOLITHE MORSE v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL morse_encode : texte -> morse (lettres separees par un
#  espace, mots par " / "). TOOL compagnon morse_decode : morse ->
#  texte. Alphabet A-Z et chiffres 0-9, caracteres inconnus ignores a
#  l encodage et signales au decomptage. Plafond 2000 caracteres.
#  Calcul pur : aucune ecriture fichier. ascii pur, typage strict,
#  pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "morse_encode":
#        var me_path: String = "res://addons/mandelkrafter/ai/tools/morse_encode.gd"
#        if not ResourceLoader.exists(me_path):
#            return "ERROR: module morsekit absent (executez build_mandelkraft_morsekit.ps1)."
#        var me: RefCounted = load(me_path).new()
#        var me_res: Dictionary = me.call("run", args)
#        if not bool(me_res.get("ok", false)):
#            return "ERROR: " + String(me_res.get("error", ""))
#        return "OK: " + String(me_res.get("resultat", ""))
#    "morse_decode": (meme pattern avec addons/mandelkrafter/ai/tools/morse_decode.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_morsekit-v1-0"
# title: "build_mandelkraft_morsekit.ps1 (v1.0)"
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

Write-Host "[MORSEKIT] installation du module morse v1.0..." -ForegroundColor Cyan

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

# 1. morse_encode.gd : TOOL morse_encode
# ---------------------------------------------------------------------------
$MorseEncode = @'
extends RefCounted
## morse_encode : texte -> morse (module morsekit).
## v1.0 : A-Z et 0-9, lettres separees par un espace, mots par " / ".
## Caracteres inconnus ignores (compteur retourne). Plafond 2000
## caracteres. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND: int = 2000
const TABLE: Dictionary = {
	"A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.", "G": "--.", "H": "....", "I": "..", "J": ".---",
	"K": "-.-", "L": ".-..", "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.", "S": "...", "T": "-",
	"U": "..-", "V": "...-", "W": ".--", "X": "-..-", "Y": "-.--", "Z": "--..",
	"0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-", "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----."
}

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).to_upper()
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var mots: PackedStringArray = texte.split(" ", false)
	var sorties: PackedStringArray = PackedStringArray()
	var ignores: int = 0
	for mot in mots:
		var lettres: PackedStringArray = PackedStringArray()
		for c in String(mot):
			if TABLE.has(String(c)):
				lettres.append(String(TABLE[String(c)]))
			else:
				ignores += 1
		if not lettres.is_empty():
			sorties.append(" ".join(lettres))
	if sorties.is_empty():
		return {"ok": false, "error": "aucun caractere encodable dans : " + texte}
	var rendu: String = " / ".join(sorties)
	return {"ok": true, "morse": rendu, "ignores": ignores, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "SOS"})
	if String(r.get("morse", "")) != "... --- ...":
		echecs += 1
		notes.append("SOS : attendu '... --- ...', obtenu '" + String(r.get("morse", "")) + "'")
	var r2: Dictionary = run({"texte": "AB CD"})
	if String(r2.get("morse", "")) != ".- -... / -.-. -..":
		echecs += 1
		notes.append("mots : separateur incorrect")
	var r3: Dictionary = run({"texte": "a!"})
	if int(r3.get("ignores", -1)) != 1:
		echecs += 1
		notes.append("caractere inconnu non compte")
	var e1: Dictionary = run({"texte": "!!!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte non encodable accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/morse_encode.gd" $MorseEncode

# 2. morse_decode.gd : TOOL morse_decode (compagnon)
# ---------------------------------------------------------------------------
$MorseDecode = @'
extends RefCounted
## morse_decode : morse -> texte (module morsekit).
## v1.0 : inverse de morse_encode (lettres espace, mots " / ").
## Sequences inconnues ignorees (compteur retourne). Plafond 2000
## caracteres. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND: int = 2000
const TABLE: Dictionary = {
	".-": "A", "-...": "B", "-.-.": "C", "-..": "D", ".": "E", "..-.": "F", "--.": "G", "....": "H", "..": "I", ".---": "J",
	"-.-": "K", ".-..": "L", "--": "M", "-.": "N", "---": "O", ".--.": "P", "--.-": "Q", ".-.": "R", "...": "S", "-": "T",
	"..-": "U", "...-": "V", ".--": "W", "-..-": "X", "-.--": "Y", "--..": "Z",
	"-----": "0", ".----": "1", "..---": "2", "...--": "3", "....-": "4", ".....": "5", "-....": "6", "--...": "7", "---..": "8", "----.": "9"
}

func run(args: Dictionary) -> Dictionary:
	var morse: String = String(args.get("morse", "")).strip_edges()
	if morse == "":
		return {"ok": false, "error": "argument morse requis"}
	if morse.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var mots: PackedStringArray = morse.split(" / ", false)
	var sorties: PackedStringArray = PackedStringArray()
	var ignores: int = 0
	for mot in mots:
		var mot_sortie: String = ""
		for lettre in String(mot).split(" ", false):
			if TABLE.has(String(lettre)):
				mot_sortie += String(TABLE[String(lettre)])
			else:
				ignores += 1
		if mot_sortie != "":
			sorties.append(mot_sortie)
	if sorties.is_empty():
		return {"ok": false, "error": "aucune sequence decodable"}
	var rendu: String = " ".join(sorties)
	return {"ok": true, "texte": rendu, "ignores": ignores, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"morse": "... --- ..."})
	if String(r.get("texte", "")) != "SOS":
		echecs += 1
		notes.append("SOS : attendu, obtenu " + String(r.get("texte", "")))
	var r2: Dictionary = run({"morse": ".- -... / -.-. -.."})
	if String(r2.get("texte", "")) != "AB CD":
		echecs += 1
		notes.append("mots : attendu AB CD, obtenu " + String(r2.get("texte", "")))
	var r3: Dictionary = run({"morse": "...... X"})
	if int(r3.get("ignores", -1)) != 2:
		echecs += 1
		notes.append("sequences inconnues mal comptees")
	var e1: Dictionary = run({"morse": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("morse vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/morse_decode.gd" $MorseDecode

Write-Host "[MORSEKIT] termine." -ForegroundColor Cyan
