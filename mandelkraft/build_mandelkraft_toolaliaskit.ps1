# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe toolaliaskit
# Module cible : addons/mandelkrafter/ai/tools/tool_alias.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_toolaliaskit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 434/500 toolaliaskit : ToolAlias (PROTOCOLE ET OUTILS V2)
# alias de TOOLs : noms courts declares, mapping vers le nom canonique, detection d ambiguite, plafonds, complement de cmdkit.
# TOOLs : toolalias_add, toolalias_resolve, toolalias_export, toolalias_import, aide, reset, version (7 TOOL(s))
# (v1-2) toolalias_export / toolalias_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : toolrouterkit, cmdsuggestkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "toolalias_resolve":
#       var ta_path: String = "res://addons/mandelkrafter/ai/tools/tool_alias.gd"
#       if not ResourceLoader.exists(ta_path):
#           return "ERROR: module toolaliaskit absent (executez build_mandelkraft_toolaliaskit.ps1)."
#       var ta_inst: RefCounted = load(ta_path).new()
#       var ta_res: Dictionary = ta_inst.call("run", args)
#       if not bool(ta_res.get("ok", false)):
#           return "ERROR: " + String(ta_res.get("error", ""))
#       return "OK: " + String(ta_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ToolAlias = @'
# addons/mandelkrafter/ai/tools/tool_alias.gd - classe ToolAlias - Kit 434 toolaliaskit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# alias : nom court vers nom canonique, ambiguite refusee, resolution.
class_name ToolAlias
extends RefCounted

const MARQUEUR: String = "toolaliaskit-v1-2"

const PLAFOND_ALIAS: int = 128

var chemin_fichier: String = "user://ia/toolaliaskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var alias: Dictionary = {}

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

func _t_toolalias_add(args: Dictionary) -> Dictionary:
	## declare un alias vers un nom canonique ; refuse l ambiguite (alias deja mappe autre part).
	var nom: String = str(args.get("alias", "")).strip_edges()
	var canonique: String = str(args.get("canonique", "")).strip_edges()
	if nom == "" or canonique == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "alias et canonique requis"}
	if alias.size() >= PLAFOND_ALIAS and not alias.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond alias atteint"}
	if alias.has(nom) and str(alias[nom]) != canonique:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ambiguite : " + nom + " deja mappe vers " + str(alias[nom])}
	alias[nom] = canonique
	_sauver()
	return {"ok": true, "resultat": "alias " + nom + " -> " + canonique, "error": ""}

func _t_toolalias_resolve(args: Dictionary) -> Dictionary:
	## resolve un alias vers son nom canonique.
	var nom: String = str(args.get("alias", "")).strip_edges()
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "alias manquant"}
	if not alias.has(nom):
		return {"ok": true, "resultat": "pas d alias pour " + nom, "error": "", "canonique": nom}
	return {"ok": true, "resultat": nom + " -> " + str(alias[nom]), "error": "", "canonique": str(alias[nom])}

const ACTIONS: Array = ["toolalias_add", "toolalias_resolve", "toolalias_export", "toolalias_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolalias_add": "_t_toolalias_add", "toolalias_resolve": "_t_toolalias_resolve", "toolalias_export": "_t_toolalias_export", "toolalias_import": "_t_toolalias_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "toolaliaskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	alias.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolAlias v1-2")
	lignes.append("alias : " + str(alias.size()) + "/" + str(PLAFOND_ALIAS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_toolalias_add({"alias": "pk", "canonique": "patchkit"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("add en echec")
	var r2: Dictionary = _t_toolalias_add({"alias": "pk", "canonique": "autre"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("ambiguite acceptee")
	var r3: Dictionary = _t_toolalias_resolve({"alias": "pk"})
	if not bool(r3.get("ok", false)) or str(r3.get("canonique", "")) != "patchkit":
		echecs += 1
		notes.append("resolution attendue")
	var rex: Dictionary = _t_toolalias_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolAlias = ToolAlias.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "alias": alias, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("alias") and typeof(d["alias"]) == TYPE_DICTIONARY:
		alias = d["alias"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolalias_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolalias_import(args: Dictionary) -> Dictionary:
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

$ToolAliasTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_et_resolve(): echecs += 1
	if not test_ambiguite_refusee(): echecs += 1
	if not test_readdition_idempotente(): echecs += 1
	if not test_resolve_sans_alias(): echecs += 1
	if not test_champ_manquant(): echecs += 1
	if not test_alias_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLALIASKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLALIASKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolaliaskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolAlias:
	return ToolAlias.new("user://t_toolaliaskit/etat.json", Callable())

func test_add_et_resolve() -> bool:
	var k: ToolAlias = _k()
	k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	var r: Dictionary = k.run({"action": "toolalias_resolve", "alias": "pk"})
	if str(r.get("canonique", "")) != "patchkit":
		return false
	return true

func test_ambiguite_refusee() -> bool:
	var k: ToolAlias = _k()
	k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	var r: Dictionary = k.run({"action": "toolalias_add", "alias": "pk", "canonique": "packkit"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_readdition_idempotente() -> bool:
	var k: ToolAlias = _k()
	k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	var r: Dictionary = k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_resolve_sans_alias() -> bool:
	var k: ToolAlias = _k()
	var r: Dictionary = k.run({"action": "toolalias_resolve", "alias": "inconnu"})
	if not bool(r.get("ok", false)) or str(r.get("canonique", "")) != "inconnu":
		return false
	return true

func test_champ_manquant() -> bool:
	var k: ToolAlias = _k()
	var r: Dictionary = k.run({"action": "toolalias_add", "alias": "", "canonique": "c"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_alias_manquant() -> bool:
	var k: ToolAlias = _k()
	var r: Dictionary = k.run({"action": "toolalias_resolve", "alias": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolaliaskit/persist.json"
	var k1: ToolAlias = ToolAlias.new(chemin_etat, Callable())
	k1.run({"action": "toolalias_add", "alias": "p", "canonique": "patchkit"})
	var k2: ToolAlias = ToolAlias.new(chemin_etat, Callable())
	if str(k2.alias.get("p", "")) != "patchkit":
		return false
	return true

func test_self_test() -> bool:
	var k: ToolAlias = ToolAlias.new("user://t_toolaliaskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolAlias = ToolAlias.new("user://t_toolaliaskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolalias_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ToolAlias = ToolAlias.new("user://t_toolaliaskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolalias_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolalias_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolAlias = ToolAlias.new("user://t_toolaliaskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolalias_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolalias_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tool_alias.gd" $ToolAlias
Write-FileUtf8 "tests/toolaliaskit_test.gd" $ToolAliasTest

$AllScripts = @($ToolAlias, $ToolAliasTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TOOLALIASKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TOOLALIASKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TOOLALIASKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TOOLALIASKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TOOLALIASKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TOOLALIASKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TOOLALIASKIT] v1-2 termine : module + test + verification OK - 10 tests"
