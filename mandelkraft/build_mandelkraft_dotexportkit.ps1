# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe dotexportkit
# Module cible : addons/mandelkrafter/ai/tools/dot_export.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_dotexportkit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 484/500 dotexportkit : DotExport (UTILITAIRES V2)
# export de graphes en DOT ascii : noeuds, aretes, attributs simples, depuis flatgraphkit et staticdepkit, plafonds.
# TOOLs : dotexport_render, dotexport_export, dotexport_import, aide, reset, version (6 TOOL(s))
# (v1-2) dotexport_export / dotexport_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : flatgraphkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "dotexport_render":
#       var de_path: String = "res://addons/mandelkrafter/ai/tools/dot_export.gd"
#       if not ResourceLoader.exists(de_path):
#           return "ERROR: module dotexportkit absent (executez build_mandelkraft_dotexportkit.ps1)."
#       var de_inst: RefCounted = load(de_path).new()
#       var de_res: Dictionary = de_inst.call("run", args)
#       if not bool(de_res.get("ok", false)):
#           return "ERROR: " + String(de_res.get("error", ""))
#       return "OK: " + String(de_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DotExport = @'
# addons/mandelkrafter/ai/tools/dot_export.gd - classe DotExport - Kit 484 dotexportkit - lot 49 - UTILITAIRES V2 - v1-2
# DOT : graphe oriente ascii, noeuds, aretes, plafonds.
class_name DotExport
extends RefCounted

const MARQUEUR: String = "dotexportkit-v1-2"

const PLAFOND_NOEUDS: int = 100
const PLAFOND_ARETES: int = 200

var chemin_fichier: String = "user://ia/dotexportkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var rendus: Array = []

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

func _t_dotexport_render(args: Dictionary) -> Dictionary:
	## rend un graphe en DOT : noeuds (liste), aretes (liste de paires "a->b").
	var noeuds: Array = args.get("noeuds", [])
	var aretes: Array = args.get("aretes", [])
	if noeuds.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucun noeud"}
	if noeuds.size() > PLAFOND_NOEUDS or aretes.size() > PLAFOND_ARETES:
		return {"ok": false, "resultat": "", "error": "plafond de graphe depasse"}
	var lignes: Array = []
	lignes.append("digraph G {")
	for n: String in noeuds:
		lignes.append("  " + str(n) + ";")
	for a: String in aretes:
		var arete: String = str(a)
		if not arete.contains("->"):
			return {"ok": false, "resultat": "", "error": "arete invalide (attendu a->b)"}
		var parties: PackedStringArray = arete.split("->")
		lignes.append("  " + parties[0] + " -> " + parties[1] + ";")
	lignes.append("}")
	rendus.append(noeuds.size())
	_sauver()
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["dotexport_render", "dotexport_export", "dotexport_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"dotexport_render": "_t_dotexport_render", "dotexport_export": "_t_dotexport_export", "dotexport_import": "_t_dotexport_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "dotexportkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	rendus.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DotExport v1-2")
	lignes.append("rendus : " + str(rendus.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_dotexport_render({"noeuds": ["a", "b"], "aretes": ["a->b"]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("digraph G"):
		echecs += 1
		notes.append("rendu DOT attendu")
	var r2: Dictionary = _t_dotexport_render({"noeuds": [], "aretes": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("graphe vide accepte")
	var r3: Dictionary = _t_dotexport_render({"noeuds": ["a"], "aretes": ["mauvaise"]})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("arete invalide acceptee")
	var rex: Dictionary = _t_dotexport_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DotExport = DotExport.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "rendus": rendus, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("rendus") and typeof(d["rendus"]) == TYPE_ARRAY:
		rendus = d["rendus"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_dotexport_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_dotexport_import(args: Dictionary) -> Dictionary:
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

$DotExportTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_rendu_simple(): echecs += 1
	if not test_arete(): echecs += 1
	if not test_graphe_vide(): echecs += 1
	if not test_arete_invalide(): echecs += 1
	if not test_plafond_noeuds(): echecs += 1
	if not test_compteur_rendus(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DOTEXPORTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DOTEXPORTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_dotexportkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DotExport:
	return DotExport.new("user://t_dotexportkit/etat.json", Callable())

func test_rendu_simple() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": []})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("digraph G {") or not texte.contains("  a;") or not texte.contains("}"):
		return false
	return true

func test_arete() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": ["a", "b"], "aretes": ["a->b"]})
	if not str(r.get("resultat", "")).contains("a -> b;"):
		return false
	return true

func test_graphe_vide() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": [], "aretes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_arete_invalide() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": ["ab"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond_noeuds() -> bool:
	var k: DotExport = _k()
	var gros: Array = []
	for i: int in range(101):
		gros.append("n" + str(i))
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": gros, "aretes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur_rendus() -> bool:
	var k: DotExport = _k()
	k.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": []})
	k.run({"action": "dotexport_render", "noeuds": ["b"], "aretes": []})
	if not str(k.rapport()).contains("rendus : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_dotexportkit/persist.json"
	var k1: DotExport = DotExport.new(chemin_etat, Callable())
	k1.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": []})
	var k2: DotExport = DotExport.new(chemin_etat, Callable())
	if k2.rendus.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: DotExport = DotExport.new("user://t_dotexportkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DotExport = DotExport.new("user://t_dotexportkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "dotexport_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: DotExport = DotExport.new("user://t_dotexportkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "dotexport_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "dotexport_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DotExport = DotExport.new("user://t_dotexportkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "dotexport_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "dotexport_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/dot_export.gd" $DotExport
Write-FileUtf8 "tests/dotexportkit_test.gd" $DotExportTest

$AllScripts = @($DotExport, $DotExportTest); $problemes = 0
foreach ($s in $AllScripts) { $ss = $s -replace '"(?:[^"\\]|\\.)*"', '""'; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DOTEXPORTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[DOTEXPORTKIT] err walrus" }; $oa = ([regex]::Matches($ss, '\{')).Count; $fa = ([regex]::Matches($ss, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[DOTEXPORTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($ss, '\(')).Count; $fb = ([regex]::Matches($ss, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[DOTEXPORTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($ss, '\[')).Count; $fc = ([regex]::Matches($ss, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[DOTEXPORTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[DOTEXPORTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DOTEXPORTKIT] v1-2 termine : module + test + verification OK - 10 tests"
