# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe hashidkit
# Module cible : addons/mandelkrafter/ai/tools/hash_id.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_hashidkit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 487/500 hashidkit : HashId (UTILITAIRES V2)
# identifiants courts lisibles : empreinte tronquee + prefixe par type (fichier, mission, TOOL), unicite verifiee, plafonds.
# TOOLs : hashid_make, hashid_export, hashid_import, aide, reset, version (6 TOOL(s))
# (v1-2) hashid_export / hashid_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : uuidkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "hashid_make":
#       var hi_path: String = "res://addons/mandelkrafter/ai/tools/hash_id.gd"
#       if not ResourceLoader.exists(hi_path):
#           return "ERROR: module hashidkit absent (executez build_mandelkraft_hashidkit.ps1)."
#       var hi_inst: RefCounted = load(hi_path).new()
#       var hi_res: Dictionary = hi_inst.call("run", args)
#       if not bool(hi_res.get("ok", false)):
#           return "ERROR: " + String(hi_res.get("error", ""))
#       return "OK: " + String(hi_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$HashId = @'
# addons/mandelkrafter/ai/tools/hash_id.gd - classe HashId - Kit 487 hashidkit - lot 49 - UTILITAIRES V2 - v1-2
# ids courts : prefixe par type + empreinte tronquee, unicite verifiee.
class_name HashId
extends RefCounted

const MARQUEUR: String = "hashidkit-v1-2"

const PREFIXES: Dictionary = {"fichier": "f", "mission": "m", "tool": "t"}
const LONGUEUR_EMPREINTE: int = 6

var chemin_fichier: String = "user://ia/hashidkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var ids: Dictionary = {}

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

func _t_hashid_make(args: Dictionary) -> Dictionary:
	## fabrique un id court : type (fichier, mission, tool) + contenu.
	var type: String = str(args.get("type", ""))
	var contenu: String = str(args.get("contenu", ""))
	if not PREFIXES.has(type):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type inconnu (fichier, mission, tool)"}
	if contenu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contenu manquant"}
	var empreinte: String = contenu.md5_text().substr(0, LONGUEUR_EMPREINTE)
	var ident: String = str(PREFIXES[type]) + "-" + empreinte
	if ids.has(ident) and str(ids[ident]) != contenu:
		return {"ok": false, "resultat": "", "error": "collision d empreinte sur " + ident}
	ids[ident] = contenu
	_sauver()
	return {"ok": true, "resultat": ident, "error": "", "id": ident}

const ACTIONS: Array = ["hashid_make", "hashid_export", "hashid_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"hashid_make": "_t_hashid_make", "hashid_export": "_t_hashid_export", "hashid_import": "_t_hashid_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "hashidkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	ids.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("HashId v1-2")
	lignes.append("ids emis : " + str(ids.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_hashid_make({"type": "fichier", "contenu": "a.gd"})
	if not bool(r1.get("ok", false)) or not str(r1.get("id", "")).begins_with("f-"):
		echecs += 1
		notes.append("id fichier attendu")
	var r2: Dictionary = _t_hashid_make({"type": "zz", "contenu": "x"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("type inconnu accepte")
	var r3: Dictionary = _t_hashid_make({"type": "mission", "contenu": "m1"})
	if not bool(r3.get("ok", false)) or not str(r3.get("id", "")).begins_with("m-"):
		echecs += 1
		notes.append("id mission attendu")
	var rex: Dictionary = _t_hashid_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: HashId = HashId.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "ids": ids, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("ids") and typeof(d["ids"]) == TYPE_DICTIONARY:
		ids = d["ids"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_hashid_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_hashid_import(args: Dictionary) -> Dictionary:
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

$HashIdTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_prefixe_fichier(): echecs += 1
	if not test_prefixe_mission(): echecs += 1
	if not test_prefixe_tool(): echecs += 1
	if not test_deterministe(): echecs += 1
	if not test_type_inconnu(): echecs += 1
	if not test_longueur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[HASHIDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[HASHIDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_hashidkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> HashId:
	return HashId.new("user://t_hashidkit/etat.json", Callable())

func test_prefixe_fichier() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	if not str(r.get("id", "")).begins_with("f-"):
		return false
	return true

func test_prefixe_mission() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "mission", "contenu": "m1"})
	if not str(r.get("id", "")).begins_with("m-"):
		return false
	return true

func test_prefixe_tool() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "tool", "contenu": "t1"})
	if not str(r.get("id", "")).begins_with("t-"):
		return false
	return true

func test_deterministe() -> bool:
	var k: HashId = _k()
	var r1: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	var r2: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	if str(r1.get("id", "")) != str(r2.get("id", "")):
		return false
	return true

func test_type_inconnu() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "zz", "contenu": "x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_longueur() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	if str(r.get("id", "")).length() != 2 + HashId.LONGUEUR_EMPREINTE:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_hashidkit/persist.json"
	var k1: HashId = HashId.new(chemin_etat, Callable())
	k1.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	var k2: HashId = HashId.new(chemin_etat, Callable())
	if k2.ids.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: HashId = HashId.new("user://t_hashidkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: HashId = HashId.new("user://t_hashidkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "hashid_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: HashId = HashId.new("user://t_hashidkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "hashid_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "hashid_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: HashId = HashId.new("user://t_hashidkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "hashid_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "hashid_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/hash_id.gd" $HashId
Write-FileUtf8 "tests/hashidkit_test.gd" $HashIdTest

$AllScripts = @($HashId, $HashIdTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[HASHIDKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[HASHIDKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[HASHIDKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[HASHIDKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[HASHIDKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[HASHIDKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[HASHIDKIT] v1-2 termine : module + test + verification OK - 10 tests"
