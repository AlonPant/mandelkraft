# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe offlinequeuekit
# Module cible : addons/mandelkrafter/ai/net/offline_queue.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_offlinequeuekit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 442/500 offlinequeuekit : OfflineQueue (RESEAU LOCAL V3)
# file hors ligne : requetes IA mises en attente hors connexion, priorites, reprise au retour (offlinecheckkit), plafonds, journal.
# TOOLs : offlinequeue_enqueue, offlinequeue_flush, offlinequeue_export, offlinequeue_import, aide, reset, version (7 TOOL(s))
# (v1-2) offlinequeue_export / offlinequeue_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : offlinecheckkit, batchinferkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "offlinequeue_flush":
#       var oq_path: String = "res://addons/mandelkrafter/ai/net/offline_queue.gd"
#       if not ResourceLoader.exists(oq_path):
#           return "ERROR: module offlinequeuekit absent (executez build_mandelkraft_offlinequeuekit.ps1)."
#       var oq_inst: RefCounted = load(oq_path).new()
#       var oq_res: Dictionary = oq_inst.call("run", args)
#       if not bool(oq_res.get("ok", false)):
#           return "ERROR: " + String(oq_res.get("error", ""))
#       return "OK: " + String(oq_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$OfflineQueue = @'
# addons/mandelkrafter/ai/net/offline_queue.gd - classe OfflineQueue - Kit 442 offlinequeuekit - lot 45 - RESEAU LOCAL V3 - v1-2
# file hors ligne : enqueue avec priorite, flush par ordre de priorite puis arrivee.
class_name OfflineQueue
extends RefCounted

const MARQUEUR: String = "offlinequeuekit-v1-2"

const PLAFOND_FILE: int = 256
const PRIORITE_MAX: int = 9

var chemin_fichier: String = "user://ia/offlinequeuekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var file: Array = []
var journal: Array = []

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

func _t_offlinequeue_enqueue(args: Dictionary) -> Dictionary:
	## met une requete en attente : charge + priorite (0 = haute ... 9 = basse).
	var charge: String = str(args.get("charge", "")).strip_edges()
	var priorite: int = int(args.get("priorite", 5))
	if charge == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "charge manquante"}
	if priorite < 0 or priorite > PRIORITE_MAX:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "priorite invalide (0-" + str(PRIORITE_MAX) + ")"}
	if file.size() >= PLAFOND_FILE:
		return {"ok": false, "resultat": "", "error": "file pleine (" + str(PLAFOND_FILE) + ")"}
	file.append({"charge": charge, "priorite": priorite, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "en attente : " + charge + " (priorite " + str(priorite) + ")", "error": "", "taille": int(file.size())}

func _t_offlinequeue_flush(args: Dictionary) -> Dictionary:
	## vidange : renvoie les charges par priorite croissante puis ordre d arrivee.
	if file.is_empty():
		return {"ok": true, "resultat": "file vide", "error": "", "traitees": 0}
	var tri: Array = file.duplicate(true)
	tri.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: int = int(a.get("priorite", 5))
		var pb: int = int(b.get("priorite", 5))
		if pa != pb:
			return pa < pb
		return str(a.get("horodatage", "")) < str(b.get("horodatage", "")))
	var charges: Array = []
	for e: Dictionary in tri:
		charges.append(str(e.get("charge", "")))
		journal.append("flush : " + str(e.get("charge", "")))
	file.clear()
	_sauver()
	return {"ok": true, "resultat": "vidange : " + ", ".join(charges), "error": "", "traitees": int(charges.size())}

const ACTIONS: Array = ["offlinequeue_enqueue", "offlinequeue_flush", "offlinequeue_export", "offlinequeue_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"offlinequeue_enqueue": "_t_offlinequeue_enqueue", "offlinequeue_flush": "_t_offlinequeue_flush", "offlinequeue_export": "_t_offlinequeue_export", "offlinequeue_import": "_t_offlinequeue_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "offlinequeuekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	file.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("OfflineQueue v1-2")
	lignes.append("file : " + str(file.size()) + "/" + str(PLAFOND_FILE))
	lignes.append("journal : " + str(journal.size()) + " entree(s)")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_offlinequeue_enqueue({"charge": "q1", "priorite": 2})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("enqueue en echec")
	var r2: Dictionary = _t_offlinequeue_enqueue({"charge": "q2", "priorite": 12})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("priorite invalide acceptee")
	var r3: Dictionary = _t_offlinequeue_flush({})
	if not bool(r3.get("ok", false)) or int(r3.get("traitees", 0)) != 1:
		echecs += 1
		notes.append("flush attendu : 1")
	var rex: Dictionary = _t_offlinequeue_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: OfflineQueue = OfflineQueue.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "file": file, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("file") and typeof(d["file"]) == TYPE_ARRAY:
		file = d["file"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_offlinequeue_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_offlinequeue_import(args: Dictionary) -> Dictionary:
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

$OfflineQueueTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_enqueue_flush(): echecs += 1
	if not test_ordre_priorite(): echecs += 1
	if not test_file_vide(): echecs += 1
	if not test_charge_manquante(): echecs += 1
	if not test_priorite_invalide(): echecs += 1
	if not test_file_pleine(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[OFFLINEQUEUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[OFFLINEQUEUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_offlinequeuekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> OfflineQueue:
	return OfflineQueue.new("user://t_offlinequeuekit/etat.json", Callable())

func test_enqueue_flush() -> bool:
	var k: OfflineQueue = _k()
	k.run({"action": "offlinequeue_enqueue", "charge": "a"})
	var r: Dictionary = k.run({"action": "offlinequeue_flush"})
	if int(r.get("traitees", 0)) != 1:
		return false
	return true

func test_ordre_priorite() -> bool:
	var k: OfflineQueue = _k()
	k.run({"action": "offlinequeue_enqueue", "charge": "basse", "priorite": 9})
	k.run({"action": "offlinequeue_enqueue", "charge": "haute", "priorite": 0})
	var r: Dictionary = k.run({"action": "offlinequeue_flush"})
	if not str(r.get("resultat", "")).begins_with("vidange : haute"):
		return false
	return true

func test_file_vide() -> bool:
	var k: OfflineQueue = _k()
	var r: Dictionary = k.run({"action": "offlinequeue_flush"})
	if not str(r.get("resultat", "")).contains("file vide"):
		return false
	return true

func test_charge_manquante() -> bool:
	var k: OfflineQueue = _k()
	var r: Dictionary = k.run({"action": "offlinequeue_enqueue", "charge": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_priorite_invalide() -> bool:
	var k: OfflineQueue = _k()
	var r: Dictionary = k.run({"action": "offlinequeue_enqueue", "charge": "a", "priorite": 10})
	if bool(r.get("ok", true)):
		return false
	return true

func test_file_pleine() -> bool:
	var k: OfflineQueue = _k()
	for i: int in range(OfflineQueue.PLAFOND_FILE):
		k.run({"action": "offlinequeue_enqueue", "charge": "c" + str(i)})
	var r: Dictionary = k.run({"action": "offlinequeue_enqueue", "charge": "debord"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_offlinequeuekit/persist.json"
	var k1: OfflineQueue = OfflineQueue.new(chemin_etat, Callable())
	k1.run({"action": "offlinequeue_enqueue", "charge": "p1"})
	var k2: OfflineQueue = OfflineQueue.new(chemin_etat, Callable())
	if k2.file.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "offlinequeue_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "offlinequeue_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "offlinequeue_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "offlinequeue_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "offlinequeue_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/net/offline_queue.gd" $OfflineQueue
Write-FileUtf8 "tests/offlinequeuekit_test.gd" $OfflineQueueTest

$AllScripts = @($OfflineQueue, $OfflineQueueTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[OFFLINEQUEUEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[OFFLINEQUEUEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[OFFLINEQUEUEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[OFFLINEQUEUEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[OFFLINEQUEUEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[OFFLINEQUEUEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[OFFLINEQUEUEKIT] v1-2 termine : module + test + verification OK - 10 tests"
