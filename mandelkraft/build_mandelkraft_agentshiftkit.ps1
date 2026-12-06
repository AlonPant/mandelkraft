# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agentshiftkit
# Module cible : addons/mandelkrafter/ai/core/agent_shift.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agentshiftkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 474/500 agentshiftkit : AgentShift (EXPERIENCE DES AGENTS V2)
# equipes et rotations : shifts declares (fenetres horaires, plafonds par shift), rotation des agents de fond, journal des shifts, complement de backgroundthrottlekit.
# TOOLs : agentshift_define, agentshift_status, agentshift_export, agentshift_import, aide, reset, version (7 TOOL(s))
# (v1-2) agentshift_export / agentshift_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : cronkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agentshift_define":
#       var as_path: String = "res://addons/mandelkrafter/ai/core/agent_shift.gd"
#       if not ResourceLoader.exists(as_path):
#           return "ERROR: module agentshiftkit absent (executez build_mandelkraft_agentshiftkit.ps1)."
#       var as_inst: RefCounted = load(as_path).new()
#       var as_res: Dictionary = as_inst.call("run", args)
#       if not bool(as_res.get("ok", false)):
#           return "ERROR: " + String(as_res.get("error", ""))
#       return "OK: " + String(as_res.get("resultat", ""))
#   "agentshift_status":
#       var as2_path: String = "res://addons/mandelkrafter/ai/core/agent_shift.gd"
#       if not ResourceLoader.exists(as2_path):
#           return "ERROR: module agentshiftkit absent (executez build_mandelkraft_agentshiftkit.ps1)."
#       var as2_inst: RefCounted = load(as2_path).new()
#       var as2_res: Dictionary = as2_inst.call("run", args)
#       if not bool(as2_res.get("ok", false)):
#           return "ERROR: " + String(as2_res.get("error", ""))
#       return "OK: " + String(as2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentShift = @'
# addons/mandelkrafter/ai/core/agent_shift.gd - classe AgentShift - Kit 474 agentshiftkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# shifts : nom, fenetre (debut, fin), plafond d agents ; rotation et journal ; horloge injectable.
class_name AgentShift
extends RefCounted

const MARQUEUR: String = "agentshiftkit-v1-2"

const PLAFOND_SHIFTS: int = 16

var chemin_fichier: String = "user://ia/agentshiftkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var shifts: Dictionary = {}
var journal: Array = []
var index_rotation: int = 0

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

func _t_agentshift_define(args: Dictionary) -> Dictionary:
	## definit un shift : nom, debut (heure 0-23), fin (heure 0-23), plafond.
	var nom: String = str(args.get("nom", ""))
	var debut: int = int(args.get("debut", -1))
	var fin: int = int(args.get("fin", -1))
	var plafond: int = int(args.get("plafond", 1))
	if nom == "" or debut < 0 or debut > 23 or fin < 0 or fin > 23:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom et heures 0-23 requis"}
	if shifts.size() >= PLAFOND_SHIFTS and not shifts.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond de shifts atteint"}
	shifts[nom] = {"debut": debut, "fin": fin, "plafond": plafond}
	journal.append(_horodatage() + " shift " + nom + " defini (" + str(debut) + "-" + str(fin) + ", plafond " + str(plafond) + ")")
	_sauver()
	return {"ok": true, "resultat": "shift " + nom + " defini : " + str(debut) + "-" + str(fin) + " (plafond " + str(plafond) + ")", "error": ""}

func _t_agentshift_status(args: Dictionary) -> Dictionary:
	## statut : shift actif selon l heure courante (horloge injectable), agent de fond designe par rotation.
	var heure: int = int(args.get("heure", -1))
	if heure < 0:
		var h: String = _horodatage()
		var pos: int = h.find(" ")
		if pos >= 0 and h.length() >= pos + 3:
			heure = int(h.substr(pos + 1, 2))
	if heure < 0 or heure > 23:
		heure = 0
	var actifs: Array = []
	for nom: String in shifts:
		var d: Dictionary = shifts[nom]
		var deb: int = int(d.get("debut", 0))
		var fi: int = int(d.get("fin", 0))
		var actif: bool = false
		if deb <= fi:
			actif = heure >= deb and heure <= fi
		else:
			actif = heure >= deb or heure <= fi
		if actif:
			actifs.append(nom + " (" + str(deb) + "-" + str(fi) + ")")
	var agent: String = "aucun"
	if actifs.size() > 0:
		index_rotation = (index_rotation + 1) % actifs.size()
		agent = "agent de fond : " + str(actifs[index_rotation])
	var lignes: Array = []
	lignes.append("heure : " + str(heure) + "h")
	lignes.append("shifts : " + str(shifts.size()) + "/" + str(PLAFOND_SHIFTS))
	lignes.append("actifs : " + str(actifs.size()))
	for a: String in actifs:
		lignes.append(a)
	lignes.append(agent)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "actifs": actifs}

const ACTIONS: Array = ["agentshift_define", "agentshift_status", "agentshift_export", "agentshift_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentshift_define": "_t_agentshift_define", "agentshift_status": "_t_agentshift_status", "agentshift_export": "_t_agentshift_export", "agentshift_import": "_t_agentshift_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agentshiftkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	shifts.clear()
	journal.clear()
	index_rotation = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentShift v1-2")
	lignes.append("shifts : " + str(shifts.size()))
	lignes.append("journal : " + str(journal.size()) + " ligne(s)")
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agentshift_define({"nom": "nuit", "debut": 22, "fin": 6, "plafond": 2})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("nuit defini"):
		echecs += 1
		notes.append("shift defini attendu")
	var r2: Dictionary = _t_agentshift_define({"nom": "mauvais", "debut": 25, "fin": 6})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("heure invalide acceptee")
	var r3: Dictionary = _t_agentshift_status({"heure": 23})
	if not bool(r3.get("ok", false)) or int(r3.get("actifs", []).size()) != 1:
		echecs += 1
		notes.append("shift nuit actif a 23h attendu")
	var rex: Dictionary = _t_agentshift_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentShift = AgentShift.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "shifts": shifts, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("shifts") and typeof(d["shifts"]) == TYPE_DICTIONARY:
		shifts = d["shifts"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentshift_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentshift_import(args: Dictionary) -> Dictionary:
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

$AgentShiftTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_define_simple(): echecs += 1
	if not test_heures_invalides(): echecs += 1
	if not test_shift_actif(): echecs += 1
	if not test_shift_inactif(): echecs += 1
	if not test_shift_chevauchant_minuit(): echecs += 1
	if not test_rotation(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTSHIFTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTSHIFTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentshiftkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentShift:
	return AgentShift.new("user://t_agentshiftkit/etat.json", Callable())

func test_define_simple() -> bool:
	var k: AgentShift = _k()
	var r: Dictionary = k.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_heures_invalides() -> bool:
	var k: AgentShift = _k()
	var r: Dictionary = k.run({"action": "agentshift_define", "nom": "x", "debut": 24, "fin": 2})
	if bool(r.get("ok", true)):
		return false
	return true

func test_shift_actif() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 12})
	if int(r.get("actifs", []).size()) != 1:
		return false
	return true

func test_shift_inactif() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 3})
	if int(r.get("actifs", []).size()) != 0:
		return false
	return true

func test_shift_chevauchant_minuit() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "nuit", "debut": 22, "fin": 6, "plafond": 1})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 2})
	if int(r.get("actifs", []).size()) != 1:
		return false
	return true

func test_rotation() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "a", "debut": 0, "fin": 23, "plafond": 1})
	k.run({"action": "agentshift_define", "nom": "b", "debut": 0, "fin": 23, "plafond": 1})
	k.run({"action": "agentshift_status", "heure": 10})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 10})
	if not str(r.get("resultat", "")).contains("agent de fond :"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentshiftkit/persist.json"
	var k1: AgentShift = AgentShift.new(chemin_etat, Callable())
	k1.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	var k2: AgentShift = AgentShift.new(chemin_etat, Callable())
	if not k2.shifts.has("jour"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentShift = AgentShift.new("user://t_agentshiftkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentShift = AgentShift.new("user://t_agentshiftkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentshift_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentShift = AgentShift.new("user://t_agentshiftkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentshift_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentshift_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentShift = AgentShift.new("user://t_agentshiftkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentshift_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentshift_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/agent_shift.gd" $AgentShift
Write-FileUtf8 "tests/agentshiftkit_test.gd" $AgentShiftTest

$AllScripts = @($AgentShift, $AgentShiftTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTSHIFTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTSHIFTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTSHIFTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTSHIFTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTSHIFTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTSHIFTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTSHIFTKIT] v1-2 termine : module + test + verification OK - 10 tests"
