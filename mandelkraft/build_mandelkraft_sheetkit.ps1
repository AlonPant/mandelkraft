# ============================================================================
#  build_mandelkraft_sheetkit.ps1 - MONOLITHE SPRITESHEETS v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL sheet_plan : grille de frames d une spritesheet (regions
#  x/y/w/h, marges et espacement). TOOL compagnon sheet_slice : decoupe
#  d un PNG en frames individuelles (plafond 256, ecriture atomique
#  tmp + rename). ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "sheet_plan":
#        var sp_path: String = "res://addons/mandelkrafter/ai/tools/sheet_plan.gd"
#        if not ResourceLoader.exists(sp_path):
#            return "ERROR: module sheetkit absent (executez build_mandelkraft_sheetkit.ps1)."
#        var sp: RefCounted = load(sp_path).new()
#        var sp_res: Dictionary = sp.call("run", args)
#        if not bool(sp_res.get("ok", false)):
#            return "ERROR: " + String(sp_res.get("error", ""))
#        return "OK: " + String(sp_res.get("resultat", ""))
#    "sheet_slice": (même pattern avec addons/mandelkrafter/ai/tools/sheet_slice.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_sheetkit-v1-0"
# title: "build_mandelkraft_sheetkit.ps1 (v1.0)"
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

Write-Host "[SHEETKIT] installation du module spritesheets v1.0..." -ForegroundColor Cyan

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

# 1. sheet_plan.gd : TOOL sheet_plan
# ---------------------------------------------------------------------------
$SheetPlan = @'
extends RefCounted
## sheet_plan : grille de frames d une spritesheet (module sheetkit).
## v1.0 : calcule les regions (x, y, w, h) de chaque frame a partir de
## la taille de frame, du nombre de colonnes/lignes, des marges et de
## l espacement. Pur calcul, plafond 1024 frames. ascii pur.

const PLAFOND: int = 1024

func run(args: Dictionary) -> Dictionary:
	var fw: int = int(args.get("frame_w", 32))
	var fh: int = int(args.get("frame_h", 32))
	var colonnes: int = int(args.get("colonnes", 4))
	var lignes: int = int(args.get("lignes", 1))
	var marge: int = int(args.get("marge", 0))
	var espacement: int = int(args.get("espacement", 0))
	if fw < 1 or fh < 1:
		return {"ok": false, "error": "frame_w et frame_h doivent etre >= 1"}
	if colonnes < 1 or lignes < 1:
		return {"ok": false, "error": "colonnes et lignes doivent etre >= 1"}
	if colonnes * lignes > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " frames depasse"}
	var regions: Array = []
	for ligne in range(lignes):
		for colonne in range(colonnes):
			var x: int = marge + colonne * (fw + espacement)
			var y: int = marge + ligne * (fh + espacement)
			regions.append({"frame": ligne * colonnes + colonne, "x": x, "y": y, "w": fw, "h": fh})
	var taille_l: int = 2 * marge + colonnes * fw + (colonnes - 1) * espacement
	var taille_h: int = 2 * marge + lignes * fh + (lignes - 1) * espacement
	var lignes_txt: PackedStringArray = PackedStringArray()
	lignes_txt.append(str(regions.size()) + " frame(s), plan " + str(taille_l) + "x" + str(taille_h) + " px")
	for r in regions:
		var region: Dictionary = r
		lignes_txt.append("  frame " + str(region.get("frame", 0)) + " : Rect2i(" + str(region.get("x", 0)) + ", " + str(region.get("y", 0)) + ", " + str(region.get("w", 0)) + ", " + str(region.get("h", 0)) + ")")
	return {"ok": true, "regions": regions, "plan": {"largeur": taille_l, "hauteur": taille_h}, "resultat": "\n".join(lignes_txt)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"frame_w": 16, "frame_h": 16, "colonnes": 3, "lignes": 2, "marge": 2, "espacement": 1})
	if not bool(r.get("ok", false)) or (r.get("regions", []) as Array).size() != 6:
		echecs += 1
		notes.append("plan : 6 frames attendues")
	else:
		var regions: Array = r.get("regions", [])
		var premiere: Dictionary = regions[0]
		if int(premiere.get("x", -1)) != 2 or int(premiere.get("y", -1)) != 2:
			echecs += 1
			notes.append("plan : premiere region incorrecte")
		var deuxieme: Dictionary = regions[1]
		if int(deuxieme.get("x", -1)) != 2 + 16 + 1:
			echecs += 1
			notes.append("plan : espacement non applique")
	var plan: Dictionary = r.get("plan", {})
	if int(plan.get("largeur", 0)) != 2 * 2 + 3 * 16 + 2 * 1:
		echecs += 1
		notes.append("plan : largeur totale incorrecte")
	var e1: Dictionary = run({"frame_w": 0, "colonnes": 1, "lignes": 1})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("frame_w=0 accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sheet_plan.gd" $SheetPlan

# 2. sheet_slice.gd : TOOL sheet_slice (compagnon)
# ---------------------------------------------------------------------------
$SheetSlice = @'
extends RefCounted
## sheet_slice : decoupe d une spritesheet en frames (module sheetkit).
## v1.0 : charge le PNG, decoupe selon la grille (marge, espacement),
## sauvegarde chaque frame en PNG (plafond 256, ecriture atomique
## tmp + rename). ascii pur, typage strict.

const PLAFOND: int = 256

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier inexistant : " + chemin}
	var fw: int = int(args.get("frame_w", 32))
	var fh: int = int(args.get("frame_h", 32))
	if fw < 1 or fh < 1:
		return {"ok": false, "error": "frame_w et frame_h doivent etre >= 1"}
	var marge: int = int(args.get("marge", 0))
	var espacement: int = int(args.get("espacement", 0))
	var dest: String = String(args.get("dest", ""))
	if dest == "":
		dest = chemin.get_base_dir().path_join("frames")
	var img: Image = Image.load_from_file(chemin)
	if img == null:
		return {"ok": false, "error": "image illisible : " + chemin}
	var w: int = img.get_width()
	var h: int = img.get_height()
	var colonnes: int = (w - 2 * marge + espacement) / (fw + espacement)
	var lignes: int = (h - 2 * marge + espacement) / (fh + espacement)
	if colonnes < 1 or lignes < 1:
		return {"ok": false, "error": "grille vide : image " + str(w) + "x" + str(h) + " trop petite pour des frames " + str(fw) + "x" + str(fh)}
	if colonnes * lignes > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " frames depasse (" + str(colonnes * lignes) + ")"}
	DirAccess.make_dir_recursive_absolute(dest)
	var ecrites: PackedStringArray = PackedStringArray()
	var numero: int = 0
	for ligne in range(lignes):
		for colonne in range(colonnes):
			if numero >= PLAFOND:
				break
			var x: int = marge + colonne * (fw + espacement)
			var y: int = marge + ligne * (fh + espacement)
			if x + fw > w or y + fh > h:
				numero += 1
				continue
			var frame: Image = Image.create(fw, fh, false, img.get_format())
			frame.blit_rect(img, Rect2i(x, y, fw, fh), Vector2i.ZERO)
			var cible: String = dest.path_join("frame_%03d.png" % numero)
			if not _sauver_png(frame, cible):
				return {"ok": false, "error": "sauvegarde impossible : " + cible}
			ecrites.append(cible)
			numero += 1
	var lignes_txt: PackedStringArray = PackedStringArray()
	lignes_txt.append(str(ecrites.size()) + " frame(s) ecrite(s) dans " + dest)
	for v in ecrites:
		lignes_txt.append("  " + String(v))
	return {"ok": true, "frames": Array(ecrites), "resultat": "\n".join(lignes_txt)}

## ecriture atomique : tmp puis rename.
func _sauver_png(frame: Image, cible: String) -> bool:
	var tmp: String = cible + ".tmp.png"
	var err: int = frame.save_png(tmp)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return false
	if not DirAccess.rename_absolute(tmp, cible):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_sheet_test"
	DirAccess.remove_absolute(tmp + "/sheet.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_000.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_001.png")
	DirAccess.remove_absolute(tmp + "/frames")
	DirAccess.remove_absolute(tmp)
	DirAccess.make_dir_recursive_absolute(tmp)
	var img: Image = Image.create(32, 16, false, Image.FORMAT_RGB8)
	img.fill(Color(1.0, 0.0, 0.0))
	img.save_png(tmp + "/sheet.png")
	var r: Dictionary = run({"path": tmp + "/sheet.png", "frame_w": 16, "frame_h": 16, "dest": tmp + "/frames"})
	if not bool(r.get("ok", false)) or (r.get("frames", []) as Array).size() != 2:
		echecs += 1
		notes.append("slice : 2 frames attendues")
	elif not FileAccess.file_exists(tmp + "/frames/frame_000.png"):
		echecs += 1
		notes.append("slice : frame_000.png absent")
	var e1: Dictionary = run({"path": "user://zk_absent.png", "frame_w": 16, "frame_h": 16})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("image absente acceptee")
	DirAccess.remove_absolute(tmp + "/sheet.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_000.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_001.png")
	DirAccess.remove_absolute(tmp + "/frames")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sheet_slice.gd" $SheetSlice

Write-Host "[SHEETKIT] termine." -ForegroundColor Cyan
