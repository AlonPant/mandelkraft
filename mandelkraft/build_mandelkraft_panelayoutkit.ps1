# ============================================================================
#  build_mandelkraft_panelayoutkit.ps1 - MONOLITHE DISPOSITIONS v1.1
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.1 : ecriture atomique (tmp + rename) du JSON.
#  v1.0 : TOOL layout_store : stockage et versionnage de dispositions de
#  panneaux de l IDE (l appelant fournit le dictionnaire de disposition ;
#  le module gere save / load / lister / supprimer dans
#  user://ia/layouts.json, plafond 20 dispositions nommees).
#  TOOL compagnon layout_diff : comparaison de deux dispositions (cles
#  ajoutees / supprimees / modifiees).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "layout_store":
#        var ls_path: String = "res://addons/mandelkrafter/ai/tools/layout_store.gd"
#        if not ResourceLoader.exists(ls_path):
#            return "ERROR: module panelayoutkit absent (executez build_mandelkraft_panelayoutkit.ps1)."
#        var ls: RefCounted = load(ls_path).new()
#        var ls_res: Dictionary = ls.call("run", args)
#        if not bool(ls_res.get("ok", false)):
#            return "ERROR: " + String(ls_res.get("error", ""))
#        return "OK: " + String(ls_res.get("resultat", ""))
#    "layout_diff": (meme pattern avec addons/mandelkrafter/ai/tools/layout_diff.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_panelayoutkit-v1-1"
# title: "build_mandelkraft_panelayoutkit.ps1 (v1.1)"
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

Write-Host "[PANELAYOUTKIT] installation du module dispositions v1.0..." -ForegroundColor Cyan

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

# 1. layout_store.gd : TOOL layout_store
# ---------------------------------------------------------------------------
$LayoutStore = @'
extends RefCounted
## layout_store : dispositions de panneaux nommees (module panelayoutkit).
## v1.0 : actions save (nom + disposition fournie par l appelant), load,
## lister, supprimer. persistance user://ia/layouts.json (plafond 20,
## disposition 32 Ko max). ascii pur, typage strict.

const FICHIER: String = "user://ia/layouts.json"
const PLAFOND: int = 20
const DISPO_MAX: int = 32768

func _charger() -> Dictionary:
	if not FileAccess.file_exists(FICHIER):
		return {}
	var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	if donnees is Dictionary:
		return donnees as Dictionary
	return {}

func _sauver(donnees: Dictionary) -> bool:
	var parent: String = FICHIER.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = FICHIER + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(donnees))
	f.close()
	if not DirAccess.rename_absolute(tmp, FICHIER):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "lister"))
	match action:
		"lister":
			var donnees: Dictionary = _charger()
			var noms: Array = donnees.keys()
			noms.sort()
			return {"ok": true, "noms": noms, "resultat": str(noms.size()) + " disposition(s) : " + (", ".join(noms) if not noms.is_empty() else "(aucune)")}
		"save":
			var nom: String = String(args.get("nom", "")).strip_edges()
			if nom == "":
				return {"ok": false, "error": "argument nom manquant"}
			var disposition: Variant = args.get("disposition", null)
			if disposition == null or not (disposition is Dictionary):
				return {"ok": false, "error": "argument disposition (dictionnaire) manquant"}
			var serialise: String = JSON.stringify(disposition)
			if serialise.length() > DISPO_MAX:
				return {"ok": false, "error": "disposition trop grande (max " + str(DISPO_MAX) + " caracteres serialises)"}
			var donnees: Dictionary = _charger()
			if not donnees.has(nom) and donnees.size() >= PLAFOND:
				return {"ok": false, "error": "plafond de " + str(PLAFOND) + " dispositions atteint"}
			donnees[nom] = disposition
			if not _sauver(donnees):
				return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
			return {"ok": true, "resultat": "disposition \"" + nom + "\" enregistree (" + str(serialise.length()) + " caracteres)"}
		"load":
			var nom_l: String = String(args.get("nom", "")).strip_edges()
			if nom_l == "":
				return {"ok": false, "error": "argument nom manquant"}
			var donnees: Dictionary = _charger()
			if not donnees.has(nom_l):
				return {"ok": false, "error": "disposition inconnue : " + nom_l}
			return {"ok": true, "disposition": donnees[nom_l], "resultat": "disposition \"" + nom_l + "\" chargee"}
		"supprimer":
			var nom_s: String = String(args.get("nom", "")).strip_edges()
			if nom_s == "":
				return {"ok": false, "error": "argument nom manquant"}
			var donnees: Dictionary = _charger()
			if donnees.erase(nom_s):
				if not _sauver(donnees):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "disposition supprimee : " + nom_s}
			return {"ok": true, "resultat": "disposition inconnue : " + nom_s}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (save, load, lister, supprimer)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	DirAccess.remove_absolute(FICHIER)
	var dispo: Dictionary = {"panneau_gauche": "explorateur", "largeurs": [220, 600], "onglets": ["main.gd", "ui.tscn"]}
	var s1: Dictionary = run({"action": "save", "nom": "travail", "disposition": dispo})
	if not bool(s1.get("ok", false)):
		echecs += 1
		notes.append("save : echec")
	var l1: Dictionary = run({"action": "load", "nom": "travail"})
	if not bool(l1.get("ok", false)):
		echecs += 1
		notes.append("load : echec")
	else:
		var chargee: Dictionary = l1["disposition"]
		if String(chargee.get("panneau_gauche", "")) != "explorateur":
			echecs += 1
			notes.append("load : contenu incorrect")
	var li: Dictionary = run({"action": "lister"})
	if not (li.get("noms", []) as Array).has("travail"):
		echecs += 1
		notes.append("lister : nom absent")
	var sup: Dictionary = run({"action": "supprimer", "nom": "travail"})
	if not bool(sup.get("ok", false)):
		echecs += 1
		notes.append("supprimer : echec")
	var e1: Dictionary = run({"action": "load", "nom": "inconnue"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("disposition inconnue acceptee")
	DirAccess.remove_absolute(FICHIER)
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/layout_store.gd" $LayoutStore

# 2. layout_diff.gd : TOOL layout_diff (compagnon)
# ---------------------------------------------------------------------------
$LayoutDiff = @'
extends RefCounted
## layout_diff : comparaison de dispositions (module panelayoutkit).
## v1.0 : compare deux dictionnaires de disposition (a vs b) : cles
## ajoutees, supprimees, modifiees (representation JSON des valeurs).
## ascii pur, typage strict.

func _en_json(v: Variant) -> String:
	return JSON.stringify(v)

func run(args: Dictionary) -> Dictionary:
	var a: Variant = args.get("a", null)
	var b: Variant = args.get("b", null)
	if a == null or b == null or not (a is Dictionary) or not (b is Dictionary):
		return {"ok": false, "error": "arguments a et b (dictionnaires) requis"}
	var da: Dictionary = a
	var db: Dictionary = b
	var ajoutees: PackedStringArray = PackedStringArray()
	var supprimees: PackedStringArray = PackedStringArray()
	var modifiees: PackedStringArray = PackedStringArray()
	for cle in da.keys():
		var c: String = String(cle)
		if not db.has(c):
			supprimees.append(c)
		elif _en_json(da[c]) != _en_json(db[c]):
			modifiees.append(c)
	for cle in db.keys():
		if not da.has(String(cle)):
			ajoutees.append(String(cle))
	ajoutees.sort()
	supprimees.sort()
	modifiees.sort()
	var identiques: bool = ajoutees.is_empty() and supprimees.is_empty() and modifiees.is_empty()
	var lignes: PackedStringArray = PackedStringArray()
	if identiques:
		lignes.append("dispositions identiques")
	else:
		if not ajoutees.is_empty():
			lignes.append("ajoutees : " + ", ".join(ajoutees))
		if not supprimees.is_empty():
			lignes.append("supprimees : " + ", ".join(supprimees))
		if not modifiees.is_empty():
			lignes.append("modifiees : " + ", ".join(modifiees))
	return {"ok": true, "identiques": identiques, "ajoutees": Array(ajoutees), "supprimees": Array(supprimees), "modifiees": Array(modifiees), "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var a: Dictionary = {"pan": "explorateur", "zoom": 1.0, "vieux": true}
	var b: Dictionary = {"pan": "recherche", "zoom": 1.0, "nouveau": 3}
	var r: Dictionary = run({"a": a, "b": b})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("diff : echec")
	else:
		if (r.get("ajoutees", []) as Array) != ["nouveau"] or (r.get("supprimees", []) as Array) != ["vieux"] or (r.get("modifiees", []) as Array) != ["pan"]:
			echecs += 1
			notes.append("diff : categories incorrectes")
	var r2: Dictionary = run({"a": a, "b": a})
	if not bool(r2.get("identiques", false)):
		echecs += 1
		notes.append("diff : identiques attendu")
	var e1: Dictionary = run({"a": a})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("argument b manquant accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/layout_diff.gd" $LayoutDiff

Write-Host "[PANELAYOUTKIT] termine." -ForegroundColor Cyan
