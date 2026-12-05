# ============================================================================
#  build_mandelkraft_signalkit.ps1 - MONOLITHE CARTE DES SIGNAUX v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL signal_scan : signaux declares (signal x), emis
#  (emit_signal / x.emit) et connectes (.connect) d un fichier ou d un
#  dossier (plafonds). TOOL compagnon signal_graph : graphe texte
#  signal -> emetteurs / recepteurs, trie via methodes nommees.
#  ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "signal_scan":
#        var ss_path: String = "res://addons/mandelkrafter/ai/tools/signal_scan.gd"
#        if not ResourceLoader.exists(ss_path):
#            return "ERROR: module signalkit absent (executez build_mandelkraft_signalkit.ps1)."
#        var ss: RefCounted = load(ss_path).new()
#        var ss_res: Dictionary = ss.call("run", args)
#        if not bool(ss_res.get("ok", false)):
#            return "ERROR: " + String(ss_res.get("error", ""))
#        return "OK: " + String(ss_res.get("resultat", ""))
#    "signal_graph": (même pattern avec addons/mandelkrafter/ai/tools/signal_graph.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_signalkit-v1-0"
# title: "build_mandelkraft_signalkit.ps1 (v1.0)"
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

Write-Host "[SIGNALKIT] installation du module carte des signaux v1.0..." -ForegroundColor Cyan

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

# 1. signal_scan.gd : TOOL signal_scan
# ---------------------------------------------------------------------------
$SignalScan = @'
extends RefCounted
## signal_scan : carte des signaux d un fichier ou dossier (module signalkit).
## v1.0 : declarations (signal x), emissions (emit_signal("x") / x.emit()
## et x.emit()), connexions (.connect(). Plafonds 50 fichiers / 300
## occurrences. ascii pur, typage strict.

const PLAFOND_FICHIERS: int = 50
const PLAFOND_OCCURRENCES: int = 300

var _re_decl: RegEx = RegEx.new()
var _re_emit_classique: RegEx = RegEx.new()
var _re_emit_direct: RegEx = RegEx.new()
var _re_connect: RegEx = RegEx.new()

func run(args: Dictionary) -> Dictionary:
	var cible: String = String(args.get("path", "res://addons/mandelkrafter/ai/"))
	if cible == "":
		cible = "res://addons/mandelkrafter/ai/"
	if _re_decl.compile("^\\s*signal\\s+([a-zA-Z_][a-zA-Z_0-9]*)") != OK:
		return {"ok": false, "error": "regex declaration invalide"}
	if _re_emit_classique.compile("emit_signal\\(\\s*\"([a-zA-Z_][a-zA-Z_0-9]*)\"") != OK:
		return {"ok": false, "error": "regex emission invalide"}
	if _re_emit_direct.compile("([a-zA-Z_][a-zA-Z_0-9]*)\\.emit\\(") != OK:
		return {"ok": false, "error": "regex emission directe invalide"}
	if _re_connect.compile("\\.connect\\(\\s*\"?([a-zA-Z_][a-zA-Z_0-9]*)\"?") != OK:
		return {"ok": false, "error": "regex connexion invalide"}
	var fichiers: PackedStringArray = PackedStringArray()
	if FileAccess.file_exists(cible):
		fichiers.append(cible)
	elif DirAccess.dir_exists_absolute(cible):
		_liste_gd(cible, fichiers)
	else:
		return {"ok": false, "error": "cible inexistante : " + cible}
	var entrees: Array = []
	var total: int = 0
	for fichier in fichiers:
		if total >= PLAFOND_OCCURRENCES:
			break
		total = _scan_fichier(String(fichier), entrees, total)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(fichiers.size()) + " fichier(s) : " + str(total) + " occurrence(s) signal")
	for e in entrees:
		var entree: Dictionary = e
		lignes.append("  " + String(entree.get("fichier", "")) + ":" + str(entree.get("ligne", 0)) + " " + String(entree.get("type", "")) + " " + String(entree.get("signal", "")))
	return {"ok": true, "entrees": entrees, "total": total, "resultat": "\n".join(lignes)}

func _liste_gd(dossier: String, fichiers: PackedStringArray) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS:
		return
	var dir: DirAccess = DirAccess.open(dossier)
	if dir == null:
		return
	var noms: PackedStringArray = dir.get_files()
	var sous_dossiers: PackedStringArray = dir.get_directories()
	noms.sort()
	sous_dossiers.sort()
	for n in noms:
		if String(n).ends_with(".gd") and fichiers.size() < PLAFOND_FICHIERS:
			fichiers.append(dossier.path_join(n))
	for d in sous_dossiers:
		_liste_gd(dossier.path_join(d), fichiers)

func _scan_fichier(chemin: String, entrees: Array, total: int) -> int:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return total
	var ligne_no: int = 0
	while not f.eof_reached():
		ligne_no += 1
		var ligne: String = f.get_line()
		var lots: Array = [
			["declare", _re_decl],
			["emis", _re_emit_classique],
			["emis_direct", _re_emit_direct],
			["connecte", _re_connect]
		]
		for lot in lots:
			var paire: Array = lot
			for m in (paire[1] as RegEx).search_all(ligne):
				if total >= PLAFOND_OCCURRENCES:
					f.close()
					return total
				entrees.append({"fichier": chemin, "ligne": ligne_no, "type": String(paire[0]), "signal": m.get_string(1)})
				total += 1
	f.close()
	return total

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_signal_scan_test.gd"
	DirAccess.remove_absolute(tmp)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f != null:
		f.store_string("signal vider\ncode:\n\temit_signal(\"vider\")\n\tvider.emit()\n\tquelque_chose.connect(\"vider\", _on_vider)\n")
		f.close()
	var r: Dictionary = run({"path": tmp})
	if not bool(r.get("ok", false)) or int(r.get("total", 0)) != 4:
		echecs += 1
		notes.append("scan : 4 occurrences attendues")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/signal_scan.gd" $SignalScan

# 2. signal_graph.gd : TOOL signal_graph (compagnon)
# ---------------------------------------------------------------------------
$SignalGraph = @'
extends RefCounted
## signal_graph : graphe texte des signaux (module signalkit).
## v1.0 : agrege signal_scan par signal : declare dans, emis dans,
## connecte dans. Tri alphabetique via methode nommee (pas de lambda).
## ascii pur, typage strict.

const PLAFOND: int = 100

func run(args: Dictionary) -> Dictionary:
	var cible: String = String(args.get("path", "res://addons/mandelkrafter/ai/"))
	var ss_path: String = "res://addons/mandelkrafter/ai/tools/signal_scan.gd"
	if not ResourceLoader.exists(ss_path):
		return {"ok": false, "error": "module signal_scan absent (executez build_mandelkraft_signalkit.ps1)"}
	var ss: RefCounted = load(ss_path).new()
	var scan: Dictionary = ss.call("run", {"path": cible})
	if not bool(scan.get("ok", false)):
		return {"ok": false, "error": String(scan.get("error", "scan impossible"))}
	var index: Dictionary = {}
	for e in scan.get("entrees", []) as Array:
		var entree: Dictionary = e
		var nom_signal: String = String(entree.get("signal", ""))
		if nom_signal == "":
			continue
		if not index.has(nom_signal):
			index[nom_signal] = {"declare": PackedStringArray(), "emis": PackedStringArray(), "connecte": PackedStringArray()}
		var fiche: Dictionary = index[nom_signal]
		var type: String = String(entree.get("type", ""))
		var ref: String = String(entree.get("fichier", "")) + ":" + str(entree.get("ligne", 0))
		var cle: String = "declare"
		if type == "emis" or type == "emis_direct":
			cle = "emis"
		elif type == "connecte":
			cle = "connecte"
		(fiche[cle] as PackedStringArray).append(ref)
	var noms: PackedStringArray = PackedStringArray()
	for nom_signal in index:
		noms.append(String(nom_signal))
	noms.sort_custom(_tri_alpha)
	if noms.size() > PLAFOND:
		noms = noms.slice(0, PLAFOND)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(noms.size()) + " signal(aux)")
	for nom_signal in noms:
		var fiche: Dictionary = index[nom_signal]
		lignes.append("  signal " + String(nom_signal) + " :")
		lignes.append("    declare  : " + (", ".join(fiche.get("declare", PackedStringArray())) if (fiche.get("declare", PackedStringArray()) as PackedStringArray).size() > 0 else "-"))
		lignes.append("    emis     : " + (", ".join(fiche.get("emis", PackedStringArray())) if (fiche.get("emis", PackedStringArray()) as PackedStringArray).size() > 0 else "-"))
		lignes.append("    connecte : " + (", ".join(fiche.get("connecte", PackedStringArray())) if (fiche.get("connecte", PackedStringArray()) as PackedStringArray).size() > 0 else "-"))
	return {"ok": true, "signaux": Array(noms), "resultat": "\n".join(lignes)}

## comparateur nomme (convention : pas de lambda).
func _tri_alpha(a: String, b: String) -> bool:
	return a < b

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_signal_graph_test.gd"
	DirAccess.remove_absolute(tmp)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f != null:
		f.store_string("signal vider\n\tvider.emit()\n")
		f.close()
	var r: Dictionary = run({"path": tmp})
	if not bool(r.get("ok", false)) or (r.get("signaux", []) as Array).size() != 1:
		echecs += 1
		notes.append("graphe : 1 signal attendu")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/signal_graph.gd" $SignalGraph

Write-Host "[SIGNALKIT] termine." -ForegroundColor Cyan
