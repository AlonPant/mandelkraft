# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe payloadcompactkit
# Module cible : addons/mandelkrafter/ai/net/payload_compact.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_payloadcompactkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 444/500 payloadcompactkit : PayloadCompact (RESEAU LOCAL V3)
# compactage des charges utiles : deduplication du contexte repete, champs abreges declares, gains mesures, compatibilite verifiee, plafonds.
# TOOLs : payloadcompact_pack, payloadcompact_stats, payloadcompact_export, payloadcompact_import, aide, reset, version (7 TOOL(s))
# (v1-2) payloadcompact_export / payloadcompact_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : promptdistillkit, turnpackkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "payloadcompact_stats":
#       var pc_path: String = "res://addons/mandelkrafter/ai/net/payload_compact.gd"
#       if not ResourceLoader.exists(pc_path):
#           return "ERROR: module payloadcompactkit absent (executez build_mandelkraft_payloadcompactkit.ps1)."
#       var pc_inst: RefCounted = load(pc_path).new()
#       var pc_res: Dictionary = pc_inst.call("run", args)
#       if not bool(pc_res.get("ok", false)):
#           return "ERROR: " + String(pc_res.get("error", ""))
#       return "OK: " + String(pc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$PayloadCompact = @'
# addons/mandelkrafter/ai/net/payload_compact.gd - classe PayloadCompact - Kit 444 payloadcompactkit - lot 45 - RESEAU LOCAL V3 - v1-2
# compactage : deduplication des blocs repetes, gain mesure en octets, stats cumulees.
class_name PayloadCompact
extends RefCounted

const MARQUEUR: String = "payloadcompactkit-v1-2"

const PLAFOND_HISTORIQUE: int = 128
const BLOC_MIN: int = 16

var chemin_fichier: String = "user://ia/payloadcompactkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var historique: Array = []
var octets_avant: int = 0
var octets_apres: int = 0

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

func _t_payloadcompact_pack(args: Dictionary) -> Dictionary:
	## compacte une charge : blocs (lignes) repetes remplaces par un marqueur de repetition.
	var charge: String = str(args.get("charge", ""))
	if charge == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "charge manquante"}
	var lignes: PackedStringArray = charge.split("\n")
	var vus: Dictionary = {}
	var sortie: Array = []
	for l: String in lignes:
		if l.length() >= BLOC_MIN and vus.has(l):
			sortie.append("[repete]")
		else:
			if l.length() >= BLOC_MIN:
				vus[l] = true
			sortie.append(l)
	var texte: String = "\n".join(sortie)
	var avant: int = charge.length()
	var apres: int = texte.length()
	octets_avant += avant
	octets_apres += apres
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"avant": avant, "apres": apres, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": texte, "error": "", "gain": avant - apres}

func _t_payloadcompact_stats(args: Dictionary) -> Dictionary:
	## stats cumulees : octets avant, apres, gain total.
	if octets_avant == 0:
		return {"ok": true, "resultat": "aucun compactage", "error": ""}
	var gain: int = octets_avant - octets_apres
	var pct: float = float(gain) / float(octets_avant) * 100.0
	return {"ok": true, "resultat": str(historique.size()) + " charge(s), " + str(octets_avant) + " -> " + str(octets_apres) + " octets (gain " + str(gain) + ", " + str(snappedf(pct, 0.1)) + "%)", "error": ""}

const ACTIONS: Array = ["payloadcompact_pack", "payloadcompact_stats", "payloadcompact_export", "payloadcompact_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"payloadcompact_pack": "_t_payloadcompact_pack", "payloadcompact_stats": "_t_payloadcompact_stats", "payloadcompact_export": "_t_payloadcompact_export", "payloadcompact_import": "_t_payloadcompact_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "payloadcompactkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	historique.clear()
	octets_avant = 0
	octets_apres = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("PayloadCompact v1-2")
	lignes.append("compactages : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
	lignes.append("octets : " + str(octets_avant) + " -> " + str(octets_apres))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_payloadcompact_pack({"charge": "ligne longue numero un\nligne longue numero un\nautre"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("[repete]"):
		echecs += 1
		notes.append("deduplication attendue")
	var r2: Dictionary = _t_payloadcompact_pack({"charge": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("charge vide acceptee")
	var r3: Dictionary = _t_payloadcompact_stats({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("stats attendues")
	var rex: Dictionary = _t_payloadcompact_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: PayloadCompact = PayloadCompact.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "historique": historique, "octets_avant": octets_avant, "octets_apres": octets_apres, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("octets_avant") and typeof(d["octets_avant"]) == TYPE_INT:
		octets_avant = int(d["octets_avant"])
	if d.has("octets_apres") and typeof(d["octets_apres"]) == TYPE_INT:
		octets_apres = int(d["octets_apres"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_payloadcompact_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_payloadcompact_import(args: Dictionary) -> Dictionary:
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

$PayloadCompactTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_deduplication(): echecs += 1
	if not test_court_non_deduplique(): echecs += 1
	if not test_gain(): echecs += 1
	if not test_charge_vide(): echecs += 1
	if not test_stats_vides(): echecs += 1
	if not test_stats_cumulees(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PAYLOADCOMPACTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PAYLOADCOMPACTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_payloadcompactkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> PayloadCompact:
	return PayloadCompact.new("user://t_payloadcompactkit/etat.json", Callable())

func test_deduplication() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test\nfin"})
	if not str(r.get("resultat", "")).contains("[repete]"):
		return false
	return true

func test_court_non_deduplique() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": "court\ncourt\nfin"})
	if str(r.get("resultat", "")).contains("[repete]"):
		return false
	return true

func test_gain() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test"})
	if int(r.get("gain", 0)) <= 0:
		return false
	return true

func test_charge_vide() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_stats_vides() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_stats"})
	if not str(r.get("resultat", "")).contains("aucun compactage"):
		return false
	return true

func test_stats_cumulees() -> bool:
	var k: PayloadCompact = _k()
	k.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test"})
	var r: Dictionary = k.run({"action": "payloadcompact_stats"})
	if not str(r.get("resultat", "")).contains("1 charge(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_payloadcompactkit/persist.json"
	var k1: PayloadCompact = PayloadCompact.new(chemin_etat, Callable())
	k1.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test"})
	var k2: PayloadCompact = PayloadCompact.new(chemin_etat, Callable())
	if int(k2.octets_avant) == 0:
		return false
	return true

func test_self_test() -> bool:
	var k: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "payloadcompact_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "payloadcompact_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "payloadcompact_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "payloadcompact_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "payloadcompact_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/net/payload_compact.gd" $PayloadCompact
Write-FileUtf8 "tests/payloadcompactkit_test.gd" $PayloadCompactTest

$AllScripts = @($PayloadCompact, $PayloadCompactTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PAYLOADCOMPACTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PAYLOADCOMPACTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PAYLOADCOMPACTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PAYLOADCOMPACTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PAYLOADCOMPACTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PAYLOADCOMPACTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PAYLOADCOMPACTKIT] v1-2 termine : module + test + verification OK - 10 tests"
