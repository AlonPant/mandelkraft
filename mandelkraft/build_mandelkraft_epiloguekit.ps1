# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe epiloguekit
# Module cible : addons/mandelkrafter/ai/tools/epilogue.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_epiloguekit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 500/500 epiloguekit : Epilogue (GOUVERNANCE FINALE ET EPILOGUE)
# epilogue de la roadmap 500 : bilan des cinq volets (500 monolithes), verdict par priorite (memoire, autonomie, IA, exports, finalisation), lecons extraites, rapport final pour Jules, complement de rollupkit (etat) par le bilan historique.
# TOOLs : epilogue_build, epilogue_export, epilogue_import, aide, reset, version (6 TOOL(s))
# (v1-2) epilogue_export / epilogue_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : rollupkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "epilogue_build":
#       var ep_path: String = "res://addons/mandelkrafter/ai/tools/epilogue.gd"
#       if not ResourceLoader.exists(ep_path):
#           return "ERROR: module epiloguekit absent (executez build_mandelkraft_epiloguekit.ps1)."
#       var ep_inst: RefCounted = load(ep_path).new()
#       var ep_res: Dictionary = ep_inst.call("run", args)
#       if not bool(ep_res.get("ok", false)):
#           return "ERROR: " + String(ep_res.get("error", ""))
#       return "OK: " + String(ep_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Epilogue = @'
# addons/mandelkrafter/ai/tools/epilogue.gd - classe Epilogue - Kit 500 epiloguekit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# epilogue : bilan par volet (livres/total), verdict, lecons, plafonds.
class_name Epilogue
extends RefCounted

const MARQUEUR: String = "epiloguekit-v1-2"

const VOLETS: Array = ["volet1", "volet2", "volet3", "volet4", "volet5"]

var chemin_fichier: String = "user://ia/epiloguekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var bilans: Dictionary = {}
var lecons: Array = []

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

func _t_epilogue_build(args: Dictionary) -> Dictionary:
	## declare le bilan d un volet : volet, livres (nb), total (nb) ; ou une lecon.
	var volet: String = str(args.get("volet", ""))
	if volet != "":
		if not VOLETS.has(volet):
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "volet inconnu (volet1..volet5)"}
		bilans[volet] = {"livres": int(args.get("livres", 0)), "total": int(args.get("total", 100))}
		_sauver()
		var b: Dictionary = bilans[volet]
		var complet: bool = int(b["livres"]) >= int(b["total"])
		return {"ok": true, "resultat": volet + " : " + str(b["livres"]) + "/" + str(b["total"]) + (" COMPLETE" if complet else " EN COURS"), "error": ""}
	var lecon: String = str(args.get("lecon", ""))
	if lecon != "":
		if lecons.size() >= 64:
			return {"ok": false, "resultat": "", "error": "plafond de lecons atteint"}
		lecons.append(lecon)
		_sauver()
		return {"ok": true, "resultat": "lecon enregistree : " + lecon, "error": ""}
	stats["refus"] = int(stats["refus"]) + 1
	return {"ok": false, "resultat": "", "error": "volet ou lecon requis"}

const ACTIONS: Array = ["epilogue_build", "epilogue_export", "epilogue_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"epilogue_build": "_t_epilogue_build", "epilogue_export": "_t_epilogue_export", "epilogue_import": "_t_epilogue_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "epiloguekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	bilans.clear()
	lecons.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Epilogue v1-2 - bilan des cinq volets")
	for v: String in VOLETS:
		if bilans.has(v):
			var b: Dictionary = bilans[v]
			lignes.append(v + " : " + str(b["livres"]) + "/" + str(b["total"]))
		else:
			lignes.append(v + " : non declare")
	lignes.append("lecons : " + str(lecons.size()))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_epilogue_build({"volet": "volet5", "livres": 100, "total": 100})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("COMPLETE"):
		echecs += 1
		notes.append("volet complet attendu")
	var r2: Dictionary = _t_epilogue_build({"volet": "volet9", "livres": 1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("volet inconnu accepte")
	var r3: Dictionary = _t_epilogue_build({"lecon": "plafonds partout"})
	if not bool(r3.get("ok", false)) or lecons.size() != 1:
		echecs += 1
		notes.append("lecon attendue")
	var rex: Dictionary = _t_epilogue_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Epilogue = Epilogue.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "bilans": bilans, "lecons": lecons, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("bilans") and typeof(d["bilans"]) == TYPE_DICTIONARY:
		bilans = d["bilans"]
	if d.has("lecons") and typeof(d["lecons"]) == TYPE_ARRAY:
		lecons = d["lecons"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_epilogue_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_epilogue_import(args: Dictionary) -> Dictionary:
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

$EpilogueTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_bilan_volet(): echecs += 1
	if not test_volet_en_cours(): echecs += 1
	if not test_volet_inconnu(): echecs += 1
	if not test_lecon(): echecs += 1
	if not test_sans_argument(): echecs += 1
	if not test_rapport_final(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[EPILOGUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[EPILOGUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_epiloguekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Epilogue:
	return Epilogue.new("user://t_epiloguekit/etat.json", Callable())

func test_bilan_volet() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "volet": "volet1", "livres": 100, "total": 100})
	if not str(r.get("resultat", "")).contains("volet1 : 100/100 COMPLETE"):
		return false
	return true

func test_volet_en_cours() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "volet": "volet2", "livres": 50, "total": 100})
	if not str(r.get("resultat", "")).contains("EN COURS"):
		return false
	return true

func test_volet_inconnu() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "volet": "volet9", "livres": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_lecon() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "lecon": "l"})
	if not str(r.get("resultat", "")).contains("lecon enregistree"):
		return false
	return true

func test_sans_argument() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport_final() -> bool:
	var k: Epilogue = _k()
	for v: String in ["volet1", "volet2", "volet3", "volet4", "volet5"]:
		k.run({"action": "epilogue_build", "volet": v, "livres": 100, "total": 100})
	var texte: String = k.rapport()
	if not texte.contains("bilan des cinq volets") or not texte.contains("volet5 : 100/100"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_epiloguekit/persist.json"
	var k1: Epilogue = Epilogue.new(chemin_etat, Callable())
	k1.run({"action": "epilogue_build", "volet": "volet1", "livres": 100, "total": 100})
	var k2: Epilogue = Epilogue.new(chemin_etat, Callable())
	if not k2.bilans.has("volet1"):
		return false
	return true

func test_self_test() -> bool:
	var k: Epilogue = Epilogue.new("user://t_epiloguekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Epilogue = Epilogue.new("user://t_epiloguekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "epilogue_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Epilogue = Epilogue.new("user://t_epiloguekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "epilogue_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "epilogue_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Epilogue = Epilogue.new("user://t_epiloguekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "epilogue_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "epilogue_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/epilogue.gd" $Epilogue
Write-FileUtf8 "tests/epiloguekit_test.gd" $EpilogueTest

$AllScripts = @($Epilogue, $EpilogueTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EPILOGUEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[EPILOGUEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[EPILOGUEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[EPILOGUEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[EPILOGUEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[EPILOGUEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EPILOGUEKIT] v1-2 termine : module + test + verification OK - 10 tests"
