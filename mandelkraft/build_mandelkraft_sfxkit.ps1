# ============================================================================
#  build_mandelkraft_sfxkit.ps1 - MONOLITHE SFX PROCEDURAUX v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL sfx_gen : generation de fichiers WAV 16 bits mono
#  proceduraux (bip, explosion, pickup, laser), graine deterministe,
#  ecriture atomique tmp + rename. TOOL compagnon sfx_preset : presets
#  parametres. ascii pur, typage strict.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "sfx_gen":
#        var sg_path: String = "res://addons/mandelkrafter/ai/tools/sfx_gen.gd"
#        if not ResourceLoader.exists(sg_path):
#            return "ERROR: module sfxkit absent (executez build_mandelkraft_sfxkit.ps1)."
#        var sg: RefCounted = load(sg_path).new()
#        var sg_res: Dictionary = sg.call("run", args)
#        if not bool(sg_res.get("ok", false)):
#            return "ERROR: " + String(sg_res.get("error", ""))
#        return "OK: " + String(sg_res.get("resultat", ""))
#    "sfx_preset": (même pattern avec addons/mandelkrafter/ai/tools/sfx_preset.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_sfxkit-v1-0"
# title: "build_mandelkraft_sfxkit.ps1 (v1.0)"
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

Write-Host "[SFXKIT] installation du module sfx proceduraux v1.0..." -ForegroundColor Cyan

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

# 1. sfx_gen.gd : TOOL sfx_gen
# ---------------------------------------------------------------------------
$SfxGen = @'
extends RefCounted
## sfx_gen : generation de WAV proceduraux (module sfxkit).
## v1.0 : formes bip (sinus), explosion (bruit decroissant), pickup
## (frequence montante), laser (frequence descendante). WAV 16 bits
## mono 22050 Hz, graine deterministe, ecriture atomique. ascii pur.

const TAUX: int = 22050
const ENTETE: int = 44

func run(args: Dictionary) -> Dictionary:
	var type: String = String(args.get("type", "bip"))
	if not ["bip", "explosion", "pickup", "laser"].has(type):
		return {"ok": false, "error": "type inconnu : " + type + " (bip, explosion, pickup, laser)"}
	var duree_ms: int = clampi(int(args.get("duree_ms", 200)), 10, 5000)
	var freq: int = clampi(int(args.get("freq", 440)), 20, 8000)
	var dest: String = String(args.get("dest", "user://zk_sfx_" + type + ".wav"))
	var n: int = TAUX * duree_ms / 1000
	var donnees: PackedByteArray = PackedByteArray()
	donnees.resize(n * 2)
	_rng.seed = int(args.get("graine", 42))
	for i in range(n):
		var t: float = float(i) / float(TAUX)
		var progression: float = float(i) / float(maxi(n, 1))
		var val: float = 0.0
		match type:
			"bip":
				val = sin(TAU * float(freq) * t) * (1.0 - progression)
			"explosion":
				val = (_rng.randf() * 2.0 - 1.0) * exp(-4.0 * progression)
			"pickup":
				val = sin(TAU * float(freq) * (1.0 + 2.0 * progression) * t) * (1.0 - progression)
			"laser":
				val = sin(TAU * float(freq) * (1.0 - 0.8 * progression) * t) * (1.0 - progression)
		var s: int = int(clampf(val, -1.0, 1.0) * 32000.0)
		donnees.encode_s16(i * 2, s)
	if not _sauver_wav(donnees, dest):
		return {"ok": false, "error": "sauvegarde impossible : " + dest}
	var taille: int = ENTETE + donnees.size()
	return {"ok": true, "dest": dest, "octets": taille, "resultat": "WAV " + type + " ecrit : " + dest + " (" + str(duree_ms) + " ms, " + str(taille) + " octets, graine " + str(_rng.seed) + ")"}

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

## ecriture atomique : tmp puis rename.
func _sauver_wav(pcm: PackedByteArray, dest: String) -> bool:
	var wav: PackedByteArray = PackedByteArray()
	_pousse_texte(wav, "RIFF")
	_pousse_u32(wav, 36 + pcm.size())
	_pousse_texte(wav, "WAVE")
	_pousse_texte(wav, "fmt ")
	_pousse_u32(wav, 16)
	_pousse_u16(wav, 1)
	_pousse_u16(wav, 1)
	_pousse_u32(wav, TAUX)
	_pousse_u32(wav, TAUX * 2)
	_pousse_u16(wav, 2)
	_pousse_u16(wav, 16)
	_pousse_texte(wav, "data")
	_pousse_u32(wav, pcm.size())
	wav.append_array(pcm)
	var parent: String = dest.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = dest + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(wav)
	f.close()
	if not DirAccess.rename_absolute(tmp, dest):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func _pousse_texte(wav: PackedByteArray, texte: String) -> void:
	for i in range(texte.length()):
		wav.append(texte.unicode_at(i) & 0xFF)

func _pousse_u32(wav: PackedByteArray, valeur: int) -> void:
	wav.append(valeur & 0xFF)
	wav.append((valeur >> 8) & 0xFF)
	wav.append((valeur >> 16) & 0xFF)
	wav.append((valeur >> 24) & 0xFF)

func _pousse_u16(wav: PackedByteArray, valeur: int) -> void:
	wav.append(valeur & 0xFF)
	wav.append((valeur >> 8) & 0xFF)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var dest: String = "user://zk_sfx_test.wav"
	DirAccess.remove_absolute(dest)
	var r: Dictionary = run({"type": "bip", "duree_ms": 50, "dest": dest})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("gen : echec")
	elif not FileAccess.file_exists(dest):
		echecs += 1
		notes.append("gen : fichier absent")
	elif FileAccess.open(dest, FileAccess.READ).get_length() <= ENTETE:
		echecs += 1
		notes.append("gen : fichier vide")
	var e1: Dictionary = run({"type": "inconnu"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("type inconnu accepte")
	DirAccess.remove_absolute(dest)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sfx_gen.gd" $SfxGen

# 2. sfx_preset.gd : TOOL sfx_preset (compagnon)
# ---------------------------------------------------------------------------
$SfxPreset = @'
extends RefCounted
## sfx_preset : presets de sons (module sfxkit).
## v1.0 : presets parametres (bip, explosion, pickup, laser, clic,
## alerte) delegates a sfx_gen. ascii pur, typage strict.

const PRESETS: Dictionary = {
	"bip": {"type": "bip", "duree_ms": 120, "freq": 880},
	"explosion": {"type": "explosion", "duree_ms": 600, "freq": 100},
	"pickup": {"type": "pickup", "duree_ms": 250, "freq": 523},
	"laser": {"type": "laser", "duree_ms": 400, "freq": 1200},
	"clic": {"type": "bip", "duree_ms": 30, "freq": 2000},
	"alerte": {"type": "laser", "duree_ms": 800, "freq": 300}
}

func run(args: Dictionary) -> Dictionary:
	var preset: String = String(args.get("preset", ""))
	if not PRESETS.has(preset):
		var noms: PackedStringArray = PackedStringArray()
		for cle in PRESETS:
			noms.append(String(cle))
		return {"ok": false, "error": "preset inconnu : " + preset + " (" + ", ".join(noms) + ")"}
	var params: Dictionary = PRESETS[preset]
	var sg_path: String = "res://addons/mandelkrafter/ai/tools/sfx_gen.gd"
	if not ResourceLoader.exists(sg_path):
		return {"ok": false, "error": "module sfx_gen absent (executez build_mandelkraft_sfxkit.ps1)"}
	var sg: RefCounted = load(sg_path).new()
	var dest: String = String(args.get("dest", "user://zk_sfx_" + preset + ".wav"))
	var r: Dictionary = sg.call("run", {"type": params.get("type", "bip"), "duree_ms": int(params.get("duree_ms", 200)), "freq": int(params.get("freq", 440)), "graine": int(args.get("graine", 42)), "dest": dest})
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": String(r.get("error", "generation impossible"))}
	return {"ok": true, "preset": preset, "dest": dest, "resultat": "preset " + preset + " : " + String(r.get("resultat", ""))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var dest: String = "user://zk_sfx_preset_test.wav"
	DirAccess.remove_absolute(dest)
	var r: Dictionary = run({"preset": "explosion", "dest": dest})
	if not bool(r.get("ok", false)) or not FileAccess.file_exists(dest):
		echecs += 1
		notes.append("preset : echec")
	var e1: Dictionary = run({"preset": "inconnu"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("preset inconnu accepte")
	DirAccess.remove_absolute(dest)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sfx_preset.gd" $SfxPreset

Write-Host "[SFXKIT] termine." -ForegroundColor Cyan
