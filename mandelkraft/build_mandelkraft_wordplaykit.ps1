# ============================================================================
#  build_mandelkraft_wordplaykit.ps1 - MONOLITHE JEUX DE MOTS v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL anagram : compare deux mots (normalisation minuscules +
#  tri des lettres) ou filtre une liste d anagrammes d un mot. TOOL
#  compagnon palindrome : test d une phrase (lettres et chiffres
#  seulement, casse ignoree). Complement de levkit (distance d edition)
#  et de soundexkit (phonetique) : ici correspondance exacte de
#  lettres. Calcul pur : aucune ecriture fichier. Plafonds partout.
#  ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "anagram":
#        var an_path: String = "res://addons/mandelkrafter/ai/tools/anagram.gd"
#        if not ResourceLoader.exists(an_path):
#            return "ERROR: module wordplaykit absent (executez build_mandelkraft_wordplaykit.ps1)."
#        var an: RefCounted = load(an_path).new()
#        var an_res: Dictionary = an.call("run", args)
#        if not bool(an_res.get("ok", false)):
#            return "ERROR: " + String(an_res.get("error", ""))
#        return "OK: " + String(an_res.get("resultat", ""))
#    "palindrome": (meme pattern avec addons/mandelkrafter/ai/tools/palindrome.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_wordplaykit-v1-0"
# title: "build_mandelkraft_wordplaykit.ps1 (v1.0)"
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

Write-Host "[WORDPLAYKIT] installation du module jeux de mots v1.0..." -ForegroundColor Cyan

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

# 1. anagram.gd : TOOL anagram
# ---------------------------------------------------------------------------
$Anagram = @'
extends RefCounted
## anagram : detection d anagrammes (module wordplaykit).
## v1.0 : normalisation (minuscules, lettres seules, tri) puis
## comparaison. Sans "liste" : compare mot1 et mot2. Avec "liste"
## (plafond 200 mots) : retourne les mots de la liste anagrammes du mot.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 200

func _normalise(s: String) -> String:
	var lettres: PackedStringArray = PackedStringArray()
	for c in s.to_lower():
		var cl: String = String(c)
		if cl >= "a" and cl <= "z":
			lettres.append(cl)
	lettres.sort()
	return "".join(lettres)

func run(args: Dictionary) -> Dictionary:
	var mot: String = String(args.get("mot1", String(args.get("mot", ""))))
	if mot == "":
		return {"ok": false, "error": "argument mot1 (ou mot) requis"}
	var norme: String = _normalise(mot)
	if args.has("liste"):
		var brut: Variant = args.get("liste", [])
		if not (brut is Array):
			return {"ok": false, "error": "liste doit etre un tableau de mots"}
		if (brut as Array).size() > PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " mots depasse"}
	var trouve: PackedStringArray = PackedStringArray()
	if args.has("liste"):
		for m in args.get("liste", []) as Array:
			var mm: String = String(m).strip_edges()
			if mm == "" or mm == mot:
				continue
			if _normalise(mm) == norme:
				trouve.append(mm)
		return {"ok": true, "anagrammes": Array(trouve), "resultat": str(trouve.size()) + " anagramme(s) de " + mot}
	var mot2: String = String(args.get("mot2", ""))
	if mot2 == "":
		return {"ok": false, "error": "argument mot2 requis (ou liste=<tableau>)"}
	var est: bool = _normalise(mot2) == norme
	return {"ok": true, "anagrammes": est, "resultat": (mot + " et " + mot2 + " : " + ("anagrammes" if est else "non"))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"mot1": "chien", "mot2": "niche"})
	if not bool(r.get("anagrammes", false)):
		echecs += 1
		notes.append("chien/niche : devrait etre anagrammes")
	var r2: Dictionary = run({"mot": "chien", "liste": ["niche", "chat", "ChIeN"]})
	var tr: Array = r2.get("anagrammes", []) as Array
	if tr.size() != 2 or String(tr[0]) != "niche" or String(tr[1]) != "ChIeN":
		echecs += 1
		notes.append("liste : attendu [niche, ChIeN], obtenu " + str(tr))
	var r3: Dictionary = run({"mot1": "chien", "mot2": "chat"})
	if bool(r3.get("anagrammes", true)):
		echecs += 1
		notes.append("chien/chat : ne devraient pas etre anagrammes")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/anagram.gd" $Anagram

# 2. palindrome.gd : TOOL palindrome (compagnon)
# ---------------------------------------------------------------------------
$Palindrome = @'
extends RefCounted
## palindrome : test de palindrome (module wordplaykit).
## v1.0 : normalisation (minuscules, lettres et chiffres seulement),
## puis lecture miroir. Plafond 10000 caracteres. Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 10000

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", ""))
	if texte == "":
		return {"ok": false, "error": "argument texte requis"}
	if texte.length() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
	var epure: String = ""
	for c in texte.to_lower():
		var cl: String = String(c)
		if (cl >= "a" and cl <= "z") or (cl >= "0" and cl <= "9"):
			epure += cl
	if epure.length() < 2:
		return {"ok": false, "error": "au moins 2 lettres ou chiffres requis"}
	var inverse: String = ""
	for i in range(epure.length() - 1, -1, -1):
		inverse += String(epure[i])
	var est: bool = epure == inverse
	return {"ok": true, "palindrome": est, "epure": epure, "resultat": texte + " : " + ("palindrome" if est else "non")}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "Esope reste ici et se repose"})
	if not bool(r.get("palindrome", false)):
		echecs += 1
		notes.append("Esope : devrait etre palindrome")
	var r2: Dictionary = run({"texte": "1-2-1"})
	if not bool(r2.get("palindrome", false)):
		echecs += 1
		notes.append("121 : devrait etre palindrome")
	var r3: Dictionary = run({"texte": "bonjour"})
	if bool(r3.get("palindrome", true)):
		echecs += 1
		notes.append("bonjour : ne devrait pas etre palindrome")
	var e1: Dictionary = run({"texte": "!!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte sans lettres accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/palindrome.gd" $Palindrome

Write-Host "[WORDPLAYKIT] termine." -ForegroundColor Cyan
