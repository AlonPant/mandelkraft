# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe statscenterkit
# Module cible : addons/mandelkrafter/ai/tools/stats_center.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_statscenterkit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 497/500 statscenterkit : StatsCenter (GOUVERNANCE FINALE ET EPILOGUE)
# centre de statistiques : agregation de tous les compteurs (usagestatkit, telemkit, agentmetricskit, toolperfkit), tableau de bord texte, export, plafonds.
# TOOLs : statscenter_show, statscenter_record, statscenter_export, statscenter_import, aide, reset, version (7 TOOL(s))
# (v1-2) statscenter_export / statscenter_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : usagestatkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "statscenter_show":
#       var sc_path: String = "res://addons/mandelkrafter/ai/tools/stats_center.gd"
#       if not ResourceLoader.exists(sc_path):
#           return "ERROR: module statscenterkit absent (executez build_mandelkraft_statscenterkit.ps1)."
#       var sc_inst: RefCounted = load(sc_path).new()
#       var sc_res: Dictionary = sc_inst.call("run", args)
#       if not bool(sc_res.get("ok", false)):
#           return "ERROR: " + String(sc_res.get("error", ""))
#       return "OK: " + String(sc_res.get("resultat", ""))
#   "statscenter_record":
#       var sc2_path: String = "res://addons/mandelkrafter/ai/tools/stats_center.gd"
#       if not ResourceLoader.exists(sc2_path):
#           return "ERROR: module statscenterkit absent (executez build_mandelkraft_statscenterkit.ps1)."
#       var sc2_inst: RefCounted = load(sc2_path).new()
#       var sc2_res: Dictionary = sc2_inst.call("run", args)
#       if not bool(sc2_res.get("ok", false)):
#           return "ERROR: " + String(sc2_res.get("error", ""))
#       return "OK: " + String(sc2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$StatsCenter = @'
# addons/mandelkrafter/ai/tools/stats_center.gd - classe StatsCenter - Kit 497 statscenterkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# stats : compteurs par source, tableau de bord texte trie, plafonds.
class_name StatsCenter
extends RefCounted

const MARQUEUR: String = "statscenterkit-v1-2"

const PLAFOND_SOURCES: int = 64

var chemin_fichier: String = "user://ia/statscenterkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var compteurs: Dictionary = {}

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

func _t_statscenter_record(args: Dictionary) -> Dictionary:
	## enregistre un compteur : source (nom de kit), valeur ajoutee.
	var source: String = str(args.get("source", ""))
	if source == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "source manquante"}
	if compteurs.size() >= PLAFOND_SOURCES and not compteurs.has(source):
		return {"ok": false, "resultat": "", "error": "plafond de sources atteint"}
	compteurs[source] = int(compteurs.get(source, 0)) + int(args.get("valeur", 1))
	_sauver()
	return {"ok": true, "resultat": source + " = " + str(compteurs[source]), "error": ""}

func _t_statscenter_show(args: Dictionary) -> Dictionary:
	## tableau de bord texte : compteurs tries par valeur decroissante.
	if compteurs.is_empty():
		return {"ok": true, "resultat": "aucune statistique", "error": ""}
	var paires: Array = []
	for s: String in compteurs.keys():
		paires.append({"source": s, "valeur": int(compteurs[s])})
	var lignes: Array = []
	var restantes: Array = paires.duplicate(true)
	while restantes.size() > 0:
		var meilleure: Dictionary = restantes[0]
		for p: Dictionary in restantes:
			if int(p["valeur"]) > int(meilleure["valeur"]):
				meilleure = p
		restantes.erase(meilleure)
		lignes.append(str(meilleure["source"]) + " : " + str(meilleure["valeur"]))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["statscenter_show", "statscenter_record", "statscenter_export", "statscenter_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"statscenter_show": "_t_statscenter_show", "statscenter_record": "_t_statscenter_record", "statscenter_export": "_t_statscenter_export", "statscenter_import": "_t_statscenter_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "statscenterkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	compteurs.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("StatsCenter v1-2")
	lignes.append("sources : " + str(compteurs.size()) + "/" + str(PLAFOND_SOURCES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_statscenter_record({"source": "toolperfkit", "valeur": 3})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("= 3"):
		echecs += 1
		notes.append("compteur attendu")
	var r2: Dictionary = _t_statscenter_record({"source": "", "valeur": 1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("source vide acceptee")
	var r3: Dictionary = _t_statscenter_show({})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("toolperfkit : 3"):
		echecs += 1
		notes.append("tableau attendu")
	var rex: Dictionary = _t_statscenter_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: StatsCenter = StatsCenter.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "compteurs": compteurs, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("compteurs") and typeof(d["compteurs"]) == TYPE_DICTIONARY:
		compteurs = d["compteurs"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_statscenter_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_statscenter_import(args: Dictionary) -> Dictionary:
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

$StatsCenterTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record(): echecs += 1
	if not test_cumul(): echecs += 1
	if not test_source_vide(): echecs += 1
	if not test_tableau_vide(): echecs += 1
	if not test_tri_decroissant(): echecs += 1
	if not test_defaut_valeur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[STATSCENTERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[STATSCENTERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_statscenterkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> StatsCenter:
	return StatsCenter.new("user://t_statscenterkit/etat.json", Callable())

func test_record() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "s", "valeur": 2})
	if not str(r.get("resultat", "")).contains("s = 2"):
		return false
	return true

func test_cumul() -> bool:
	var k: StatsCenter = _k()
	k.run({"action": "statscenter_record", "source": "s", "valeur": 1})
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "s", "valeur": 2})
	if not str(r.get("resultat", "")).contains("s = 3"):
		return false
	return true

func test_source_vide() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "", "valeur": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tableau_vide() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_show"})
	if not str(r.get("resultat", "")).contains("aucune statistique"):
		return false
	return true

func test_tri_decroissant() -> bool:
	var k: StatsCenter = _k()
	k.run({"action": "statscenter_record", "source": "petit", "valeur": 1})
	k.run({"action": "statscenter_record", "source": "grand", "valeur": 9})
	var r: Dictionary = k.run({"action": "statscenter_show"})
	var texte: String = str(r.get("resultat", ""))
	if texte.begins_with("grand :") == false:
		return false
	return true

func test_defaut_valeur() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "s"})
	if not str(r.get("resultat", "")).contains("s = 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_statscenterkit/persist.json"
	var k1: StatsCenter = StatsCenter.new(chemin_etat, Callable())
	k1.run({"action": "statscenter_record", "source": "s", "valeur": 5})
	var k2: StatsCenter = StatsCenter.new(chemin_etat, Callable())
	if int(k2.compteurs.get("s", 0)) != 5:
		return false
	return true

func test_self_test() -> bool:
	var k: StatsCenter = StatsCenter.new("user://t_statscenterkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: StatsCenter = StatsCenter.new("user://t_statscenterkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "statscenter_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: StatsCenter = StatsCenter.new("user://t_statscenterkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "statscenter_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "statscenter_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: StatsCenter = StatsCenter.new("user://t_statscenterkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "statscenter_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "statscenter_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/stats_center.gd" $StatsCenter
Write-FileUtf8 "tests/statscenterkit_test.gd" $StatsCenterTest

$AllScripts = @($StatsCenter, $StatsCenterTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[STATSCENTERKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[STATSCENTERKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[STATSCENTERKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[STATSCENTERKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[STATSCENTERKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[STATSCENTERKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[STATSCENTERKIT] v1-2 termine : module + test + verification OK - 10 tests"
