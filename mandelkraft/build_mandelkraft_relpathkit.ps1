# ============================================================================
#  build_mandelkraft_relpathkit.ps1 - MONOLITHE CHEMINS RELATIFS v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL rel_path : chemin relatif d un chemin vers un autre
#  (res:// ou user://), sans access disque (purment lexical). TOOL
#  compagnon rel_join : recompose le chemin absolu depuis une base et
#  un chemin relatif (avec gestion des ..). Ne remplace pas path_norm
#  (normalisation) ni dir_diff (comparaison de dossiers). ascii pur,
#  typage strict.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "rel_path":
#        var rp_path: String = "res://addons/mandelkrafter/ai/tools/rel_path.gd"
#        if not ResourceLoader.exists(rp_path):
#            return "ERROR: module relpathkit absent (executez build_mandelkraft_relpathkit.ps1)."
#        var rp: RefCounted = load(rp_path).new()
#        var rp_res: Dictionary = rp.call("run", args)
#        if not bool(rp_res.get("ok", false)):
#            return "ERROR: " + String(rp_res.get("error", ""))
#        return "OK: " + String(rp_res.get("resultat", ""))
#    "rel_join": (meme pattern avec addons/mandelkrafter/ai/tools/rel_join.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_relpathkit-v1-0"
# title: "build_mandelkraft_relpathkit.ps1 (v1.0)"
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

Write-Host "[RELPATHKIT] installation du module chemins relatifs v1.0..." -ForegroundColor Cyan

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

# 1. rel_path.gd : TOOL rel_path
# ---------------------------------------------------------------------------
$RelPath = @'
extends RefCounted
## rel_path : chemin relatif lexical entre deux chemins (module relpathkit).
## v1.0 : purement lexical (aucun access disque). Les deux chemins
## doivent partager le meme scheme (res:// ou user://). Retourne un
## chemin relatif type "../scripts/main.gd". ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var depuis: String = String(args.get("depuis", ""))
	var vers: String = String(args.get("vers", ""))
	if depuis == "" or vers == "":
		return {"ok": false, "error": "arguments depuis et vers requis"}
	var d: PackedStringArray = _segments(depuis)
	var v: PackedStringArray = _segments(vers)
	if d.is_empty() or v.is_empty():
		return {"ok": false, "error": "chemins invalides (res:// ou user:// attendus)"}
	if d[0] != v[0]:
		return {"ok": false, "error": "schemes differents : " + String(d[0]) + " vs " + String(v[0])}
	# le dernier segment de "depuis" est traite comme fichier : on part de son dossier.
	var dd: PackedStringArray = PackedStringArray(d)
	if dd.size() > 1:
		dd.remove_at(dd.size() - 1)
	var commun: int = 0
	while commun < dd.size() and commun < v.size() and String(dd[commun]) == String(v[commun]):
		commun += 1
	var parties: PackedStringArray = PackedStringArray()
	for i in range(dd.size() - commun):
		parties.append("..")
	for i in range(commun, v.size()):
		parties.append(String(v[i]))
	var relatif: String = "./" if parties.is_empty() else "/".join(parties)
	return {"ok": true, "relatif": relatif, "resultat": relatif}

func _segments(chemin: String) -> PackedStringArray:
	var scheme: String = ""
	var reste: String = chemin
	if chemin.begins_with("res://"):
		scheme = "res:"
		reste = chemin.substr(6)
	elif chemin.begins_with("user://"):
		scheme = "user:"
		reste = chemin.substr(7)
	else:
		return PackedStringArray()
	var segs: PackedStringArray = PackedStringArray()
	segs.append(scheme)
	for s in reste.split("/", false):
		if String(s) == "." :
			continue
		segs.append(s)
	return segs

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"depuis": "res://scenes/main.tscn", "vers": "res://scripts/main.gd"})
	if String(r.get("relatif", "")) != "../scripts/main.gd":
		echecs += 1
		notes.append("attendu ../scripts/main.gd, obtenu " + String(r.get("relatif", "")))
	var r2: Dictionary = run({"depuis": "res://scripts/a.gd", "vers": "res://scripts/b.gd"})
	if String(r2.get("relatif", "")) != "b.gd":
		echecs += 1
		notes.append("meme dossier : attendu b.gd, obtenu " + String(r2.get("relatif", "")))
	var e1: Dictionary = run({"depuis": "res://a.gd", "vers": "user://b.gd"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("schemes differents acceptes")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/rel_path.gd" $RelPath

# 2. rel_join.gd : TOOL rel_join (compagnon)
# ---------------------------------------------------------------------------
$RelJoin = @'
extends RefCounted
## rel_join : recomposition d un chemin absolu (module relpathkit).
## v1.0 : base (res:// ou user://, fichier ou dossier) + chemin
## relatif (avec ../) = chemin absolu lexical. Inverse de rel_path.
## ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var base: String = String(args.get("base", ""))
	var relatif: String = String(args.get("relatif", ""))
	if base == "" or relatif == "":
		return {"ok": false, "error": "arguments base et relatif requis"}
	var segs: PackedStringArray = _segments(base)
	if segs.is_empty():
		return {"ok": false, "error": "base invalide (res:// ou user:// attendue)"}
	if segs.size() > 1 and not base.ends_with("/"):
		segs.remove_at(segs.size() - 1)
	for partie in relatif.split("/", false):
		var p: String = String(partie)
		if p == ".":
			continue
		elif p == "..":
			if segs.size() <= 1:
				return {"ok": false, "error": "remontee au-dela de la racine " + String(segs[0])}
			segs.remove_at(segs.size() - 1)
		else:
			segs.append(p)
	var absolu: String = String(segs[0]) + "//" + "/".join(segs.slice(1))
	return {"ok": true, "absolu": absolu, "resultat": absolu}

func _segments(chemin: String) -> PackedStringArray:
	var scheme: String = ""
	var reste: String = chemin
	if chemin.begins_with("res://"):
		scheme = "res:"
		reste = chemin.substr(6)
	elif chemin.begins_with("user://"):
		scheme = "user:"
		reste = chemin.substr(7)
	else:
		return PackedStringArray()
	var segs: PackedStringArray = PackedStringArray()
	segs.append(scheme)
	for s in reste.split("/", false):
		segs.append(s)
	return segs

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"base": "res://scenes/main.tscn", "relatif": "../scripts/main.gd"})
	if String(r.get("absolu", "")) != "res://scripts/main.gd":
		echecs += 1
		notes.append("attendu res://scripts/main.gd, obtenu " + String(r.get("absolu", "")))
	var r2: Dictionary = run({"base": "res://addons/mandelkrafter/", "relatif": "addons/mandelkrafter/ai/tools/x.gd"})
	if String(r2.get("absolu", "")) != "res://addons/mandelkrafter/ai/tools/x.gd":
		echecs += 1
		notes.append("base dossier : obtenu " + String(r2.get("absolu", "")))
	var e1: Dictionary = run({"base": "res://a.gd", "relatif": "../../../x.gd"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("remontee hors racine acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/rel_join.gd" $RelJoin

Write-Host "[RELPATHKIT] termine." -ForegroundColor Cyan
