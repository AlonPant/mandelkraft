# ============================================================================
#  build_mandelkraft_syllabkit.ps1 - MONOLITHE SYLLABES FRANCAISES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL syllab_split : decoupe syllabique approchee d un mot
#  francais (regles CV : V-CV, VC-CV, digrammes on-gn-ph-ch retenus).
#  Approximation pour jeux et lecture, PAS une reference
#  orthographique. TOOL compagnon syllab_count : nombre de groupes
#  vocaliques (comptage rapide). Plafond 64 caracteres. Complement
#  de soundexkit (phonetique) et wordskit (nombres en lettres).
#  Calcul pur : aucune ecriture fichier. ascii pur, typage strict,
#  pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "syllab_split":
#        var ss_path: String = "res://addons/mandelkrafter/ai/tools/syllab_split.gd"
#        if not ResourceLoader.exists(ss_path):
#            return "ERROR: module syllabkit absent (executez build_mandelkraft_syllabkit.ps1)."
#        var ss: RefCounted = load(ss_path).new()
#        var ss_res: Dictionary = ss.call("run", args)
#        if not bool(ss_res.get("ok", false)):
#            return "ERROR: " + String(ss_res.get("error", ""))
#        return "OK: " + String(ss_res.get("resultat", ""))
#    "syllab_count": (meme pattern avec addons/mandelkrafter/ai/tools/syllab_count.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_syllabkit-v1-0"
# title: "build_mandelkraft_syllabkit.ps1 (v1.0)"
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

Write-Host "[SYLLABKIT] installation du module syllabes francaises v1.0..." -ForegroundColor Cyan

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

# 1. syllab_split.gd : TOOL syllab_split
# ---------------------------------------------------------------------------
$SyllabSplit = @'
extends RefCounted
## syllab_split : decoupe syllabique approchee (module syllabkit).
## v1.0 : regles simples sur voyelles (a e i o u y) : coupe entre une
## voyelle et une consonne suivie d une voyelle (V-CV) ; deux
## consonnes se separeraient (VC-CV simplifie en V-CCV attache).
## Digrammes insecables : gn, ph, ch, qu. Plafond 64 caracteres.
## ascii pur, typage strict.

const PLAFOND_MOT: int = 64
const VOYELLES: String = "aeiouy"
const DIGRAMMES: Array = ["gn", "ph", "ch", "qu"]

func _est_voyelle(c: String) -> bool:
	return VOYELLES.contains(c)

func _digramme_en(mot: String, i: int) -> bool:
	if i + 1 >= mot.length():
		return false
	var duo: String = mot.substr(i, 2)
	for d in DIGRAMMES:
		if duo == String(d):
			return true
	return false

## indices de coupure du mot (apres chaque position retournee).
func _coupures(mot: String) -> PackedInt32Array:
	var coupes: PackedInt32Array = PackedInt32Array()
	var i: int = 1
	while i < mot.length() - 1:
		var c: String = mot[i]
		var suiv: String = mot[i + 1]
		if _est_voyelle(c) and not _est_voyelle(suiv):
			if i + 2 < mot.length() and _est_voyelle(mot[i + 2]) and not _digramme_en(mot, i + 1):
				coupes.append(i + 1)
				i += 2
				continue
		i += 1
	return coupes

func run(args: Dictionary) -> Dictionary:
	var mot: String = String(args.get("mot", "")).to_lower()
	if mot == "":
		return {"ok": false, "error": "argument mot requis"}
	if mot.length() > PLAFOND_MOT:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_MOT) + " caracteres depasse"}
	for c in mot:
		if not ((c >= "a" and c <= "z") or c == "-" or c == "'"):
			return {"ok": false, "error": "lettres a-z uniquement (ascii), caractere refuse : " + String(c)}
	var coupes: PackedInt32Array = _coupures(mot)
	if coupes.is_empty():
		return {"ok": true, "syllabes": [mot], "nb": 1, "resultat": mot + " : 1 syllabe"}
	var syllabes: PackedStringArray = PackedStringArray()
	var debut: int = 0
	for fin in coupes:
		syllabes.append(mot.substr(debut, fin - debut))
		debut = fin
	syllabes.append(mot.substr(debut))
	return {"ok": true, "syllabes": Array(syllabes), "nb": syllabes.size(), "resultat": "-".join(syllabes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"mot": "bonjour"})
	if String(r.get("resultat", "")) != "bon-jour":
		echecs += 1
		notes.append("bonjour : attendu bon-jour, obtenu " + String(r.get("resultat", "")))
	var r2: Dictionary = run({"mot": "chat"})
	if int(r2.get("nb", 2)) != 1:
		echecs += 1
		notes.append("chat : digramme ch inseparable, 1 syllabe attendue")
	var r3: Dictionary = run({"mot": "ligne"})
	if String(r3.get("resultat", "")) != "li-gne":
		echecs += 1
		notes.append("ligne : attendu li-gne (gn inseparable), obtenu " + String(r3.get("resultat", "")))
	var e1: Dictionary = run({"mot": "chateau"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("accent accepte (ascii pur requis)")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/syllab_split.gd" $SyllabSplit

# 2. syllab_count.gd : TOOL syllab_count (compagnon)
# ---------------------------------------------------------------------------
$SyllabCount = @'
extends RefCounted
## syllab_count : comptage de groupes vocaliques (module syllabkit).
## v1.0 : nombre de groupes de voyelles consecutives = estimation du
## nombre de syllabes (rapide, sans decoupe). Plafond 64 caracteres.
## ascii pur, typage strict.

const PLAFOND_MOT: int = 64
const VOYELLES: String = "aeiouy"

func run(args: Dictionary) -> Dictionary:
	var mot: String = String(args.get("mot", "")).to_lower()
	if mot == "":
		return {"ok": false, "error": "argument mot requis"}
	if mot.length() > PLAFOND_MOT:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_MOT) + " caracteres depasse"}
	var groupes: int = 0
	var en_groupe: bool = false
	for c in mot:
		var v: bool = VOYELLES.contains(c)
		if v and not en_groupe:
			groupes += 1
		en_groupe = v
	return {"ok": true, "syllabes": maxi(groupes, 1), "resultat": str(maxi(groupes, 1)) + " groupe(s) vocalique(s)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if int(run({"mot": "bonjour"}).get("syllabes", 0)) != 2:
		echecs += 1
		notes.append("bonjour : 2 groupes attendus (on, ou)")
	if int(run({"mot": "chateau"}).get("syllabes", 0)) != 2:
		echecs += 1
		notes.append("chateau : 2 groupes attendus (a, eau)")
	if int(run({"mot": "brrr"}).get("syllabes", 0)) != 1:
		echecs += 1
		notes.append("sans voyelle : minimum 1 attendu")
	var e1: Dictionary = run({"mot": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("mot vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/syllab_count.gd" $SyllabCount

Write-Host "[SYLLABKIT] termine." -ForegroundColor Cyan
