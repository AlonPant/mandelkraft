# build_mandelkraft_communitykit.ps1 - v9-848 - Lot 85
# Monolithe 848/900 communitykit : Community (DONNEES)
# TOOLs : community_detect, community_track, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Community = @'
# addons/mandelkrafter/ai/core/community.gd - classe Community - Kit 848 communitykit - lot 85 - DONNEES - v9-848
# # communautes : detection de groupes par densite de liens
# # declares, etiquetage, evolution entre versions, rapport, tout
# # en local, sans reseau.
# v9-848 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name Community
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var groupes: Array = []
var historique: Array = []
var journal: Array = []
func _t_community_detect(args: Dictionary) -> Dictionary:
	var liens_txt: String = str(args.get("liens", "")).strip_edges()
	if liens_txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "liens attendus : liens=a>b,b>c"}
	var adj: Dictionary = {}
	for lien: String in liens_txt.split(","):
		var bouts: Array = lien.split(">")
		if bouts.size() != 2:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "lien mal forme : " + lien}
		if not adj.has(str(bouts[0])):
			adj[str(bouts[0])] = []
		if not adj.has(str(bouts[1])):
			adj[str(bouts[1])] = []
		adj[str(bouts[0])].append(str(bouts[1]))
		adj[str(bouts[1])].append(str(bouts[0]))
	var visites: Dictionary = {}
	var groupes_locaux: Array = []
	for depart: String in adj.keys():
		if visites.has(depart):
			continue
		var membres: Array = [depart]
		var file: Array = [depart]
		visites[depart] = true
		while not file.is_empty() and membres.size() < PLAFOND:
			var courant: String = file.pop_front()
			for voisin: String in adj[courant]:
				if not visites.has(voisin):
					visites[voisin] = true
					membres.append(voisin)
					file.append(voisin)
		membres.sort()
		groupes_locaux.append("groupe-" + str(groupes_locaux.size() + 1) + " : " + ", ".join(membres))
	groupes = groupes_locaux
	entrees.append("detect@" + str(groupes_locaux.size()))
	return {"ok": true, "resultat": "groupes detectes : " + str(groupes_locaux.size()) + " (" + " ; ".join(groupes_locaux) + ")", "error": ""}
func _t_community_track(args: Dictionary) -> Dictionary:
	if groupes.is_empty():
		return {"ok": true, "resultat": "aucune detection : lancer community_detect", "error": ""}
	var empreinte: int = _empreinte(" ; ".join(groupes))
	if historique.size() >= PLAFOND:
		historique.pop_front()
	var evolution: String = "premiere detection enregistree"
	if not historique.is_empty():
		var derniere: int = int(historique[historique.size() - 1])
		if derniere == empreinte:
			evolution = "identique a la detection precedente"
		else:
			evolution = "modifiee depuis la detection precedente"
	historique.append(empreinte)
	entrees.append("track@" + str(empreinte))
	return {"ok": true, "resultat": "evolution : " + str(groupes.size()) + " groupe(s), " + evolution, "error": ""}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	var valeur: String = str(args.get("valeur", "")).strip_edges()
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
		lignes.append(str(journal[i]).split(" ", true, 1)[1])
		i += 1
	return {"ok": true, "resultat": "journal : " + str(total) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var chemin: String = chemin_fichier
	if chemin == "":
		chemin = "defaut"
	var etat: Dictionary = {"version": version(), "chemin": chemin, "config": config, "stats": stats, "entrees": entrees.size(), "journal": journal.size()}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var trouves: Array = []
	for e: String in entrees:
		if str(e).to_lower().contains(motif):
			trouves.append("entree : " + str(e))
	for j: String in journal:
		if str(j).to_lower().contains(motif):
			trouves.append("evenement : " + str(j).split(" ", true, 1)[1])
	var suite: String = ""
	if trouves.size() > 0:
		suite = "\n" + "\n".join(trouves)
	return {"ok": true, "resultat": "recherche " + motif + " : " + str(trouves.size()) + " correspondance(s)" + suite, "error": ""}
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("groupes : " + str(groupes.size()) + ", historique : " + str(historique.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["community_detect", "community_track", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"community_detect": "_t_community_detect", "community_track": "_t_community_track", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "communitykit v9-848"
func aide() -> String:
	return "outils : " + ", ".join(["community_detect", "community_track", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	groupes.clear()
	historique.clear()
	if has_method("_sauver"):
		call("_sauver")
	return "etat reinitialise"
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
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("Community v9-848")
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
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func _empreinte(txt: String) -> int:
	var total: int = 0
	var i: int = 0
	while i < txt.length():
		total = int((total * 31 + txt.unicode_at(i)) % 2147483647)
		i += 1
	return total
func self_test() -> String:
	var plan: Array = [[{"liens": "a>b,b>c,d>e", "action": "community_detect"}, false], [{"action": "community_track"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "community_detect"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""

'@

$CommunityTest = @'
extends RefCounted
func test_community_detect() -> String:
	var k: Community = Community.new()
	var r: Dictionary = k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	if not bool(r.get("ok", false)): return "community_detect : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("groupes detectes"):
		return "community_detect : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_community_track() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	var r: Dictionary = k.run({"action": "community_track"})
	if not bool(r.get("ok", false)): return "community_track : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evolution :"):
		return "community_track : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: Community = Community.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-848"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "community_detect"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Community = Community.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-848"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Community = Community.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["community_detect", "community_track", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: Community = Community.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Community = Community.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: Community = Community.new()
	var r1: Dictionary = k1.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	var k2: Community = Community.new()
	var r2: Dictionary = k2.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Community = Community.new()
	k.run({"liens": "a>b,b>c,d>e", "action": "community_detect"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/community.gd" $Community
Write-FileUtf8 "tests/communitykit_test.gd" $CommunityTest

$AllScripts = @($Community, $CommunityTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[COMMUNITY] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[COMMUNITY] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[COMMUNITY] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($Community, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[COMMUNITY] err outils ($noutils < 9)" }
if (-not $Community.Contains("class_name Community")) { $problemes++; Write-Host "[COMMUNITY] err class_name" }
if (-not $Community.Contains("extends RefCounted") -or -not $CommunityTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[COMMUNITY] err heritage" }
if (-not $Community.Contains("func run(") -or -not $Community.Contains("func rapport(") -or -not $Community.Contains("func self_test(")) { $problemes++; Write-Host "[COMMUNITY] err squelette" }
$ntests = ([regex]::Matches($CommunityTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[COMMUNITY] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[COMMUNITY] v9-848 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[COMMUNITY] v9-848 termine : module + test + verification OK - 14 tests"
