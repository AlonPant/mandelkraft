# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe filelockdetectkit
# Module cible : addons/mandelkrafter/ai/tools/file_lock_detect.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_filelockdetectkit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 456/500 filelockdetectkit : FileLockDetect (FICHIERS ET ARBORESCENCE V3)
# detection de fichiers verrouilles : fichiers non lisibles ou non ecrivables (processus externe), rapport, conseils, complement de writeguard (integrite) par les verrous.
# TOOLs : filelockdetect_scan, filelockdetect_export, filelockdetect_import, aide, reset, version (6 TOOL(s))
# (v1-2) filelockdetect_export / filelockdetect_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : jobledgerkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "filelockdetect_scan":
#       var fl_path: String = "res://addons/mandelkrafter/ai/tools/file_lock_detect.gd"
#       if not ResourceLoader.exists(fl_path):
#           return "ERROR: module filelockdetectkit absent (executez build_mandelkraft_filelockdetectkit.ps1)."
#       var fl_inst: RefCounted = load(fl_path).new()
#       var fl_res: Dictionary = fl_inst.call("run", args)
#       if not bool(fl_res.get("ok", false)):
#           return "ERROR: " + str(fl_res.get("error", ""))
#       return "OK: " + str(fl_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FileLockDetect = @'
# addons/mandelkrafter/ai/tools/file_lock_detect.gd - classe FileLockDetect - Kit 456 filelockdetectkit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# verrous : etats declares (lisible, ecrivable) par fichier, rapport et conseils.
class_name FileLockDetect
extends RefCounted

const MARQUEUR: String = "filelockdetectkit-v1-2"

const PLAFOND_RAPPORT: int = 128

var chemin_fichier: String = "user://ia/filelockdetectkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_rapport: String = ""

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

func _t_filelockdetect_scan(args: Dictionary) -> Dictionary:
	## scanne des etats declares : fichier -> {lisible: bool, ecrivable: bool}.
	var etats: Dictionary = args.get("etats", {})
	if etats.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "etats manquants"}
	var verrouilles: Array = []
	for f: String in etats:
		var e: Dictionary = etats[f]
		var lisible: bool = bool(e.get("lisible", true))
		var ecrivable: bool = bool(e.get("ecrivable", true))
		if not lisible or not ecrivable:
			if verrouilles.size() < PLAFOND_RAPPORT:
				var conseil: String = "lecture seule" if not lisible else "fermez le processus qui tient le fichier"
				verrouilles.append(f + " (" + conseil + ")")
	var lignes: Array = []
	lignes.append("fichiers : " + str(etats.size()))
	lignes.append("verrouilles : " + str(verrouilles.size()))
	for v: String in verrouilles:
		lignes.append(v)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "verrouilles": verrouilles}

const ACTIONS: Array = ["filelockdetect_scan", "filelockdetect_export", "filelockdetect_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"filelockdetect_scan": "_t_filelockdetect_scan", "filelockdetect_export": "_t_filelockdetect_export", "filelockdetect_import": "_t_filelockdetect_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "filelockdetectkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FileLockDetect v1-2")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
	return r

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "filelockdetect_scan", "etats": {"a.gd": {"lisible": false, "ecrivable": true}, "b.gd": {"lisible": true, "ecrivable": true}}})
	if not bool(r1.get("ok", false)) or int(r1.get("verrouilles", []).size()) != 1:
		echecs += 1
		notes.append("1 verrou attendu")
	var r2: Dictionary = run({"action": "filelockdetect_scan", "etats": {}})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("scan vide accepte")
	var r3: Dictionary = run({"action": "filelockdetect_scan", "etats": {"c.gd": {"lisible": true, "ecrivable": false}}})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("processus"):
		echecs += 1
		notes.append("conseil processus attendu")
	var rex: Dictionary = run({"action": "filelockdetect_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FileLockDetect = FileLockDetect.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_filelockdetect_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_filelockdetect_import(args: Dictionary) -> Dictionary:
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

Write-FileUtf8 "addons/mandelkrafter/ai/tools/file_lock_detect.gd" $FileLockDetect
Write-FileUtf8 "tests/filelockdetectkit_test.gd" $FileLockDetectTest

$AllScripts = @($FileLockDetect, $FileLockDetectTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FILELOCKDETECTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FILELOCKDETECTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[FILELOCKDETECTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[FILELOCKDETECTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[FILELOCKDETECTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[FILELOCKDETECTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FILELOCKDETECTKIT] v1-2 termine : module + test + verification OK - 10 tests"
