# ============================================================================
#  build_mandelkraft_unpackkit.ps1 - MONOLITHE LECTURE ARCHIVES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL zip_list : contenu d une archive ZIP (noms, plafond).
#  TOOL compagnon zip_extract : extraction vers un dossier avec
#  garde-fous anti zip-bomb (plafond fichiers + octets cumules) et
#  ecriture atomique. Compagnon du TOOL mod_pack (packmod).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "zip_list":
#        var zl_path: String = "res://addons/mandelkrafter/ai/tools/zip_list.gd"
#        if not ResourceLoader.exists(zl_path):
#            return "ERROR: module unpackkit absent (executez build_mandelkraft_unpackkit.ps1)."
#        var zl: RefCounted = load(zl_path).new()
#        var zl_res: Dictionary = zl.call("run", args)
#        if not bool(zl_res.get("ok", false)):
#            return "ERROR: " + String(zl_res.get("error", ""))
#        return "OK: " + String(zl_res.get("resultat", ""))
#    "zip_extract": (même pattern avec addons/mandelkrafter/ai/tools/zip_extract.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_unpackkit-v1-0"
# title: "build_mandelkraft_unpackkit.ps1 (v1.0)"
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

Write-Host "[UNPACKKIT] installation du module lecture archives v1.0..." -ForegroundColor Cyan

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

# 1. zip_list.gd : TOOL zip_list
# ---------------------------------------------------------------------------
$ZipList = @'
extends RefCounted
## zip_list : contenu d une archive ZIP (module unpackkit).
## v1.0 : liste les entrees (fichiers et dossiers), plafond 500.
## ascii pur, typage strict.

const PLAFOND: int = 500

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "archive inexistante : " + chemin}
	var z: ZipReader = ZipReader.new()
	var err: int = z.open(chemin)
	if err != OK:
		return {"ok": false, "error": "archive illisible (code " + str(err) + ") : " + chemin}
	var entrees: PackedStringArray = z.get_files()
	z.close()
	var fichiers: PackedStringArray = PackedStringArray()
	var dossiers: PackedStringArray = PackedStringArray()
	var tronque: bool = false
	for i in range(entrees.size()):
		if i >= PLAFOND:
			tronque = true
			break
		var nom: String = String(entrees[i])
		if nom.ends_with("/"):
			dossiers.append(nom)
		else:
			fichiers.append(nom)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(fichiers.size()) + " fichier(s), " + str(dossiers.size()) + " dossier(s)" + (" (plafond atteint)" if tronque else ""))
	for v in fichiers:
		lignes.append("  " + String(v))
	return {"ok": true, "fichiers": Array(fichiers), "dossiers": Array(dossiers), "tronque": tronque, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp_zip: String = "user://zk_zip_list_test.zip"
	DirAccess.remove_absolute(tmp_zip)
	var z: ZIPPacker = ZIPPacker.new()
	if z.open(tmp_zip, ZIPPacker.APPEND_CREATE) != OK:
		return {"ok": false, "tests": 2, "echecs": 1, "notes": PackedStringArray(["creation archive impossible"]), "resultat": "ECHEC : ZIPPacker indisponible"}
	z.start_file("dossier/a.txt")
	z.store_bytes("contenu test".to_utf8_buffer())
	z.close_file()
	z.close()
	var r: Dictionary = run({"path": tmp_zip})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("list : echec")
	elif (r.get("fichiers", []) as Array).size() != 1:
		echecs += 1
		notes.append("list : 1 fichier attendu")
	var e1: Dictionary = run({"path": "user://zk_absent.zip"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("archive absente acceptee")
	DirAccess.remove_absolute(tmp_zip)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/zip_list.gd" $ZipList

# 2. zip_extract.gd : TOOL zip_extract (compagnon)
# ---------------------------------------------------------------------------
$ZipExtract = @'
extends RefCounted
## zip_extract : extraction d une archive ZIP (module unpackkit).
## v1.0 : extraction vers un dossier avec garde-fous anti zip-bomb
## (plafond fichiers + octets cumules), ecriture atomique tmp + rename.
## ascii pur, typage strict.

const PLAFOND_FICHIERS: int = 100
const PLAFOND_OCTETS: int = 67108864

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "archive inexistante : " + chemin}
	var dest: String = String(args.get("dest", ""))
	if dest == "":
		return {"ok": false, "error": "argument dest manquant"}
	var z: ZipReader = ZipReader.new()
	var err: int = z.open(chemin)
	if err != OK:
		return {"ok": false, "error": "archive illisible (code " + str(err) + ") : " + chemin}
	var entrees: PackedStringArray = z.get_files()
	var ecrits: PackedStringArray = PackedStringArray()
	var total: int = 0
	var tronque: bool = false
	for e in entrees:
		var nom: String = String(e)
		if nom.ends_with("/"):
			continue
		if ecrits.size() >= PLAFOND_FICHIERS:
			tronque = true
			break
		var donnees: PackedByteArray = z.read(nom)
		total += donnees.size()
		if total > PLAFOND_OCTETS:
			tronque = true
			break
		if nom.contains(".."):
			continue
		var cible: String = dest.path_join(nom)
		DirAccess.make_dir_recursive_absolute(cible.get_base_dir())
		if not _sauver(donnees, cible):
			z.close()
			return {"ok": false, "error": "ecriture impossible : " + cible}
		ecrits.append(cible)
	z.close()
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(ecrits.size()) + " fichier(s) extrait(s) vers " + dest + (" (plafond atteint)" if tronque else ""))
	for v in ecrits:
		lignes.append("  " + String(v))
	return {"ok": true, "fichiers": Array(ecrits), "tronque": tronque, "resultat": "\n".join(lignes)}

## ecriture atomique : tmp puis rename.
func _sauver(donnees: PackedByteArray, cible: String) -> bool:
	var tmp: String = cible + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(donnees)
	f.close()
	if not DirAccess.rename_absolute(tmp, cible):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp_zip: String = "user://zk_zip_extract_test.zip"
	var dest: String = "user://zk_zip_extract_dest"
	DirAccess.remove_absolute(tmp_zip)
	DirAccess.remove_absolute(dest + "/dossier/a.txt")
	DirAccess.remove_absolute(dest + "/dossier")
	DirAccess.remove_absolute(dest)
	var z: ZIPPacker = ZIPPacker.new()
	if z.open(tmp_zip, ZIPPacker.APPEND_CREATE) != OK:
		return {"ok": false, "tests": 2, "echecs": 1, "notes": PackedStringArray(["creation archive impossible"]), "resultat": "ECHEC : ZIPPacker indisponible"}
	z.start_file("dossier/a.txt")
	z.store_bytes("contenu test".to_utf8_buffer())
	z.close_file()
	z.close()
	var r: Dictionary = run({"path": tmp_zip, "dest": dest})
	if not bool(r.get("ok", false)) or (r.get("fichiers", []) as Array).size() != 1:
		echecs += 1
		notes.append("extract : echec")
	elif not FileAccess.file_exists(dest + "/dossier/a.txt"):
		echecs += 1
		notes.append("extract : fichier non ecrit")
	var e1: Dictionary = run({"path": "user://zk_absent.zip", "dest": dest})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("archive absente acceptee")
	DirAccess.remove_absolute(tmp_zip)
	DirAccess.remove_absolute(dest + "/dossier/a.txt")
	DirAccess.remove_absolute(dest + "/dossier")
	DirAccess.remove_absolute(dest)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/zip_extract.gd" $ZipExtract

Write-Host "[UNPACKKIT] termine." -ForegroundColor Cyan
