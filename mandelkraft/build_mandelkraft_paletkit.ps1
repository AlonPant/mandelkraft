# ============================================================================
#  build_mandelkraft_paletkit.ps1 - MONOLITHE PALETTES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL palette_extract : couleurs dominantes d une image
#  (echantillonnage plafonne, quantification 4 bits/canal, tri sans
#  lambda). TOOL compagnon palette_export : export de la palette en
#  snippet GDScript, liste hex ou Gradient.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "palette_extract":
#        var pe_path: String = "res://addons/mandelkrafter/ai/tools/palette_extract.gd"
#        if not ResourceLoader.exists(pe_path):
#            return "ERROR: module paletkit absent (executez build_mandelkraft_paletkit.ps1)."
#        var pe: RefCounted = load(pe_path).new()
#        var pe_res: Dictionary = pe.call("run", args)
#        if not bool(pe_res.get("ok", false)):
#            return "ERROR: " + String(pe_res.get("error", ""))
#        return "OK: " + String(pe_res.get("resultat", ""))
#    "palette_export": (meme pattern avec addons/mandelkrafter/ai/tools/palette_export.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_paletkit-v1-0"
# title: "build_mandelkraft_paletkit.ps1 (v1.0)"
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

Write-Host "[PALETKIT] installation du module palettes v1.0..." -ForegroundColor Cyan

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

# 1. palette_extract.gd : TOOL palette_extract
# ---------------------------------------------------------------------------
$PaletteExtract = @'
extends RefCounted
## palette_extract : couleurs dominantes d une image (module paletkit).
## v1.0 : echantillonnage plafonne (4096 pixels max), quantification
## 4 bits par canal, tri par occurrence via methode nommee (pas de
## lambda). ascii pur, typage strict.

const MAX_ECHANTILLONS: int = 4096

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier inexistant : " + chemin}
	var n: int = int(args.get("n", 6))
	if n < 1 or n > 32:
		return {"ok": false, "error": "n doit etre entre 1 et 32"}
	var img: Image = Image.load_from_file(chemin)
	if img == null:
		return {"ok": false, "error": "image illisible : " + chemin}
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w < 1 or h < 1:
		return {"ok": false, "error": "image vide"}
	var pas: int = int(sqrt(float(w * h) / float(MAX_ECHANTILLONS)))
	if pas < 1:
		pas = 1
	var compteur: Dictionary = {}
	var total: int = 0
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			var c: Color = img.get_pixel(x, y)
			var cle: int = (int(c.r * 255.0) >> 4) * 256 + (int(c.g * 255.0) >> 4) * 16 + (int(c.b * 255.0) >> 4)
			compteur[cle] = int(compteur.get(cle, 0)) + 1
			total += 1
			x += pas
		y += pas
	var paires: Array = []
	for cle in compteur:
		paires.append([int(compteur[cle]), cle])
	paires.sort_custom(_tri_occurrence)
	var couleurs: PackedStringArray = PackedStringArray()
	for i in range(mini(n, paires.size())):
		var cle: int = int(paires[i][1])
		var part: float = float(paires[i][0]) / float(maxi(total, 1)) * 100.0
		var hex: String = "#%02x%02x%02x" % [(cle >> 8) * 17, ((cle >> 4) & 15) * 17, (cle & 15) * 17]
		couleurs.append(hex + " (" + str(snappedf(part, 0.1)) + "%)")
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(couleurs.size()) + " couleur(s) dominante(s) de " + chemin + " (" + str(total) + " echantillons)")
	for v in couleurs:
		lignes.append("  " + String(v))
	return {"ok": true, "couleurs": Array(couleurs), "resultat": "\n".join(lignes)}

## comparateur nomme (convention : pas de lambda).
func _tri_occurrence(a: Array, b: Array) -> bool:
	return int(a[0]) > int(b[0])

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_palette_test.png"
	DirAccess.remove_absolute(tmp)
	var img: Image = Image.create(16, 16, false, Image.FORMAT_RGB8)
	img.fill(Color(1.0, 0.0, 0.0))
	img.save_png(tmp)
	var r: Dictionary = run({"path": tmp, "n": 3})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("extract : echec")
	elif (r.get("couleurs", []) as Array).is_empty():
		echecs += 1
		notes.append("extract : aucune couleur")
	elif not String((r.get("couleurs", []) as Array)[0]).begins_with("#ff0000"):
		echecs += 1
		notes.append("extract : rouge attendu en premier")
	var e1: Dictionary = run({"path": "user://zk_absent.png"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("image absente acceptee")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/palette_extract.gd" $PaletteExtract

# 2. palette_export.gd : TOOL palette_export (compagnon)
# ---------------------------------------------------------------------------
$PaletteExport = @'
extends RefCounted
## palette_export : export d une palette extraite (module paletkit).
## v1.0 : formats gd (const PackedColorArray), txt (lignes hex),
## gradient (snippet Gradient). Reutilise palette_extract. ascii pur.

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	var format: String = String(args.get("format", "txt"))
	if not ["gd", "txt", "gradient"].has(format):
		return {"ok": false, "error": "format inconnu : " + format + " (gd, txt, gradient)"}
	var pe_path: String = "res://addons/mandelkrafter/ai/tools/palette_extract.gd"
	if not ResourceLoader.exists(pe_path):
		return {"ok": false, "error": "module palette_extract absent (executez build_mandelkraft_paletkit.ps1)"}
	var pe: RefCounted = load(pe_path).new()
	var ex: Dictionary = pe.call("run", {"path": chemin, "n": int(args.get("n", 6))})
	if not bool(ex.get("ok", false)):
		return {"ok": false, "error": String(ex.get("error", "extraction impossible"))}
	var hexs: PackedStringArray = PackedStringArray()
	for v in ex.get("couleurs", []) as Array:
		hexs.append(String(v).split(" ")[0])
	var nom: String = String(args.get("nom", "PALETTE"))
	var lignes: PackedStringArray = PackedStringArray()
	match format:
		"txt":
			for v in hexs:
				lignes.append(String(v))
		"gd":
			var couleurs_gd: PackedStringArray = PackedStringArray()
			for v in hexs:
				couleurs_gd.append("Color(\"" + String(v) + "\")")
			lignes.append("const " + nom.to_upper() + ": PackedColorArray = PackedColorArray([" + ", ".join(couleurs_gd) + "])")
		"gradient":
			lignes.append("var g := Gradient.new()")
			var n: int = hexs.size()
			for i in range(n):
				var offset: float = 0.0 if n == 1 else float(i) / float(n - 1)
				lignes.append("g.add_point(" + str(snappedf(offset, 0.001)) + ", Color(\"" + String(hexs[i]) + "\"))")
	var resultat: String = "\n".join(lignes)
	return {"ok": true, "format": format, "couleurs": Array(hexs), "resultat": resultat}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_palette_export_test.png"
	DirAccess.remove_absolute(tmp)
	var img: Image = Image.create(8, 8, false, Image.FORMAT_RGB8)
	img.fill(Color(0.0, 0.0, 1.0))
	img.save_png(tmp)
	for format in ["txt", "gd", "gradient"]:
		var r: Dictionary = run({"path": tmp, "format": format, "n": 2})
		if not bool(r.get("ok", false)) or String(r.get("resultat", "")) == "":
			echecs += 1
			notes.append("export " + format + " : echec")
	var e1: Dictionary = run({"path": tmp, "format": "csv"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("format inconnu accepte")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/palette_export.gd" $PaletteExport

Write-Host "[PALETKIT] termine." -ForegroundColor Cyan
