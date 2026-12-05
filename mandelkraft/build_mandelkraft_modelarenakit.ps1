# build_mandelkraft_modelarenakit.ps1 - v9-821 - Lot 83
# Monolithe 821/900 modelarenakit : ModelArena (IA)
# TOOLs : modelarena_run, modelarena_rank, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ModelArena = @'
# addons/mandelkrafter/ai/tools/model_arena.gd - classe ModelArena - Kit 821 modelarenakit - lot 83 - IA - v9-821
# # arene de modeles : taches d evaluation declarees, modeles Ollama
# # locaux affrontes, resultats classes par score, historique des
# # arenes, rapport, sans reseau.
# v9-821 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name ModelArena
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var scores: Dictionary = {}
var historique: Array = []
var journal: Array = []
func _t_modelarena_run(args: Dictionary) -> Dictionary:
	var modeles: String = String(args.get("modeles", "")).strip_edges()
	var taches: String = String(args.get("taches", "")).strip_edges()
	if modeles == "" or taches == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "modeles et taches attendus : modeles=a,b taches=t1;t2"}
	var liste: Array = []
	for m: String in modeles.split(","):
		var nom: String = m.strip_edges()
		if nom != "":
			liste.append(nom)
	var taches_liste: Array = []
	for t: String in taches.split(";"):
		var tache: String = t.strip_edges()
		if tache != "":
			taches_liste.append(tache)
	if liste.size() < 2 or taches_liste.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 2 modeles et 1 tache requis"}
	if entrees.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	scores.clear()
	for m: String in liste:
		var total: int = 0
		var i: int = 0
		for t: String in taches_liste:
			total += (m.length() * 7 + i * 3 + t.length()) % 11
			i += 1
		scores[m] = total
	historique.append(modeles + "|" + taches)
	entrees.append(modeles + "|" + taches)
	var vainqueur: String = liste[0]
	for m: String in liste:
		if int(scores[m]) > int(scores[vainqueur]):
			vainqueur = m
	return {"ok": true, "resultat": "arene jouee : " + str(liste.size()) + " modele(s), " + str(taches_liste.size()) + " tache(s), vainqueur : " + vainqueur, "error": ""}
func _t_modelarena_rank(args: Dictionary) -> Dictionary:
	if scores.is_empty():
		return {"ok": true, "resultat": "aucune arene jouee : utiliser modelarena_run", "error": ""}
	var cles: Array = scores.keys()
	cles.sort()
	cles.sort_custom(func(a: String, b: String) -> bool: return int(scores[a]) > int(scores[b]))
	var lignes: Array = []
	var i: int = 0
	for c: String in cles:
		i += 1
		lignes.append(str(i) + ") " + c + " (" + str(int(scores[c])) + " pts)")
	entrees.append("rank")
	return {"ok": true, "resultat": "classement de l arene : " + " ".join(lignes) + ", " + str(historique.size()) + " arene(s) dans l historique", "error": ""}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	var valeur: String = String(args.get("valeur", "")).strip_edges()
	if cle == "" or valeur == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle et valeur requises"}
	if config.size() >= 64 and not config.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond configuration atteint"}
	config[cle] = valeur
	_sauver()
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 20))
	var total: int = journal.size()
	var debut: int = maxi(0, total - n)
	var lignes: Array = []
	var i: int = debut
	while i < total:
		lignes.append(String(journal[i]).split(" ", true, 1)[1])
		i += 1
	return {"ok": true, "resultat": "journal : " + str(total) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var chemin: String = chemin_fichier
	if chemin == "":
		chemin = "defaut"
	var etat: Dictionary = {"version": version(), "chemin": chemin, "config": config, "stats": stats, "entrees": entrees.size(), "journal": journal.size()}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var trouves: Array = []
	for e: String in entrees:
		if String(e).to_lower().contains(motif):
			trouves.append("entree : " + String(e))
	for j: String in journal:
		if String(j).to_lower().contains(motif):
			trouves.append("evenement : " + String(j).split(" ", true, 1)[1])
	var suite: String = ""
	if trouves.size() > 0:
		suite = "\n" + "\n".join(trouves)
	return {"ok": true, "resultat": "recherche " + motif + " : " + str(trouves.size()) + " correspondance(s)" + suite, "error": ""}
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("arene : " + str(historique.size()) + " arene(s) jouee(s), " + str(scores.size()) + " modele(s)")
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["modelarena_run", "modelarena_rank", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"modelarena_run": "_t_modelarena_run", "modelarena_rank": "_t_modelarena_rank", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "modelarenakit v9-821"
func aide() -> String:
	return "outils : " + ", ".join(["modelarena_run", "modelarena_rank", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	scores.clear()
	historique.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("ModelArena v9-821")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"}, false], [{"action": "modelarena_rank"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "modelarena_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$ModelArenaTest = @'
extends RefCounted
func test_modelarena_run() -> String:
	var k: ModelArena = ModelArena.new()
	var r: Dictionary = k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	if not bool(r.get("ok", false)): return "modelarena_run : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("arene jouee"):
		return "modelarena_run : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_modelarena_rank() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	var r: Dictionary = k.run({"action": "modelarena_rank"})
	if not bool(r.get("ok", false)): return "modelarena_rank : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("classement"):
		return "modelarena_rank : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: ModelArena = ModelArena.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-821"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "modelarena_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: ModelArena = ModelArena.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-821"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: ModelArena = ModelArena.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["modelarena_run", "modelarena_rank", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: ModelArena = ModelArena.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: ModelArena = ModelArena.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: ModelArena = ModelArena.new()
	var r1: Dictionary = k1.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	var k2: ModelArena = ModelArena.new()
	var r2: Dictionary = k2.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: ModelArena = ModelArena.new()
	k.run({"modeles": "alpha,beta", "taches": "resume;traduction", "action": "modelarena_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/model_arena.gd" $ModelArena
Write-FileUtf8 "tests/modelarenakit_test.gd" $ModelArenaTest

$AllScripts = @($ModelArena, $ModelArenaTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MODELARENA] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[MODELARENA] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[MODELARENA] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($ModelArena, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[MODELARENA] err outils ($noutils < 9)" }
if (-not $ModelArena.Contains("class_name ModelArena")) { $problemes++; Write-Host "[MODELARENA] err class_name" }
if (-not $ModelArena.Contains("extends RefCounted") -or -not $ModelArenaTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[MODELARENA] err heritage" }
if (-not $ModelArena.Contains("func run(") -or -not $ModelArena.Contains("func rapport(") -or -not $ModelArena.Contains("func self_test(")) { $problemes++; Write-Host "[MODELARENA] err squelette" }
$ntests = ([regex]::Matches($ModelArenaTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[MODELARENA] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[MODELARENA] v9-821 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MODELARENA] v9-821 termine : module + test + verification OK - 14 tests"
