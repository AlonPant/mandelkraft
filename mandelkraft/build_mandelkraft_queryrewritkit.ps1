# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe queryrewritkit
# Module cible : addons/mandelkrafter/ai/tools/query_rewrit.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_queryrewritkit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 429/500 queryrewritkit : QueryRewrit (IA V5 - AMELIORATION CONTINUE LOCALE)
# reecriture de requetes : reformulations declarees (expansion, simplification, correction), adoption mesuree, stats par type, plafonds.
# TOOLs : queryrewrit_rewrite, queryrewrit_stats, queryrewrit_export, queryrewrit_import, aide, reset, version (7 TOOL(s))
# (v1-2) queryrewrit_export / queryrewrit_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : queryparsekit, typocorrectkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "queryrewrit_stats":
#       var qr_path: String = "res://addons/mandelkrafter/ai/tools/query_rewrit.gd"
#       if not ResourceLoader.exists(qr_path):
#           return "ERROR: module queryrewritkit absent (executez build_mandelkraft_queryrewritkit.ps1)."
#       var qr_inst: RefCounted = load(qr_path).new()
#       var qr_res: Dictionary = qr_inst.call("run", args)
#       if not bool(qr_res.get("ok", false)):
#           return "ERROR: " + String(qr_res.get("error", ""))
#       return "OK: " + String(qr_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$QueryRewrit = @'
# addons/mandelkrafter/ai/tools/query_rewrit.gd - classe QueryRewrit - Kit 429 queryrewritkit - lot 43 - IA V5 - v1-2
# reformulations declarees : expansion, simplification, correction ; adoption mesuree par type.
class_name QueryRewrit
extends RefCounted

const MARQUEUR: String = "queryrewritkit-v1-2"

const PLAFOND_REFORMULATIONS: int = 16

var chemin_fichier: String = "user://ia/queryrewritkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var reformulations: Dictionary = {"expansion": true, "simplification": true, "correction": true}
var stats_adoption: Dictionary = {}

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

func _t_queryrewrit_rewrite(args: Dictionary) -> Dictionary:
	## reecrit une requete selon une reformulation declaree et compte l adoption.
	var requete: String = str(args.get("requete", "")).strip_edges()
	var type: String = str(args.get("type", "")).strip_edges()
	var adopte: bool = bool(args.get("adopte", false))
	if requete == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "requete manquante"}
	if not reformulations.has(type):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "reformulation inconnue : " + type + " (declarees : " + ", ".join(reformulations.keys()) + ")"}
	var reecrite: String = requete
	if type == "expansion":
		reecrite = requete + " details exemples"
	elif type == "simplification":
		var mots: PackedStringArray = requete.split(" ")
		if mots.size() > 3:
			reecrite = " ".join(mots.slice(0, 3))
	else:
		var parties: PackedStringArray = requete.split(" ")
		var propres: PackedStringArray = PackedStringArray()
		for m: String in parties:
			if m != "":
				propres.append(m)
		reecrite = " ".join(propres)
	if stats_adoption.size() < PLAFOND_REFORMULATIONS or stats_adoption.has(type):
		var s: Dictionary = stats_adoption.get(type, {"proposes": 0, "adoptes": 0}) as Dictionary
		if s == null:
			s = {"proposes": 0, "adoptes": 0}
		s["proposes"] = int(s.get("proposes", 0)) + 1
		if adopte:
			s["adoptes"] = int(s.get("adoptes", 0)) + 1
		stats_adoption[type] = s
		_sauver()
	return {"ok": true, "resultat": reecrite, "error": "", "reecrite": reecrite}

func _t_queryrewrit_stats(args: Dictionary) -> Dictionary:
	## taux d adoption par type de reformulation.
	if stats_adoption.is_empty():
		return {"ok": true, "resultat": "aucune reecriture mesuree", "error": ""}
	var lignes: Array = []
	var cles: Array = stats_adoption.keys()
	cles.sort()
	for c: String in cles:
		var s: Dictionary = stats_adoption[c] as Dictionary
		var proposes: int = int(s.get("proposes", 0))
		var adoptes: int = int(s.get("adoptes", 0))
		var taux: float = 0.0
		if proposes > 0:
			taux = float(adoptes) / float(proposes) * 100.0
		lignes.append(c + " : " + str(adoptes) + "/" + str(proposes) + " (" + str(snappedf(taux, 0.1)) + " pourcent)")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["queryrewrit_rewrite", "queryrewrit_stats", "queryrewrit_export", "queryrewrit_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"queryrewrit_rewrite": "_t_queryrewrit_rewrite", "queryrewrit_stats": "_t_queryrewrit_stats", "queryrewrit_export": "_t_queryrewrit_export", "queryrewrit_import": "_t_queryrewrit_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "queryrewritkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	stats_adoption.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("QueryRewrit v1-2")
	lignes.append("reformulations declarees : " + ", ".join(reformulations.keys()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_queryrewrit_rewrite({"requete": "bug rendu", "type": "expansion"})
	if not bool(r1.get("ok", false)) or not str(r1.get("reecrite", "")).contains("details"):
		echecs += 1
		notes.append("expansion attendue")
	var r2: Dictionary = _t_queryrewrit_rewrite({"requete": "x", "type": "magie"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("type inconnu accepte")
	var r3: Dictionary = _t_queryrewrit_stats({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("stats en echec")
	var rex: Dictionary = _t_queryrewrit_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: QueryRewrit = QueryRewrit.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "reformulations": reformulations, "stats_adoption": stats_adoption, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("reformulations") and typeof(d["reformulations"]) == TYPE_DICTIONARY:
		reformulations = d["reformulations"]
	if d.has("stats_adoption") and typeof(d["stats_adoption"]) == TYPE_DICTIONARY:
		stats_adoption = d["stats_adoption"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_queryrewrit_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_queryrewrit_import(args: Dictionary) -> Dictionary:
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

$QueryRewritTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_expansion(): echecs += 1
	if not test_simplification(): echecs += 1
	if not test_correction(): echecs += 1
	if not test_type_inconnu(): echecs += 1
	if not test_requete_manquante(): echecs += 1
	if not test_adoption_mesuree(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[QUERYREWRITKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[QUERYREWRITKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_queryrewritkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> QueryRewrit:
	return QueryRewrit.new("user://t_queryrewritkit/etat.json", Callable())

func test_expansion() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "bug rendu", "type": "expansion"})
	if str(r.get("reecrite", "")) != "bug rendu details exemples":
		return false
	return true

func test_simplification() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "mot1 mot2 mot3 mot4 mot5", "type": "simplification"})
	if str(r.get("reecrite", "")) != "mot1 mot2 mot3":
		return false
	return true

func test_correction() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "bug   rendu  ici", "type": "correction"})
	if str(r.get("reecrite", "")) != "bug rendu ici":
		return false
	return true

func test_type_inconnu() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "x", "type": "magie"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_requete_manquante() -> bool:
	var k: QueryRewrit = _k()
	var r: Dictionary = k.run({"action": "queryrewrit_rewrite", "requete": "", "type": "expansion"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_adoption_mesuree() -> bool:
	var k: QueryRewrit = _k()
	k.run({"action": "queryrewrit_rewrite", "requete": "a", "type": "expansion", "adopte": true})
	k.run({"action": "queryrewrit_rewrite", "requete": "b", "type": "expansion", "adopte": false})
	var r: Dictionary = k.run({"action": "queryrewrit_stats"})
	if not str(r.get("resultat", "")).contains("expansion : 1/2 (50 pourcent)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_queryrewritkit/persist.json"
	var k1: QueryRewrit = QueryRewrit.new(chemin_etat, Callable())
	k1.run({"action": "queryrewrit_rewrite", "requete": "a", "type": "expansion", "adopte": true})
	var k2: QueryRewrit = QueryRewrit.new(chemin_etat, Callable())
	if not k2.stats_adoption.has("expansion"):
		return false
	return true

func test_self_test() -> bool:
	var k: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "queryrewrit_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "queryrewrit_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "queryrewrit_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: QueryRewrit = QueryRewrit.new("user://t_queryrewritkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "queryrewrit_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "queryrewrit_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/query_rewrit.gd" $QueryRewrit
Write-FileUtf8 "tests/queryrewritkit_test.gd" $QueryRewritTest

$AllScripts = @($QueryRewrit, $QueryRewritTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[QUERYREWRITKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[QUERYREWRITKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[QUERYREWRITKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[QUERYREWRITKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[QUERYREWRITKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[QUERYREWRITKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[QUERYREWRITKIT] v1-2 termine : module + test + verification OK - 10 tests"
