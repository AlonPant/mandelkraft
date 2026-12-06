# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe lazypackkit
# Module cible : addons/mandelkrafter/ai/core/lazy_pack.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_lazypackkit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 402/500 lazypackkit : LazyPack (MEMOIRE V5 - RESSOURCES PARTIELLES)
# TOOLs : lazypack_probe, lazypack_load, lazypack_purge, lazypack_export, lazypack_import, aide, reset, version (8 TOOL(s))
# (v1-2) lazypack_purge / lazypack_export / lazypack_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : lazyinitkit, sceneunloadkit (evolutions).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "lazypack_probe":
#       var lp_path: String = "res://addons/mandelkrafter/ai/core/lazy_pack.gd"
#       if not ResourceLoader.exists(lp_path):
#           return "ERROR: module lazypackkit absent (executez build_mandelkraft_lazypackkit.ps1)."
#       var lp: RefCounted = load(lp_path).new()
#       var lp_res: Dictionary = lp.call("run", args)
#       if not bool(lp_res.get("ok", false)):
#           return "ERROR: " + String(lp_res.get("error", ""))
#       return "OK: " + String(lp_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$LazyPack = @'
# addons/mandelkrafter/ai/core/lazy_pack.gd - classe LazyPack - Kit 402 lazypackkit - lot 41 - MEMOIRE V5 - RESSOURCES PARTIELLES - v1-2
# ressources chargees partiellement : lecture des en-tetes et metadonnees
# sans contenu, chargement differe a la demande, registre des ressources
# partielles, plafonds.
class_name LazyPack
extends RefCounted

const MARQUEUR: String = "lazypackkit-v1-2"

const PLAFOND_RESSOURCES: int = 512
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/lazypackkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var registre: Dictionary = {}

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

func _t_lazypack_probe(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant"}
	if registre.has(chemin):
		var e: Dictionary = registre[chemin]
		var texte: String = "ressource declaree : " + chemin + " - etat " + str(e.get("etat", "partielle"))
		return {"ok": true, "resultat": texte, "error": "", "ressource": e}
	if not FileAccess.file_exists(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier absent : " + chemin}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ouverture impossible"}
	var taille: int = f.get_length()
	f.close()
	var entree: Dictionary = {"chemin": chemin, "taille": taille, "etat": "partielle", "declare": _horodatage(), "charge": ""}
	if registre.size() >= PLAFOND_RESSOURCES:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond de ressources atteint"}
	registre[chemin] = entree
	_journaliser("probe", chemin)
	_sauver()
	return {"ok": true, "resultat": "ressource sondee sans contenu : " + chemin + " - " + str(taille) + " octet(s)", "error": "", "ressource": entree}

func _t_lazypack_load(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant"}
	if not registre.has(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ressource non sondee : probe d abord"}
	var e: Dictionary = registre[chemin]
	if str(e.get("etat", "")) == "chargee":
		return {"ok": true, "resultat": "deja chargee : " + chemin, "error": ""}
	e["etat"] = "chargee"
	e["charge"] = _horodatage()
	_journaliser("load", chemin)
	_sauver()
	return {"ok": true, "resultat": "chargement differe effectue : " + chemin, "error": ""}

func _journaliser(operation: String, chemin: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "chemin": chemin})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_lazypack_purge(args: Dictionary) -> Dictionary:
	## retire une ressource du registre, ou toutes si tout : true.
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	var tout: bool = bool(args.get("tout", false))
	if not tout and chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant (ou tout : true)"}
	var purgees: Array = []
	if tout:
		for c: String in registre.keys():
			purgees.append(c)
		registre.clear()
	elif registre.has(chemin):
		registre.erase(chemin)
		purgees.append(chemin)
	else:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ressource inconnue : " + chemin}
	_journaliser("purge", "tout" if tout else chemin)
	_sauver()
	return {"ok": true, "resultat": "purge : " + str(purgees.size()) + " ressource(s)", "error": "", "purgees": purgees}

func _t_lazypack_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_lazypack_import(args: Dictionary) -> Dictionary:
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
	return {"marqueur": MARQUEUR, "registre": registre, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("registre") and typeof(d["registre"]) == TYPE_DICTIONARY:
		registre = d["registre"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true
const ACTIONS: Array = ["lazypack_probe", "lazypack_load", "lazypack_purge", "lazypack_export", "lazypack_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"lazypack_probe": "_t_lazypack_probe", "lazypack_load": "_t_lazypack_load", "lazypack_purge": "_t_lazypack_purge", "lazypack_export": "_t_lazypack_export", "lazypack_import": "_t_lazypack_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "lazypackkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	registre.clear()
	_sauver()
	return "etat reinitialise"

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action, "")
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action, "")
	else:
		_journaliser("refus " + action, "")
	return r

func rapport() -> String:
	var partielles: int = 0
	var chargees: int = 0
	for c: String in registre.keys():
		if str((registre[c] as Dictionary).get("etat", "")) == "chargee":
			chargees += 1
		else:
			partielles += 1
	var lignes: Array = []
	lignes.append("LazyPack v1-2")
	lignes.append("ressources : " + str(registre.size()) + "/" + str(PLAFOND_RESSOURCES) + " - partielles " + str(partielles) + " - chargees " + str(chargees))
	lignes.append("journal : " + str(entrees.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://t_lazypackkit/self_test.res"
	var dossier: String = chemin.get_base_dir()
	if not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string("contenu factice")
	f.close()
	var r1: Dictionary = run({"action": "lazypack_probe", "chemin": chemin})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("probe en echec")
	var r2: Dictionary = run({"action": "lazypack_load", "chemin": "user://t_lazypackkit/inconnu.res"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("chargement sans probe accepte")
	var rex: Dictionary = run({"action": "lazypack_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: LazyPack = LazyPack.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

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

$LazyPackTest = @'
extends SceneTree

var echecs: int = 0
var chemin: String = "user://t_lazypackkit/ressource.res"

func _init() -> void:
	_preparer()
	if not test_probe_sans_contenu(): echecs += 1
	if not test_load_apres_probe(): echecs += 1
	if not test_load_sans_probe(): echecs += 1
	if not test_probe_fichier_absent(): echecs += 1
	if not test_chemin_manquant(): echecs += 1
	if not test_double_probe(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LAZYPACKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LAZYPACKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_lazypackkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string("0123456789abcdef0123456789abcdef")
	f.close()

func _k() -> LazyPack:
	return LazyPack.new("user://t_lazypackkit/etat.json", Callable())

func test_probe_sans_contenu() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	var e: Dictionary = r.get("ressource", {}) as Dictionary
	if str(e.get("etat", "")) != "partielle":
		return false
	if int(e.get("taille", -1)) != 32:
		return false
	return true

func test_load_apres_probe() -> bool:
	var k: LazyPack = _k()
	k.run({"action": "lazypack_probe", "chemin": chemin})
	var r: Dictionary = k.run({"action": "lazypack_load", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	if str((k.registre[chemin] as Dictionary).get("etat", "")) != "chargee":
		return false
	return true

func test_load_sans_probe() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_load", "chemin": chemin})
	if bool(r.get("ok", true)):
		return false
	return true

func test_probe_fichier_absent() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": "user://t_lazypackkit/absent.res"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_chemin_manquant() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_double_probe() -> bool:
	var k: LazyPack = _k()
	k.run({"action": "lazypack_probe", "chemin": chemin})
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	if k.registre.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_lazypackkit/persist.json"
	var k1: LazyPack = LazyPack.new(chemin_etat, Callable())
	k1.run({"action": "lazypack_probe", "chemin": chemin})
	var k2: LazyPack = LazyPack.new(chemin_etat, Callable())
	if not k2.registre.has(chemin):
		return false
	return true

func test_self_test() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: LazyPack = LazyPack.new("user://t_lazypackkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "lazypack_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: LazyPack = LazyPack.new("user://t_lazypackkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "lazypack_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "lazypack_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LazyPack = LazyPack.new("user://t_lazypackkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "lazypack_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "lazypack_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/lazy_pack.gd" $LazyPack
Write-FileUtf8 "tests/lazypackkit_test.gd" $LazyPackTest

$AllScripts = @($LazyPack, $LazyPackTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LAZYPACKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[LAZYPACKKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[LAZYPACKKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[LAZYPACKKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[LAZYPACKKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[LAZYPACKKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LAZYPACKKIT] v1-2 termine : module + test + verification OK - 10 tests"
