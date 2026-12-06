# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe visionrefreshkit
# Module cible : addons/mandelkrafter/ai/tools/vision_refresh.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_visionrefreshkit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 495/500 visionrefreshkit : VisionRefresh (GOUVERNANCE FINALE ET EPILOGUE)
# rafraichissement de la vision : relecture des objectifs du projet (savoirs), ecarts constates, rapport, propositions plafonnees, complement de finalcheckkit (verdict) par l analyse des objectifs.
# TOOLs : visionrefresh_run, visionrefresh_export, visionrefresh_import, aide, reset, version (6 TOOL(s))
# (v1-2) visionrefresh_export / visionrefresh_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : finalcheckkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "visionrefresh_run":
#       var vr_path: String = "res://addons/mandelkrafter/ai/tools/vision_refresh.gd"
#       if not ResourceLoader.exists(vr_path):
#           return "ERROR: module visionrefreshkit absent (executez build_mandelkraft_visionrefreshkit.ps1)."
#       var vr_inst: RefCounted = load(vr_path).new()
#       var vr_res: Dictionary = vr_inst.call("run", args)
#       if not bool(vr_res.get("ok", false)):
#           return "ERROR: " + String(vr_res.get("error", ""))
#       return "OK: " + String(vr_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$VisionRefresh = @'
# addons/mandelkrafter/ai/tools/vision_refresh.gd - classe VisionRefresh - Kit 495 visionrefreshkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# vision : objectifs (atteint/pas), ecarts, propositions plafonnees, rapport.
class_name VisionRefresh
extends RefCounted

const MARQUEUR: String = "visionrefreshkit-v1-2"

const PLAFOND_OBJECTIFS: int = 32
const PLAFOND_PROPOSITIONS: int = 5

var chemin_fichier: String = "user://ia/visionrefreshkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var objectifs: Dictionary = {}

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

func _t_visionrefresh_run(args: Dictionary) -> Dictionary:
	## passe de vision : declare un objectif et son etat (atteint:true/false), puis rapport des ecarts.
	var nom: String = str(args.get("objectif", ""))
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "objectif manquant"}
	if objectifs.size() >= PLAFOND_OBJECTIFS and not objectifs.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond d objectifs atteint"}
	objectifs[nom] = bool(args.get("atteint", false))
	_sauver()
	var ecarts: Array = []
	for o: String in objectifs.keys():
		if not bool(objectifs[o]):
			ecarts.append(o)
	var lignes: Array = []
	lignes.append("objectifs : " + str(objectifs.size()) + ", atteints : " + str(objectifs.size() - ecarts.size()))
	if ecarts.is_empty():
		lignes.append("aucun ecart")
	else:
		lignes.append("ecarts : " + ", ".join(ecarts))
		var propositions: Array = []
		for e: String in ecarts:
			if propositions.size() >= PLAFOND_PROPOSITIONS:
				break
			propositions.append("revoir : " + e)
		lignes.append("propositions (" + str(propositions.size()) + ") :")
		for p: String in propositions:
			lignes.append("  " + p)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "ecarts": ecarts}

const ACTIONS: Array = ["visionrefresh_run", "visionrefresh_export", "visionrefresh_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"visionrefresh_run": "_t_visionrefresh_run", "visionrefresh_export": "_t_visionrefresh_export", "visionrefresh_import": "_t_visionrefresh_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "visionrefreshkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	objectifs.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("VisionRefresh v1-2")
	lignes.append("objectifs : " + str(objectifs.size()) + "/" + str(PLAFOND_OBJECTIFS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_visionrefresh_run({"objectif": "o1", "atteint": true})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("aucun ecart"):
		echecs += 1
		notes.append("pas d ecart attendu")
	var r2: Dictionary = _t_visionrefresh_run({"objectif": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("objectif vide accepte")
	var r3: Dictionary = _t_visionrefresh_run({"objectif": "o2", "atteint": false})
	if not bool(r3.get("ok", false)) or (r3.get("ecarts", []) as Array).size() != 1:
		echecs += 1
		notes.append("ecart attendu")
	var rex: Dictionary = _t_visionrefresh_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: VisionRefresh = VisionRefresh.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "objectifs": objectifs, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("objectifs") and typeof(d["objectifs"]) == TYPE_DICTIONARY:
		objectifs = d["objectifs"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_visionrefresh_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_visionrefresh_import(args: Dictionary) -> Dictionary:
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

$VisionRefreshTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_objectif_atteint(): echecs += 1
	if not test_ecart(): echecs += 1
	if not test_propositions_plafonnees(): echecs += 1
	if not test_aucun_ecart(): echecs += 1
	if not test_objectif_vide(): echecs += 1
	if not test_maj_objectif(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[VISIONREFRESHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[VISIONREFRESHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_visionrefreshkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> VisionRefresh:
	return VisionRefresh.new("user://t_visionrefreshkit/etat.json", Callable())

func test_objectif_atteint() -> bool:
	var k: VisionRefresh = _k()
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	if not str(r.get("resultat", "")).contains("atteints : 1"):
		return false
	return true

func test_ecart() -> bool:
	var k: VisionRefresh = _k()
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": false})
	if not str(r.get("resultat", "")).contains("ecarts : o"):
		return false
	return true

func test_propositions_plafonnees() -> bool:
	var k: VisionRefresh = _k()
	for i: int in range(8):
		k.run({"action": "visionrefresh_run", "objectif": "o" + str(i), "atteint": false})
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "oz", "atteint": false})
	if not str(r.get("resultat", "")).contains("propositions (5)"):
		return false
	return true

func test_aucun_ecart() -> bool:
	var k: VisionRefresh = _k()
	k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "p", "atteint": true})
	if not str(r.get("resultat", "")).contains("aucun ecart"):
		return false
	return true

func test_objectif_vide() -> bool:
	var k: VisionRefresh = _k()
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_maj_objectif() -> bool:
	var k: VisionRefresh = _k()
	k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": false})
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	if not str(r.get("resultat", "")).contains("aucun ecart"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_visionrefreshkit/persist.json"
	var k1: VisionRefresh = VisionRefresh.new(chemin_etat, Callable())
	k1.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	var k2: VisionRefresh = VisionRefresh.new(chemin_etat, Callable())
	if not k2.objectifs.has("o"):
		return false
	return true

func test_self_test() -> bool:
	var k: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "visionrefresh_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "visionrefresh_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "visionrefresh_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "visionrefresh_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "visionrefresh_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/vision_refresh.gd" $VisionRefresh
Write-FileUtf8 "tests/visionrefreshkit_test.gd" $VisionRefreshTest

$AllScripts = @($VisionRefresh, $VisionRefreshTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[VISIONREFRESHKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[VISIONREFRESHKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[VISIONREFRESHKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[VISIONREFRESHKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[VISIONREFRESHKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[VISIONREFRESHKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[VISIONREFRESHKIT] v1-2 termine : module + test + verification OK - 10 tests"
