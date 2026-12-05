# ============================================================================
#  build_mandelkraft_whatsnewkit.ps1 - MONOLITHE NOVEAUTES v1.1
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.1 : ecriture atomique (tmp + rename) de la note markdown.
#  v1.0 : TOOL whatsnew : extraction du journal de versions dans les
#  en-tetes des monolithes build_*.ps1 d un dossier (lignes " vX.Y : ..."),
#  agregation par version ou par fichier. TOOL compagnon release_note :
#  note de version markdown a partir des entrees extraites (filtre par
#  version, ecriture optionnelle).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "whatsnew":
#        var wn_path: String = "res://addons/mandelkrafter/ai/tools/whatsnew.gd"
#        if not ResourceLoader.exists(wn_path):
#            return "ERROR: module whatsnewkit absent (executez build_mandelkraft_whatsnewkit.ps1)."
#        var wn: RefCounted = load(wn_path).new()
#        var wn_res: Dictionary = wn.call("run", args)
#        if not bool(wn_res.get("ok", false)):
#            return "ERROR: " + String(wn_res.get("error", ""))
#        return "OK: " + String(wn_res.get("resultat", ""))
#    "release_note": (même pattern avec addons/mandelkrafter/ai/tools/release_note.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_whatsnewkit-v1-1"
# title: "build_mandelkraft_whatsnewkit.ps1 (v1.1)"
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

Write-Host "[WHATSNEWKIT] installation du module nouveautes v1.0..." -ForegroundColor Cyan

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

# 1. whatsnew.gd : TOOL whatsnew
# ---------------------------------------------------------------------------
$WhatsNew = @'
extends RefCounted
## whatsnew : journal de versions des monolithes (module whatsnewkit).
## v1.0 : extraction des lignes de changelog " vX.Y : ..." dans les
## en-tetes des build_*.ps1 ; actions fichier (un monolithe) et dossier
## (agregation, plafond 200 fichiers, 2000 entrees). ascii pur, typage strict.

const PLAFOND_FICHIERS: int = 200
const PLAFOND_ENTREES: int = 2000

func _extraire_fichier(chemin: String) -> Array:
	var entrees: Array = []
	var brut: String = FileAccess.get_file_as_string(chemin)
	if brut == "" and not FileAccess.file_exists(chemin):
		return entrees
	var nom: String = chemin.get_file()
	var lignes: PackedStringArray = brut.split("\n")
	var regex: RegEx = RegEx.new()
	regex.compile("^#\\s+v(\\d+[._]\\d+)\\s*:\\s*(.+)$")
	for l_v in lignes:
		var m: RegExMatch = regex.search(String(l_v))
		if m != null:
			entrees.append({"version": String(m.get_string(1)).replace("_", "."), "texte": String(m.get_string(2)).strip_edges(), "fichier": nom})
			if entrees.size() >= PLAFOND_ENTREES:
				break
	return entrees

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "dossier"))
	match action:
		"fichier":
			var chemin: String = String(args.get("path", args.get("chemin", "")))
			if chemin == "":
				return {"ok": false, "error": "argument path manquant"}
			var entrees: Array = _extraire_fichier(chemin)
			if entrees.is_empty():
				return {"ok": false, "error": "aucune entree de changelog dans : " + chemin}
			var lignes: PackedStringArray = PackedStringArray()
			for e_v in entrees:
				var ed: Dictionary = e_v
				lignes.append("v" + String(ed["version"]) + " : " + String(ed["texte"]))
			return {"ok": true, "entrees": entrees, "resultat": "\n".join(lignes)}
		"dossier":
			var dossier: String = String(args.get("dossier", "res://"))
			var dir: DirAccess = DirAccess.open(dossier)
			if dir == null:
				return {"ok": false, "error": "dossier inaccessible : " + dossier}
			var tous: Array = []
			dir.list_dir_begin()
			var nom: String = dir.get_next()
			var nb_fichiers: int = 0
			while nom != "" and nb_fichiers < PLAFOND_FICHIERS:
				if not dir.current_is_dir() and nom.begins_with("build_") and nom.ends_with(".ps1"):
					tous.append_array(_extraire_fichier(dossier.path_join(nom)))
					nb_fichiers += 1
				nom = dir.get_next()
			dir.list_dir_end()
			if tous.is_empty():
				return {"ok": false, "error": "aucun changelog trouve dans : " + dossier}
			var par_version: Dictionary = {}
			for e_v in tous:
				var ed: Dictionary = e_v
				var v: String = String(ed["version"])
				if not par_version.has(v):
					par_version[v] = []
				(par_version[v] as Array).append(ed)
			var versions: Array = par_version.keys()
			versions.sort()
			versions.reverse()
			var lignes_v: PackedStringArray = PackedStringArray()
			for v in versions.slice(0, 30):
				lignes_v.append("== v" + String(v) + " (" + str((par_version[String(v)] as Array).size()) + " entree(s)) ==")
				for e_v in par_version[String(v)] as Array:
					var ed: Dictionary = e_v
					lignes_v.append("  [" + String(ed["fichier"]) + "] " + String(ed["texte"]))
			return {"ok": true, "versions": versions, "entrees": tous, "resultat": "\n".join(lignes_v)}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (fichier, dossier)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var rep: String = "user://zk_whatsnew"
	DirAccess.make_dir_recursive_absolute(rep)
	var contenu: String = "#  build_mandelkraft_test.ps1 - MONOLITHE TEST v1.0\n#  v1.1 : ajout de la fonctionnalite A.\n#  v1.2 : correction de B.\nfunc rien() -> void:\n\treturn\n"
	var f: FileAccess = FileAccess.open(rep + "/build_mandelkraft_test.ps1", FileAccess.WRITE)
	f.store_string(contenu)
	f.close()
	var r1: Dictionary = run({"action": "fichier", "path": rep + "/build_mandelkraft_test.ps1"})
	if not bool(r1.get("ok", false)) or (r1.get("entrees", []) as Array).size() != 2:
		echecs += 1
		notes.append("fichier : 2 entrees attendues")
	var r2: Dictionary = run({"action": "dossier", "dossier": rep})
	if not bool(r2.get("ok", false)) or (r2.get("versions", []) as Array).size() != 2:
		echecs += 1
		notes.append("dossier : 2 versions attendues")
	else:
		var vs: Array = r2["versions"]
		if String(vs[0]) != "1.2":
			echecs += 1
			notes.append("versions : tri decroissant attendu (1.2 d'abord)")
	DirAccess.remove_absolute(rep + "/build_mandelkraft_test.ps1")
	DirAccess.remove_absolute(rep)
	var e1: Dictionary = run({"action": "fichier", "path": "user://zk_inexistant.ps1"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("fichier inexistant accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/whatsnew.gd" $WhatsNew

# 2. release_note.gd : TOOL release_note (compagnon)
# ---------------------------------------------------------------------------
$ReleaseNote = @'
extends RefCounted
## release_note : note de version markdown (module whatsnewkit).
## v1.0 : s appuie sur whatsnew (chargement croise) pour extraire les
## entrees d une version donnee et produire une note markdown (titre,
## sections par monolithe). ecriture optionnelle. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var version: String = String(args.get("version", "")).lstrip("v")
	if version == "":
		return {"ok": false, "error": "argument version manquant"}
	var dossier: String = String(args.get("dossier", "res://"))
	var chemin_wn: String = "res://addons/mandelkrafter/ai/tools/whatsnew.gd"
	if not ResourceLoader.exists(chemin_wn):
		return {"ok": false, "error": "module whatsnew introuvable : executez d abord le monolithe whatsnewkit"}
	var wn: RefCounted = load(chemin_wn).new()
	var r: Dictionary = (wn as Object).call("run", {"action": "dossier", "dossier": dossier})
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": String(r.get("error", ""))}
	var cible: Array = []
	for e_v in r.get("entrees", []) as Array:
		var ed: Dictionary = e_v
		if String(ed["version"]) == version:
			cible.append(ed)
	if cible.is_empty():
		return {"ok": false, "error": "aucune entree pour la version v" + version}
	cible.sort_custom(_tri_fichier)
	var md: PackedStringArray = PackedStringArray()
	md.append("# Note de version v" + version)
	md.append("")
	md.append(str(cible.size()) + " changement(s) :")
	md.append("")
	var courant: String = ""
	for e_v in cible:
		var ed: Dictionary = e_v
		if String(ed["fichier"]) != courant:
			courant = String(ed["fichier"])
			md.append("## " + courant)
		md.append("- " + String(ed["texte"]))
	var texte_md: String = "\n".join(md) + "\n"
	var chemin_out: String = String(args.get("path", ""))
	if chemin_out != "":
		var tmp_out: String = chemin_out + ".tmp"
		var f: FileAccess = FileAccess.open(tmp_out, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture impossible : " + chemin_out}
		f.store_string(texte_md)
		f.close()
		if not DirAccess.rename_absolute(tmp_out, chemin_out):
			DirAccess.remove_absolute(tmp_out)
			return {"ok": false, "error": "renommage impossible : " + chemin_out}
	var resume: String = "note v" + version + " : " + str(cible.size()) + " changement(s)"
	if chemin_out != "":
		resume += ", ecrite dans " + chemin_out
	return {"ok": true, "markdown": texte_md, "resultat": resume}

func _tri_fichier(a: Variant, b: Variant) -> bool:
	return String((a as Dictionary)["fichier"]) < String((b as Dictionary)["fichier"])

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var rep: String = "user://zk_release"
	DirAccess.make_dir_recursive_absolute(rep)
	var f: FileAccess = FileAccess.open(rep + "/build_mandelkraft_test.ps1", FileAccess.WRITE)
	f.store_string("#  v2.0 : fonctionnalite X.\n#  v2.1 : correctif Y.\n")
	f.close()
	var chemin_wn: String = "res://addons/mandelkrafter/ai/tools/whatsnew.gd"
	if not ResourceLoader.exists(chemin_wn):
		DirAccess.remove_absolute(rep + "/build_mandelkraft_test.ps1")
		DirAccess.remove_absolute(rep)
		return {"ok": true, "tests": 0, "echecs": 0, "notes": PackedStringArray(["whatsnew absent : tests de charges croises ignores"]), "resultat": "OK : tests croises ignores (whatsnew absent)"}
	var r1: Dictionary = run({"version": "2.0", "dossier": rep})
	if not bool(r1.get("ok", false)) or not String(r1.get("markdown", "")).contains("fonctionnalite X"):
		echecs += 1
		notes.append("note 2.0 : markdown incorrect")
	var r2: Dictionary = run({"version": "2.1", "dossier": rep, "path": rep + "/note.md"})
	if not bool(r2.get("ok", false)) or FileAccess.get_file_as_string(rep + "/note.md") != String(r2.get("markdown", "")):
		echecs += 1
		notes.append("note 2.1 : ecriture incorrecte")
	var e1: Dictionary = run({"version": "9.9", "dossier": rep})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("version inexistante acceptee")
	DirAccess.remove_absolute(rep + "/build_mandelkraft_test.ps1")
	DirAccess.remove_absolute(rep + "/note.md")
	DirAccess.remove_absolute(rep)
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/release_note.gd" $ReleaseNote

Write-Host "[WHATSNEWKIT] termine." -ForegroundColor Cyan
