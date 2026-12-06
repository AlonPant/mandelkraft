# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe toolperfkit
# Module cible : addons/mandelkrafter/ai/tools/tool_perf.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_toolperfkit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 433/500 toolperfkit : ToolPerf (PROTOCOLE ET OUTILS V2)
# performance par TOOL : durees par appel enregistrees, moyenne et top des TOOLs lents, plafonds, complement de frameprofkit par les TOOLs.
# TOOLs : toolperf_record, toolperf_report, toolperf_export, toolperf_import, aide, reset, version (7 TOOL(s))
# (v1-2) toolperf_export / toolperf_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : tracekit, benchregkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "toolperf_report":
#       var tp_path: String = "res://addons/mandelkrafter/ai/tools/tool_perf.gd"
#       if not ResourceLoader.exists(tp_path):
#           return "ERROR: module toolperfkit absent (executez build_mandelkraft_toolperfkit.ps1)."
#       var tp_inst: RefCounted = load(tp_path).new()
#       var tp_res: Dictionary = tp_inst.call("run", args)
#       if not bool(tp_res.get("ok", false)):
#           return "ERROR: " + String(tp_res.get("error", ""))
#       return "OK: " + String(tp_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ToolPerf = @'
# addons/mandelkrafter/ai/tools/tool_perf.gd - classe ToolPerf - Kit 433 toolperfkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# durees par TOOL : moyenne, nombre d appels, top des TOOLs lents.
class_name ToolPerf
extends RefCounted

const MARQUEUR: String = "toolperfkit-v1-2"

const PLAFOND_MESURES: int = 512

var chemin_fichier: String = "user://ia/toolperfkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var mesures: Array = []

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_toolperf_record(args: Dictionary) -> Dictionary:
	## enregistre la duree d un appel de TOOL.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var duree: int = int(args.get("duree", -1))
	if tool == "" or duree < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool et duree (>= 0) requis"}
	if mesures.size() >= PLAFOND_MESURES:
		mesures.pop_front()
	mesures.append({"tool": tool, "duree": duree, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "mesure enregistree : " + tool + " " + str(duree) + " ms", "error": ""}

func _t_toolperf_report(args: Dictionary) -> Dictionary:
	## moyenne par TOOL + top des TOOLs lents (moyenne decroissante).
	if mesures.is_empty():
		return {"ok": true, "resultat": "aucune mesure", "error": ""}
	var sommes: Dictionary = {}
	var comptes: Dictionary = {}
	for m: Dictionary in mesures:
		var t: String = str(m.get("tool", ""))
		sommes[t] = int(sommes.get(t, 0)) + int(m.get("duree", 0))
		comptes[t] = int(comptes.get(t, 0)) + 1
	var liste: Array = []
	var cles: Array = sommes.keys()
	cles.sort()
	for t: String in cles:
		liste.append({"tool": t, "moyenne": float(int(sommes[t])) / float(int(comptes[t])), "appels": int(comptes[t])})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["moyenne"]) > float(b["moyenne"]))
	var lignes: Array = []
	for e: Dictionary in liste:
		lignes.append(str(e["tool"]) + " : " + str(snappedf(float(e["moyenne"]), 0.1)) + " ms (" + str(int(e["appels"])) + " appel(s))")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["toolperf_record", "toolperf_report", "toolperf_export", "toolperf_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolperf_record": "_t_toolperf_record", "toolperf_report": "_t_toolperf_report", "toolperf_export": "_t_toolperf_export", "toolperf_import": "_t_toolperf_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "toolperfkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	mesures.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolPerf v1-2")
	lignes.append("mesures : " + str(mesures.size()) + "/" + str(PLAFOND_MESURES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_toolperf_record({"tool": "patch", "duree": 120})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = _t_toolperf_record({"tool": "x", "duree": -1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("duree negative acceptee")
	var r3: Dictionary = _t_toolperf_report({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("report en echec")
	var rex: Dictionary = _t_toolperf_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolPerf = ToolPerf.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "mesures": mesures, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("mesures") and typeof(d["mesures"]) == TYPE_ARRAY:
		mesures = d["mesures"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolperf_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolperf_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK

'@

$ToolPerfTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_moyenne(): echecs += 1
	if not test_top_lents(): echecs += 1
	if not test_duree_negative(): echecs += 1
	if not test_tool_manquant(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_appels_comptes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLPERFKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLPERFKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolperfkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolPerf:
	return ToolPerf.new("user://t_toolperfkit/etat.json", Callable())

func test_moyenne() -> bool:
	var k: ToolPerf = _k()
	k.run({"action": "toolperf_record", "tool": "a", "duree": 100})
	k.run({"action": "toolperf_record", "tool": "a", "duree": 200})
	var r: Dictionary = k.run({"action": "toolperf_report"})
	if not str(r.get("resultat", "")).contains("a : 150 ms"):
		return false
	return true

func test_top_lents() -> bool:
	var k: ToolPerf = _k()
	k.run({"action": "toolperf_record", "tool": "rapide", "duree": 10})
	k.run({"action": "toolperf_record", "tool": "lent", "duree": 900})
	var r: Dictionary = k.run({"action": "toolperf_report"})
	var lignes: PackedStringArray = str(r.get("resultat", "")).split("\n")
	if not lignes[0].begins_with("lent :"):
		return false
	return true

func test_duree_negative() -> bool:
	var k: ToolPerf = _k()
	var r: Dictionary = k.run({"action": "toolperf_record", "tool": "a", "duree": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tool_manquant() -> bool:
	var k: ToolPerf = _k()
	var r: Dictionary = k.run({"action": "toolperf_record", "tool": "", "duree": 10})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report_vide() -> bool:
	var k: ToolPerf = _k()
	var r: Dictionary = k.run({"action": "toolperf_report"})
	if not str(r.get("resultat", "")).contains("aucune mesure"):
		return false
	return true

func test_appels_comptes() -> bool:
	var k: ToolPerf = _k()
	k.run({"action": "toolperf_record", "tool": "a", "duree": 10})
	k.run({"action": "toolperf_record", "tool": "a", "duree": 20})
	k.run({"action": "toolperf_record", "tool": "a", "duree": 30})
	var r: Dictionary = k.run({"action": "toolperf_report"})
	if not str(r.get("resultat", "")).contains("3 appel(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolperfkit/persist.json"
	var k1: ToolPerf = ToolPerf.new(chemin_etat, Callable())
	k1.run({"action": "toolperf_record", "tool": "p", "duree": 55})
	var k2: ToolPerf = ToolPerf.new(chemin_etat, Callable())
	if k2.mesures.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolPerf = ToolPerf.new("user://t_toolperfkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolPerf = ToolPerf.new("user://t_toolperfkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolperf_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ToolPerf = ToolPerf.new("user://t_toolperfkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolperf_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolperf_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolPerf = ToolPerf.new("user://t_toolperfkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolperf_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolperf_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tool_perf.gd" $ToolPerf
Write-FileUtf8 "tests/toolperfkit_test.gd" $ToolPerfTest

$AllScripts = @($ToolPerf, $ToolPerfTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TOOLPERFKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TOOLPERFKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TOOLPERFKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TOOLPERFKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TOOLPERFKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TOOLPERFKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TOOLPERFKIT] v1-2 termine : module + test + verification OK - 10 tests"
