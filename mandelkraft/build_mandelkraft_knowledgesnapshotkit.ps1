# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe knowledgesnapshotkit
# Module cible : addons/mandelkrafter/ai/tools/knowledge_snapshot.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_knowledgesnapshotkit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 499/500 knowledgesnapshotkit : KnowledgeSnapshot (GOUVERNANCE FINALE ET EPILOGUE)
# instantane des savoirs : export versionne complet des savoirs du projet a une date, empreinte, comparaison entre instantanes, plafonds.
# TOOLs : knowledgesnapshot_make, knowledgesnapshot_diff, knowledgesnapshot_export, knowledgesnapshot_import, aide, reset, version (7 TOOL(s))
# (v1-2) knowledgesnapshot_export / knowledgesnapshot_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : snapshotkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "knowledgesnapshot_make":
#       var ks_path: String = "res://addons/mandelkrafter/ai/tools/knowledge_snapshot.gd"
#       if not ResourceLoader.exists(ks_path):
#           return "ERROR: module knowledgesnapshotkit absent (executez build_mandelkraft_knowledgesnapshotkit.ps1)."
#       var ks_inst: RefCounted = load(ks_path).new()
#       var ks_res: Dictionary = ks_inst.call("run", args)
#       if not bool(ks_res.get("ok", false)):
#           return "ERROR: " + String(ks_res.get("error", ""))
#       return "OK: " + String(ks_res.get("resultat", ""))
#   "knowledgesnapshot_diff":
#       var ks2_path: String = "res://addons/mandelkrafter/ai/tools/knowledge_snapshot.gd"
#       if not ResourceLoader.exists(ks2_path):
#           return "ERROR: module knowledgesnapshotkit absent (executez build_mandelkraft_knowledgesnapshotkit.ps1)."
#       var ks2_inst: RefCounted = load(ks2_path).new()
#       var ks2_res: Dictionary = ks2_inst.call("run", args)
#       if not bool(ks2_res.get("ok", false)):
#           return "ERROR: " + String(ks2_res.get("error", ""))
#       return "OK: " + String(ks2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$KnowledgeSnapshot = @'
# addons/mandelkrafter/ai/tools/knowledge_snapshot.gd - classe KnowledgeSnapshot - Kit 499 knowledgesnapshotkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# instantanes : savoirs + empreinte, comparaison (ajouts, retraits), plafonds.
class_name KnowledgeSnapshot
extends RefCounted

const MARQUEUR: String = "knowledgesnapshotkit-v1-2"

const PLAFOND_INSTANTANES: int = 32
const PLAFOND_SAVOIRS: int = 256

var chemin_fichier: String = "user://ia/knowledgesnapshotkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var instantanes: Dictionary = {}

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

func _t_knowledgesnapshot_make(args: Dictionary) -> Dictionary:
	## fige un instantane : nom, savoirs (liste de chaines) ; empreinte du contenu.
	var nom: String = str(args.get("nom", ""))
	var savoirs: Array = args.get("savoirs", [])
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom manquant"}
	if savoirs.size() > PLAFOND_SAVOIRS:
		return {"ok": false, "resultat": "", "error": "plafond de savoirs atteint"}
	if instantanes.size() >= PLAFOND_INSTANTANES and not instantanes.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond d instantanes atteint"}
	var copie: Array = []
	for s: String in savoirs:
		copie.append(str(s))
	var empreinte: String = str(copie).md5_text().substr(0, 8)
	instantanes[nom] = {"savoirs": copie, "empreinte": empreinte, "date": _horodatage()}
	_sauver()
	return {"ok": true, "resultat": "instantane " + nom + " : " + str(copie.size()) + " savoirs, empreinte " + empreinte, "error": "", "empreinte": empreinte}

func _t_knowledgesnapshot_diff(args: Dictionary) -> Dictionary:
	## compare deux instantanes : ajouts et retraits.
	var a: String = str(args.get("avant", ""))
	var b: String = str(args.get("apres", ""))
	if not instantanes.has(a) or not instantanes.has(b):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane inconnu"}
	var sav_a: Array = instantanes[a]["savoirs"]
	var sav_b: Array = instantanes[b]["savoirs"]
	var ajouts: Array = []
	var retraits: Array = []
	for s: String in sav_b:
		if not sav_a.has(s):
			ajouts.append(s)
	for s: String in sav_a:
		if not sav_b.has(s):
			retraits.append(s)
	var lignes: Array = []
	lignes.append("avant : " + a + " (" + str(sav_a.size()) + "), apres : " + b + " (" + str(sav_b.size()) + ")")
	lignes.append("ajouts : " + (", ".join(ajouts) if ajouts.size() > 0 else "aucun"))
	lignes.append("retraits : " + (", ".join(retraits) if retraits.size() > 0 else "aucun"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "ajouts": ajouts, "retraits": retraits}

const ACTIONS: Array = ["knowledgesnapshot_make", "knowledgesnapshot_diff", "knowledgesnapshot_export", "knowledgesnapshot_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"knowledgesnapshot_make": "_t_knowledgesnapshot_make", "knowledgesnapshot_diff": "_t_knowledgesnapshot_diff", "knowledgesnapshot_export": "_t_knowledgesnapshot_export", "knowledgesnapshot_import": "_t_knowledgesnapshot_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "knowledgesnapshotkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	instantanes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("KnowledgeSnapshot v1-2")
	lignes.append("instantanes : " + str(instantanes.size()) + "/" + str(PLAFOND_INSTANTANES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_knowledgesnapshot_make({"nom": "s1", "savoirs": ["a", "b"]})
	if not bool(r1.get("ok", false)) or str(r1.get("empreinte", "")) == "":
		echecs += 1
		notes.append("instantane attendu")
	var r2: Dictionary = _t_knowledgesnapshot_make({"nom": "", "savoirs": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("nom vide accepte")
	var r3: Dictionary = _t_knowledgesnapshot_diff({"avant": "s1", "apres": "zz"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("instantane inconnu accepte")
	var rex: Dictionary = _t_knowledgesnapshot_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: KnowledgeSnapshot = KnowledgeSnapshot.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "instantanes": instantanes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("instantanes") and typeof(d["instantanes"]) == TYPE_DICTIONARY:
		instantanes = d["instantanes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_knowledgesnapshot_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_knowledgesnapshot_import(args: Dictionary) -> Dictionary:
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

$KnowledgeSnapshotTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_make(): echecs += 1
	if not test_empreinte_deterministe(): echecs += 1
	if not test_nom_manquant(): echecs += 1
	if not test_diff_ajout(): echecs += 1
	if not test_diff_retrait(): echecs += 1
	if not test_diff_inconnu(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[KNOWLEDGESNAPSHOTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[KNOWLEDGESNAPSHOTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_knowledgesnapshotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> KnowledgeSnapshot:
	return KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/etat.json", Callable())

func test_make() -> bool:
	var k: KnowledgeSnapshot = _k()
	var r: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "s", "savoirs": ["a"]})
	if not str(r.get("resultat", "")).contains("1 savoirs"):
		return false
	return true

func test_empreinte_deterministe() -> bool:
	var k: KnowledgeSnapshot = _k()
	var r1: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a", "b"]})
	var r2: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "s2", "savoirs": ["a", "b"]})
	if str(r1.get("empreinte", "")) != str(r2.get("empreinte", "")):
		return false
	return true

func test_nom_manquant() -> bool:
	var k: KnowledgeSnapshot = _k()
	var r: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "", "savoirs": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_diff_ajout() -> bool:
	var k: KnowledgeSnapshot = _k()
	k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a"]})
	k.run({"action": "knowledgesnapshot_make", "nom": "s2", "savoirs": ["a", "b"]})
	var r: Dictionary = k.run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "s2"})
	if not str(r.get("resultat", "")).contains("ajouts : b") or not str(r.get("resultat", "")).contains("retraits : aucun"):
		return false
	return true

func test_diff_retrait() -> bool:
	var k: KnowledgeSnapshot = _k()
	k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a", "b"]})
	k.run({"action": "knowledgesnapshot_make", "nom": "s2", "savoirs": ["a"]})
	var r: Dictionary = k.run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "s2"})
	if not str(r.get("resultat", "")).contains("retraits : b"):
		return false
	return true

func test_diff_inconnu() -> bool:
	var k: KnowledgeSnapshot = _k()
	k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": []})
	var r: Dictionary = k.run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_knowledgesnapshotkit/persist.json"
	var k1: KnowledgeSnapshot = KnowledgeSnapshot.new(chemin_etat, Callable())
	k1.run({"action": "knowledgesnapshot_make", "nom": "s", "savoirs": ["a"]})
	var k2: KnowledgeSnapshot = KnowledgeSnapshot.new(chemin_etat, Callable())
	if not k2.instantanes.has("s"):
		return false
	return true

func test_self_test() -> bool:
	var k: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "knowledgesnapshot_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "knowledgesnapshot_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "knowledgesnapshot_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "knowledgesnapshot_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "knowledgesnapshot_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/knowledge_snapshot.gd" $KnowledgeSnapshot
Write-FileUtf8 "tests/knowledgesnapshotkit_test.gd" $KnowledgeSnapshotTest

$AllScripts = @($KnowledgeSnapshot, $KnowledgeSnapshotTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[KNOWLEDGESNAPSHOTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[KNOWLEDGESNAPSHOTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[KNOWLEDGESNAPSHOTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[KNOWLEDGESNAPSHOTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[KNOWLEDGESNAPSHOTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[KNOWLEDGESNAPSHOTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[KNOWLEDGESNAPSHOTKIT] v1-2 termine : module + test + verification OK - 10 tests"
