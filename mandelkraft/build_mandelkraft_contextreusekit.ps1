# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe contextreusekit
# Module cible : addons/mandelkrafter/ai/core/context_reuse.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_contextreusekit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 423/500 contextreusekit : ContextReuse (IA V5 - AMELIORATION CONTINUE LOCALE)
# gabarits de contexte : par type de tache, gabarit declare (sections, ordre, plafond), empreinte, reutilisation mesuree, complement de turnpackkit.
# TOOLs : contextreuse_save, contextreuse_apply, contextreuse_report, contextreuse_export, contextreuse_import, aide, reset, version (8 TOOL(s))
# (v1-2) contextreuse_export / contextreuse_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : ctxselectkit, turnpackkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "contextreuse_apply":
#       var cx_path: String = "res://addons/mandelkrafter/ai/core/context_reuse.gd"
#       if not ResourceLoader.exists(cx_path):
#           return "ERROR: module contextreusekit absent (executez build_mandelkraft_contextreusekit.ps1)."
#       var cx_inst: RefCounted = load(cx_path).new()
#       var cx_res: Dictionary = cx_inst.call("run", args)
#       if not bool(cx_res.get("ok", false)):
#           return "ERROR: " + String(cx_res.get("error", ""))
#       return "OK: " + String(cx_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ContextReuse = @'
# addons/mandelkrafter/ai/core/context_reuse.gd - classe ContextReuse - Kit 423 contextreusekit - lot 43 - IA V5 - v1-2
# gabarits de contexte : sections ordonnees par type de tache, empreinte, compteur d usages.
class_name ContextReuse
extends RefCounted

const MARQUEUR: String = "contextreusekit-v1-2"

const PLAFOND_GABARITS: int = 32
const PLAFOND_SECTIONS: int = 16
const PLAFOND_DEFAUT: int = 10

var chemin_fichier: String = "user://ia/contextreusekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var gabarits: Dictionary = {}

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

func _t_contextreuse_save(args: Dictionary) -> Dictionary:
	## declare un gabarit de contexte pour un type de tache : sections ordonnees + plafond.
	var type: String = str(args.get("type", "")).strip_edges()
	var sections: Array = args.get("sections", []) as Array
	var plafond: int = int(args.get("plafond", PLAFOND_DEFAUT))
	if type == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type manquant"}
	if sections == null or sections.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "sections manquantes ou vides"}
	if sections.size() > PLAFOND_SECTIONS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "trop de sections (max " + str(PLAFOND_SECTIONS) + ")"}
	if plafond < 1 or plafond > 100:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond hors bornes (1 - 100)"}
	if gabarits.size() >= PLAFOND_GABARITS and not gabarits.has(type):
		return {"ok": false, "resultat": "", "error": "plafond gabarits atteint"}
	var empreinte: String = str(int(str(sections).hash()))
	var usages: int = 0
	if gabarits.has(type):
		usages = int((gabarits[type] as Dictionary).get("usages", 0))
	gabarits[type] = {"sections": sections, "plafond": plafond, "empreinte": empreinte, "usages": usages}
	_sauver()
	return {"ok": true, "resultat": "gabarit " + type + " enregistre (empreinte " + empreinte + ")", "error": "", "empreinte": empreinte}

func _t_contextreuse_apply(args: Dictionary) -> Dictionary:
	## applique un gabarit : renvoie les sections dans l ordre declare et compte l usage.
	var type: String = str(args.get("type", "")).strip_edges()
	if type == "" or not gabarits.has(type):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "gabarit inconnu : " + type}
	var g: Dictionary = gabarits[type] as Dictionary
	g["usages"] = int(g.get("usages", 0)) + 1
	gabarits[type] = g
	_sauver()
	var texte: String = "gabarit " + type + " : " + ", ".join(g.get("sections", [])) + " (usage n " + str(int(g["usages"])) + ")"
	return {"ok": true, "resultat": texte, "error": "", "sections": g.get("sections", [])}

func _t_contextreuse_report(args: Dictionary) -> Dictionary:
	## gabarits declares : usages, plafonds, empreintes.
	if gabarits.is_empty():
		return {"ok": true, "resultat": "aucun gabarit", "error": ""}
	var lignes: Array = []
	var cles: Array = gabarits.keys()
	cles.sort()
	for c: String in cles:
		var g: Dictionary = gabarits[c] as Dictionary
		lignes.append(c + " : " + str((g.get("sections", []) as Array).size()) + " section(s), " + str(int(g.get("usages", 0))) + " usage(s), plafond " + str(int(g.get("plafond", 0))) + ", empreinte " + str(g.get("empreinte", "")))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["contextreuse_save", "contextreuse_apply", "contextreuse_report", "contextreuse_export", "contextreuse_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"contextreuse_save": "_t_contextreuse_save", "contextreuse_apply": "_t_contextreuse_apply", "contextreuse_report": "_t_contextreuse_report", "contextreuse_export": "_t_contextreuse_export", "contextreuse_import": "_t_contextreuse_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "contextreusekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	gabarits.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ContextReuse v1-2")
	lignes.append("gabarits : " + str(gabarits.size()) + "/" + str(PLAFOND_GABARITS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_contextreuse_save({"type": "patch", "sections": ["objectif", "contraintes", "historique"]})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("save en echec")
	var r2: Dictionary = _t_contextreuse_apply({"type": "inconnu"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("gabarit inconnu accepte")
	var r3: Dictionary = _t_contextreuse_save({"type": "vide", "sections": []})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("sections vides acceptees")
	var rex: Dictionary = _t_contextreuse_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ContextReuse = ContextReuse.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "gabarits": gabarits, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("gabarits") and typeof(d["gabarits"]) == TYPE_DICTIONARY:
		gabarits = d["gabarits"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_contextreuse_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_contextreuse_import(args: Dictionary) -> Dictionary:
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

$ContextReuseTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_save_et_apply(): echecs += 1
	if not test_ordre_sections(): echecs += 1
	if not test_apply_inconnu(): echecs += 1
	if not test_sections_vides(): echecs += 1
	if not test_empreinte_stable(): echecs += 1
	if not test_usages_comptes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CONTEXTREUSEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CONTEXTREUSEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_contextreusekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ContextReuse:
	return ContextReuse.new("user://t_contextreusekit/etat.json", Callable())

func test_save_et_apply() -> bool:
	var k: ContextReuse = _k()
	k.run({"action": "contextreuse_save", "type": "patch", "sections": ["objectif", "contraintes"]})
	var r: Dictionary = k.run({"action": "contextreuse_apply", "type": "patch"})
	if (r.get("sections", []) as Array).size() != 2:
		return false
	return true

func test_ordre_sections() -> bool:
	var k: ContextReuse = _k()
	k.run({"action": "contextreuse_save", "type": "t", "sections": ["a", "b", "c"]})
	var r: Dictionary = k.run({"action": "contextreuse_apply", "type": "t"})
	if ", ".join(r.get("sections", [])) != "a, b, c":
		return false
	return true

func test_apply_inconnu() -> bool:
	var k: ContextReuse = _k()
	var r: Dictionary = k.run({"action": "contextreuse_apply", "type": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_sections_vides() -> bool:
	var k: ContextReuse = _k()
	var r: Dictionary = k.run({"action": "contextreuse_save", "type": "t", "sections": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_empreinte_stable() -> bool:
	var k: ContextReuse = _k()
	var r1: Dictionary = k.run({"action": "contextreuse_save", "type": "t", "sections": ["a", "b"]})
	var r2: Dictionary = k.run({"action": "contextreuse_save", "type": "t", "sections": ["a", "b"]})
	if str(r1.get("empreinte", "")) != str(r2.get("empreinte", "")):
		return false
	return true

func test_usages_comptes() -> bool:
	var k: ContextReuse = _k()
	k.run({"action": "contextreuse_save", "type": "t", "sections": ["a"]})
	k.run({"action": "contextreuse_apply", "type": "t"})
	k.run({"action": "contextreuse_apply", "type": "t"})
	var r: Dictionary = k.run({"action": "contextreuse_report"})
	if not str(r.get("resultat", "")).contains("2 usage(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_contextreusekit/persist.json"
	var k1: ContextReuse = ContextReuse.new(chemin_etat, Callable())
	k1.run({"action": "contextreuse_save", "type": "p", "sections": ["s1"]})
	var k2: ContextReuse = ContextReuse.new(chemin_etat, Callable())
	if not k2.gabarits.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: ContextReuse = ContextReuse.new("user://t_contextreusekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ContextReuse = ContextReuse.new("user://t_contextreusekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "contextreuse_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ContextReuse = ContextReuse.new("user://t_contextreusekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "contextreuse_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "contextreuse_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ContextReuse = ContextReuse.new("user://t_contextreusekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "contextreuse_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "contextreuse_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/context_reuse.gd" $ContextReuse
Write-FileUtf8 "tests/contextreusekit_test.gd" $ContextReuseTest

$AllScripts = @($ContextReuse, $ContextReuseTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CONTEXTREUSEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[CONTEXTREUSEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[CONTEXTREUSEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[CONTEXTREUSEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[CONTEXTREUSEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[CONTEXTREUSEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CONTEXTREUSEKIT] v1-2 termine : module + test + verification OK - 10 tests"
