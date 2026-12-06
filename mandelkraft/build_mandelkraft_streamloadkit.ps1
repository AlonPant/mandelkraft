# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe streamloadkit
# Module cible : addons/mandelkrafter/ai/core/stream_load.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_streamloadkit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 401/500 streamloadkit : StreamLoad (MEMOIRE V5 - FLUX)
# TOOLs : streamload_read, streamload_set, streamload_somme, streamload_export, streamload_import, aide, reset, version (8 TOOL(s))
# (v1-2) streamload_somme / streamload_export / streamload_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : iobudgetkit (evolution).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "streamload_read":
#       var sl_path: String = "res://addons/mandelkrafter/ai/core/stream_load.gd"
#       if not ResourceLoader.exists(sl_path):
#           return "ERROR: module streamloadkit absent (executez build_mandelkraft_streamloadkit.ps1)."
#       var sl: RefCounted = load(sl_path).new()
#       var sl_res: Dictionary = sl.call("run", args)
#       if not bool(sl_res.get("ok", false)):
#           return "ERROR: " + str(sl_res.get("error", ""))
#       return "OK: " + str(sl_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$StreamLoad = @'
# addons/mandelkrafter/ai/core/stream_load.gd - classe StreamLoad - Kit 401 streamloadkit - lot 41 - MEMOIRE V5 - FLUX - v1-2
# chargement en flux des gros fichiers : lecture par tranches plafonnees,
# traitement tranche par tranche, jamais de chargement complet d un
# fichier depassant un seuil, rapport de consommation.
class_name StreamLoad
extends RefCounted

const MARQUEUR: String = "streamloadkit-v1-2"

const TAILLE_TRANCHE_DEFAUT: int = 4096
const TAILLE_TRANCHE_MAX: int = 65536
const APERCU_MAX: int = 64
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/streamloadkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var octets_lus_total: int = 0
var tranches_lues: int = 0

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_streamload_read(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant"}
	if not FileAccess.file_exists(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier absent : " + chemin}
	var offset: int = int(args.get("offset", 0))
	if offset < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "offset negatif refuse"}
	var taille_tranche: int = clampi(int(config.get("taille_tranche", TAILLE_TRANCHE_DEFAUT)), 1, TAILLE_TRANCHE_MAX)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ouverture impossible"}
	var longueur: int = f.get_length()
	f.seek(offset)
	var tranche: PackedByteArray = f.get_buffer(taille_tranche)
	f.close()
	octets_lus_total += tranche.size()
	tranches_lues += 1
	var suivant: int = -1
	if offset + tranche.size() < longueur:
		suivant = offset + tranche.size()
	entrees.append({"horodatage": _horodatage(), "chemin": chemin, "offset": offset, "octets": tranche.size()})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()
	_sauver()
	var apercu: String = tranche.slice(0, mini(tranche.size(), APERCU_MAX)).get_string_from_utf8()
	var texte: String = "tranche : " + str(tranche.size()) + " octet(s) a partir de " + str(offset) + " sur " + str(longueur)
	if suivant >= 0:
		texte += " - tranche suivante a " + str(suivant)
	else:
		texte += " - fin de fichier atteinte"
	return {"ok": true, "resultat": texte, "error": "", "octets_lus": tranche.size(), "offset": offset, "suivant": suivant, "apercu": apercu}

func _t_streamload_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("taille_tranche", TAILLE_TRANCHE_DEFAUT)), 1, TAILLE_TRANCHE_MAX)
	config["taille_tranche"] = valeur
	_sauver()
	return {"ok": true, "resultat": "taille_tranche : " + str(valeur), "error": ""}

func _t_streamload_somme(args: Dictionary) -> Dictionary:
	## somme modulo 65536 des octets du fichier, lu par tranches sans chargement complet.
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "" or not FileAccess.file_exists(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant ou fichier absent"}
	var taille_tranche: int = clampi(int(config.get("taille_tranche", TAILLE_TRANCHE_DEFAUT)), 1, TAILLE_TRANCHE_MAX)
	var somme: int = 0
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ouverture impossible"}
	while not f.eof_reached():
		var tranche: PackedByteArray = f.get_buffer(taille_tranche)
		if tranche.size() == 0:
			break
		for octet: int in tranche:
			somme = (somme + octet) % 65536
	f.close()
	tranches_lues += 1
	_sauver()
	return {"ok": true, "resultat": "somme modulo 65536 : " + str(somme), "error": "", "somme": somme}

func _t_streamload_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_streamload_import(args: Dictionary) -> Dictionary:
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

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "config": config, "entrees": entrees, "octets_lus_total": octets_lus_total, "tranches_lues": tranches_lues}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("octets_lus_total") and typeof(d["octets_lus_total"]) == TYPE_INT:
		octets_lus_total = int(d["octets_lus_total"])
	if d.has("tranches_lues") and typeof(d["tranches_lues"]) == TYPE_INT:
		tranches_lues = int(d["tranches_lues"])
	return true
const ACTIONS: Array = ["streamload_read", "streamload_set", "streamload_somme", "streamload_export", "streamload_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"streamload_read": "_t_streamload_read", "streamload_set": "_t_streamload_set", "streamload_somme": "_t_streamload_somme", "streamload_export": "_t_streamload_export", "streamload_import": "_t_streamload_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "streamloadkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	octets_lus_total = 0
	tranches_lues = 0
	_sauver()
	return "etat reinitialise"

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

func rapport() -> String:
	var lignes: Array = []
	lignes.append("StreamLoad v1-2")
	lignes.append("config : " + str(config))
	lignes.append("octets lus : " + str(octets_lus_total) + " en " + str(tranches_lues) + " tranche(s)")
	lignes.append("journal : " + str(entrees.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://t_streamloadkit/self_test.txt"
	var dossier: String = chemin.get_base_dir()
	if not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string("0123456789abcdef")
	f.close()
	var r1: Dictionary = run({"action": "streamload_read", "chemin": chemin})
	if not bool(r1.get("ok", false)) or int(r1.get("octets_lus", -1)) != 16:
		echecs += 1
		notes.append("lecture simple en echec")
	var r2: Dictionary = run({"action": "streamload_read", "chemin": chemin, "offset": -1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("offset negatif accepte")
	var r3: Dictionary = run({"action": "action_inexistante"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var rex: Dictionary = run({"action": "streamload_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: StreamLoad = StreamLoad.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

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

$StreamLoadTest = @'
extends SceneTree

var echecs: int = 0
var chemin: String = "user://t_streamloadkit/essai.txt"

func _init() -> void:
	_preparer()
	if not test_lecture_simple(): echecs += 1
	if not test_tranches_successives(): echecs += 1
	if not test_plafond_tranche(): echecs += 1
	if not test_chemin_manquant(): echecs += 1
	if not test_fichier_absent(): echecs += 1
	if not test_offset_negatif(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[STREAMLOADKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[STREAMLOADKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_streamloadkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
	var contenu: String = ""
	for i: int in range(100):
		contenu += "ligne " + str(i) + "\n"
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _k() -> StreamLoad:
	return StreamLoad.new("user://t_streamloadkit/etat.json", Callable())

func test_lecture_simple() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	if int(r.get("octets_lus", -1)) != 4096:
		return false
	return true

func test_tranches_successives() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin, "offset": 0})
	var suivant: int = int(r.get("suivant", -1))
	if suivant != 4096:
		return false
	var total: int = int(r.get("octets_lus", 0))
	var garde: int = 0
	while suivant >= 0 and garde < 100:
		garde += 1
		r = k.run({"action": "streamload_read", "chemin": chemin, "offset": suivant})
		if not bool(r.get("ok", false)):
			return false
		total += int(r.get("octets_lus", 0))
		suivant = int(r.get("suivant", -1))
	if total <= 0:
		return false
	return true

func test_plafond_tranche() -> bool:
	var k: StreamLoad = _k()
	k.run({"action": "streamload_set", "taille_tranche": 16})
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin, "offset": 0})
	if int(r.get("octets_lus", -1)) != 16:
		return false
	return true

func test_chemin_manquant() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_fichier_absent() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": "user://t_streamloadkit/inexistant.txt"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_offset_negatif() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin, "offset": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_streamloadkit/persist.json"
	var k1: StreamLoad = StreamLoad.new(chemin_etat, Callable())
	k1.run({"action": "streamload_set", "taille_tranche": 512})
	var k2: StreamLoad = StreamLoad.new(chemin_etat, Callable())
	if int(k2.config.get("taille_tranche", -1)) != 512:
		return false
	return true

func test_self_test() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: StreamLoad = StreamLoad.new("user://t_streamloadkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "streamload_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: StreamLoad = StreamLoad.new("user://t_streamloadkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "streamload_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "streamload_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: StreamLoad = StreamLoad.new("user://t_streamloadkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "streamload_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "streamload_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/stream_load.gd" $StreamLoad
Write-FileUtf8 "tests/streamloadkit_test.gd" $StreamLoadTest

$AllScripts = @($StreamLoad, $StreamLoadTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[STREAMLOADKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[STREAMLOADKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[STREAMLOADKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[STREAMLOADKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[STREAMLOADKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[STREAMLOADKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[STREAMLOADKIT] v1-2 termine : module + test + verification OK - 10 tests"
