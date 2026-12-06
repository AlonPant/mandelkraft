# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe provenancekit
# Module cible : addons/mandelkrafter/ai/tools/provenance.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_provenancekit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 492/500 provenancekit : Provenance (GOUVERNANCE FINALE ET EPILOGUE)
# provenance des fichiers : quel monolithe, quelle version, quelle mission a cree ou modifie chaque fichier, registre declare, rapport par fichier, plafonds.
# TOOLs : provenance_lookup, provenance_report, provenance_export, provenance_import, aide, reset, version (7 TOOL(s))
# (v1-2) provenance_export / provenance_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : archeokit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "provenance_lookup":
#       var pv_path: String = "res://addons/mandelkrafter/ai/tools/provenance.gd"
#       if not ResourceLoader.exists(pv_path):
#           return "ERROR: module provenancekit absent (executez build_mandelkraft_provenancekit.ps1)."
#       var pv_inst: RefCounted = load(pv_path).new()
#       var pv_res: Dictionary = pv_inst.call("run", args)
#       if not bool(pv_res.get("ok", false)):
#           return "ERROR: " + String(pv_res.get("error", ""))
#       return "OK: " + String(pv_res.get("resultat", ""))
#   "provenance_report":
#       var pv2_path: String = "res://addons/mandelkrafter/ai/tools/provenance.gd"
#       if not ResourceLoader.exists(pv2_path):
#           return "ERROR: module provenancekit absent (executez build_mandelkraft_provenancekit.ps1)."
#       var pv2_inst: RefCounted = load(pv2_path).new()
#       var pv2_res: Dictionary = pv2_inst.call("run", args)
#       if not bool(pv2_res.get("ok", false)):
#           return "ERROR: " + String(pv2_res.get("error", ""))
#       return "OK: " + String(pv2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Provenance = @'
# addons/mandelkrafter/ai/tools/provenance.gd - classe Provenance - Kit 492 provenancekit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# provenance : registre fichier -> (monolithe, version, mission), historique conserve.
class_name Provenance
extends RefCounted

const MARQUEUR: String = "provenancekit-v1-2"

const PLAFOND_REGISTRE: int = 512

var chemin_fichier: String = "user://ia/provenancekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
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

func _t_provenance_lookup(args: Dictionary) -> Dictionary:
	## declare la provenance d un fichier : fichier, monolithe, version, mission.
	var fichier: String = str(args.get("fichier", ""))
	var monolithe: String = str(args.get("monolithe", ""))
	if fichier == "" or monolithe == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier ou monolithe manquant"}
	if registre.size() >= PLAFOND_REGISTRE and not registre.has(fichier):
		return {"ok": false, "resultat": "", "error": "plafond de registre atteint"}
	var entree: Dictionary = {"monolithe": monolithe, "version": str(args.get("version", "v1-2")), "mission": str(args.get("mission", "")), "date": _horodatage()}
	if registre.has(fichier):
		(registre[fichier] as Array).append(entree)
	else:
		registre[fichier] = [entree]
	_sauver()
	return {"ok": true, "resultat": fichier + " <- " + monolithe + " (" + str(entree["version"]) + ")", "error": ""}

func _t_provenance_report(args: Dictionary) -> Dictionary:
	## rapport par fichier : derniere provenance connue.
	var fichier: String = str(args.get("fichier", ""))
	if fichier == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier manquant"}
	if not registre.has(fichier):
		return {"ok": false, "resultat": "", "error": "fichier sans provenance"}
	var historique: Array = registre[fichier]
	var derniere: Dictionary = historique[historique.size() - 1]
	var lignes: Array = []
	lignes.append("fichier : " + fichier)
	lignes.append("monolithe : " + str(derniere.get("monolithe", "")))
	lignes.append("version : " + str(derniere.get("version", "")))
	lignes.append("mission : " + str(derniere.get("mission", "")))
	lignes.append("revisions : " + str(historique.size()))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["provenance_lookup", "provenance_report", "provenance_export", "provenance_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"provenance_lookup": "_t_provenance_lookup", "provenance_report": "_t_provenance_report", "provenance_export": "_t_provenance_export", "provenance_import": "_t_provenance_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "provenancekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	registre.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Provenance v1-2")
	lignes.append("fichiers suivis : " + str(registre.size()) + "/" + str(PLAFOND_REGISTRE))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_provenance_lookup({"fichier": "a.gd", "monolithe": "streamloadkit", "version": "v1-2", "mission": "m1"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declaration attendue")
	var r2: Dictionary = _t_provenance_report({"fichier": "a.gd"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("streamloadkit"):
		echecs += 1
		notes.append("rapport attendu")
	var r3: Dictionary = _t_provenance_report({"fichier": "zz.gd"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("fichier sans provenance accepte")
	var rex: Dictionary = _t_provenance_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Provenance = Provenance.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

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

func _t_provenance_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_provenance_import(args: Dictionary) -> Dictionary:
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

$ProvenanceTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declaration(): echecs += 1
	if not test_champs_manquants(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_historique(): echecs += 1
	if not test_sans_provenance(): echecs += 1
	if not test_registre_taille(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROVENANCEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROVENANCEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_provenancekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Provenance:
	return Provenance.new("user://t_provenancekit/etat.json", Callable())

func test_declaration() -> bool:
	var k: Provenance = _k()
	var r: Dictionary = k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	if not str(r.get("resultat", "")).contains("f.gd <- m1"):
		return false
	return true

func test_champs_manquants() -> bool:
	var k: Provenance = _k()
	var r: Dictionary = k.run({"action": "provenance_lookup", "fichier": "", "monolithe": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: Provenance = _k()
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1", "version": "v2", "mission": "mx"})
	var r: Dictionary = k.run({"action": "provenance_report", "fichier": "f.gd"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("monolithe : m1") or not texte.contains("version : v2") or not texte.contains("mission : mx"):
		return false
	return true

func test_historique() -> bool:
	var k: Provenance = _k()
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m2"})
	var r: Dictionary = k.run({"action": "provenance_report", "fichier": "f.gd"})
	if not str(r.get("resultat", "")).contains("revisions : 2") or not str(r.get("resultat", "")).contains("monolithe : m2"):
		return false
	return true

func test_sans_provenance() -> bool:
	var k: Provenance = _k()
	var r: Dictionary = k.run({"action": "provenance_report", "fichier": "zz.gd"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_registre_taille() -> bool:
	var k: Provenance = _k()
	k.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	if not str(k.rapport()).contains("fichiers suivis : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_provenancekit/persist.json"
	var k1: Provenance = Provenance.new(chemin_etat, Callable())
	k1.run({"action": "provenance_lookup", "fichier": "f.gd", "monolithe": "m1"})
	var k2: Provenance = Provenance.new(chemin_etat, Callable())
	if not k2.registre.has("f.gd"):
		return false
	return true

func test_self_test() -> bool:
	var k: Provenance = Provenance.new("user://t_provenancekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Provenance = Provenance.new("user://t_provenancekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "provenance_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Provenance = Provenance.new("user://t_provenancekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "provenance_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "provenance_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Provenance = Provenance.new("user://t_provenancekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "provenance_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "provenance_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/provenance.gd" $Provenance
Write-FileUtf8 "tests/provenancekit_test.gd" $ProvenanceTest

$AllScripts = @($Provenance, $ProvenanceTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PROVENANCEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PROVENANCEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PROVENANCEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PROVENANCEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PROVENANCEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PROVENANCEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PROVENANCEKIT] v1-2 termine : module + test + verification OK - 10 tests"
