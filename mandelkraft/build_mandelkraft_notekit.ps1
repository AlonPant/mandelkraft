# ============================================================================
#  build_mandelkraft_notekit.ps1 - MONOLITHE THEORIE MUSICALE v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL note_freq : nom de note (A4, C#3, Eb2) -> frequence en
#  Hz (temperament egal, diapason parametrable 415..465). TOOL
#  compagnon scale_gen : gammes et modes (majeur, mineur naturel et
#  harmonique, dorien, phrygien, lydien, mixolydien, locrien) avec
#  noms et frequences. Complement d audiokit : audio_tone prend une
#  frequence brute ; notekit fournit les frequences justes. Calcul
#  pur : aucune ecriture fichier. ascii pur, typage strict, pas de
#  lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "note_freq":
#        var nf_path: String = "res://addons/mandelkrafter/ai/tools/note_freq.gd"
#        if not ResourceLoader.exists(nf_path):
#            return "ERROR: module notekit absent (executez build_mandelkraft_notekit.ps1)."
#        var nf: RefCounted = load(nf_path).new()
#        var nf_res: Dictionary = nf.call("run", args)
#        if not bool(nf_res.get("ok", false)):
#            return "ERROR: " + String(nf_res.get("error", ""))
#        return "OK: " + String(nf_res.get("resultat", ""))
#    "scale_gen": (meme pattern avec addons/mandelkrafter/ai/tools/scale_gen.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_notekit-v1-0"
# title: "build_mandelkraft_notekit.ps1 (v1.0)"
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

Write-Host "[NOTEKIT] installation du module theorie musicale v1.0..." -ForegroundColor Cyan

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

# 1. note_freq.gd : TOOL note_freq
# ---------------------------------------------------------------------------
$NoteFreq = @'
extends RefCounted
## note_freq : nom de note -> frequence (module notekit).
## v1.0 : temperament egal, reference A4 = diapason (415..465, defaut
## 440). Formats : A4, C#3, Eb2 (diese ou bemol). Frequence plafonnee
## 16..20000 Hz. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const DEMI_TONS: Dictionary = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

func _index(note: String) -> Dictionary:
	var s: String = note.strip_edges()
	if s.length() < 2:
		return {}
	var lettre: String = s.substr(0, 1).to_upper()
	if not DEMI_TONS.has(lettre):
		return {}
	var alt: int = 0
	var reste: String = s.substr(1)
	if reste.begins_with("#"):
		alt = 1
		reste = reste.substr(1)
	elif reste.begins_with("b"):
		alt = -1
		reste = reste.substr(1)
	if not reste.is_valid_int():
		return {}
	var octave: int = int(reste)
	if octave < 0 or octave > 9:
		return {}
	return {"index": octave * 12 + int(DEMI_TONS[lettre]) + alt, "octave": octave, "lettre": lettre, "alt": alt}

func run(args: Dictionary) -> Dictionary:
	var note: String = String(args.get("note", ""))
	var diapason: float = clampf(float(args.get("diapason", 440.0)), 415.0, 465.0)
	if note == "":
		return {"ok": false, "error": "argument note requis (ex : A4, C#3, Eb2)"}
	var info: Dictionary = _index(note)
	if info.is_empty():
		return {"ok": false, "error": "note invalide : " + note + " (ex : A4, C#3, Eb2)"}
	var index_a4: int = 4 * 12 + 9
	var demi: int = int(info["index"]) - index_a4
	var freq: float = diapason * pow(2.0, float(demi) / 12.0)
	if freq < 16.0 or freq > 20000.0:
		return {"ok": false, "error": "frequence hors audible (16..20000 Hz) : " + str(snappedf(freq, 0.1))}
	return {"ok": true, "freq": snappedf(freq, 0.01), "resultat": note + " = " + str(snappedf(freq, 0.01)) + " Hz (A4=" + str(snappedf(diapason, 0.1)) + " Hz)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"note": "A4"})
	if float(r.get("freq", 0.0)) != 440.0:
		echecs += 1
		notes.append("A4 : attendu 440, obtenu " + String(r.get("freq", "")))
	var r2: Dictionary = run({"note": "A5"})
	if float(r2.get("freq", 0.0)) != 880.0:
		echecs += 1
		notes.append("A5 : attendu 880")
	var r3: Dictionary = run({"note": "C4"})
	if float(r3.get("freq", 0.0)) < 261.6 or float(r3.get("freq", 0.0)) > 261.7:
		echecs += 1
		notes.append("C4 : attendu environ 261.63")
	var e1: Dictionary = run({"note": "H4"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("note H acceptee")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/note_freq.gd" $NoteFreq

# 2. scale_gen.gd : TOOL scale_gen (compagnon)
# ---------------------------------------------------------------------------
$ScaleGen = @'
extends RefCounted
## scale_gen : gammes et modes (module notekit).
## v1.0 : tonique (ex : C, F#, Bb) + mode parmi majeur, mineur,
## harmonique, dorien, phrygien, lydien, mixolydien, locrien. Retourne
## les noms (dieses) et les frequences (A4 = diapason). Calcul pur :
## aucune ecriture fichier. ascii pur, typage strict.

const NOMS: PackedStringArray = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
const MODES: Dictionary = {
	"majeur": [2, 2, 1, 2, 2, 2, 1],
	"mineur": [2, 1, 2, 2, 1, 2, 2],
	"harmonique": [2, 1, 2, 2, 1, 3, 1],
	"dorien": [2, 1, 2, 2, 2, 1, 2],
	"phrygien": [1, 2, 2, 2, 1, 2, 2],
	"lydien": [2, 2, 2, 1, 2, 2, 1],
	"mixolydien": [2, 2, 1, 2, 2, 1, 2],
	"locrien": [1, 2, 2, 1, 2, 2, 2]
}

func run(args: Dictionary) -> Dictionary:
	var tonique: String = String(args.get("tonique", "C")).strip_edges()
	var mode: String = String(args.get("mode", "majeur"))
	var diapason: float = clampf(float(args.get("diapason", 440.0)), 415.0, 465.0)
	if not MODES.has(mode):
		return {"ok": false, "error": "mode inconnu : " + mode + " (majeur, mineur, harmonique, dorien, phrygien, lydien, mixolydien, locrien)"}
	var nf: RefCounted = load("res://addons/mandelkrafter/ai/tools/note_freq.gd").new()
	var base: Dictionary = (nf as Object).call("_index", tonique + "4")
	if base.is_empty():
		return {"ok": false, "error": "tonique invalide : " + tonique}
	var pas: Array = MODES[mode]
	var index: int = int(base["index"])
	var noms: PackedStringArray = PackedStringArray()
	var freqs: Array = []
	noms.append(NOMS[index % 12])
	var r0: Dictionary = (nf as Object).call("run", {"note": NOMS[index % 12] + "4", "diapason": diapason})
	freqs.append(float(r0.get("freq", 0.0)))
	for p in pas:
		index += int(p)
		var nom: String = String(NOMS[index % 12])
		var octave: int = index / 12
		noms.append(nom + str(octave))
		var ri: Dictionary = (nf as Object).call("run", {"note": nom + str(octave), "diapason": diapason})
		freqs.append(float(ri.get("freq", 0.0)))
	return {"ok": true, "noms": Array(noms), "freqs": freqs, "mode": mode, "resultat": mode + " de " + tonique + " : " + ", ".join(noms)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"tonique": "C", "mode": "majeur"})
	var noms: Array = r.get("noms", []) as Array
	if noms.size() != 8 or String(noms[0]) != "C4" or String(noms[4]) != "G4" or String(noms[7]) != "C5":
		echecs += 1
		notes.append("majeur de C : sequence incorrecte")
	var r2: Dictionary = run({"tonique": "A", "mode": "mineur"})
	var noms2: Array = r2.get("noms", []) as Array
	if String(noms2[2]) != "C5" or String(noms2[6]) != "G5":
		echecs += 1
		notes.append("mineur de A : sequence incorrecte")
	var e1: Dictionary = run({"tonique": "C", "mode": "blues"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("mode inconnu accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/scale_gen.gd" $ScaleGen

Write-Host "[NOTEKIT] termine." -ForegroundColor Cyan
