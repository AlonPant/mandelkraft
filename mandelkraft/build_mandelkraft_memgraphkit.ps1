# ========================================
# Mandelkraft - volet 8 - kit 704/800 - lot 1
# build_mandelkraft_memgraphkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : MemGraph - fichier : addons/mandelkrafter/ai/core/mem_graph.gd
# ========================================
param(
	[switch]$Forcer,
	[switch]$Liste,
	[switch]$Purge,
	[switch]$Verifie,
	[string]$Repertoire = 'mandelkraft'
)
$ErrorActionPreference = 'Stop'
$RacineSocleV6 = $PSScriptRoot
Set-Location -LiteralPath $RacineSocleV6
[System.IO.Directory]::SetCurrentDirectory($RacineSocleV6)
$NomMono = 'build_mandelkraft_memgraphkit'
$NomFichierGD = 'mem_graph.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('mem_graph.md')
$CheminLogs = Join-Path $Repertoire 'logs'
$CheminJournal = Join-Path $CheminLogs ($NomMono + '.log')
$CheminManifeste = Join-Path $CheminLogs ('manifest_' + $NomMono + '.txt')
if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Error 'preflight : PowerShell 5 ou superieur requis'; exit 1 }
if ([string]::IsNullOrWhiteSpace($Repertoire) -or $Repertoire.Contains('..')) { Write-Error 'preflight : repertoire invalide'; exit 1 }
function Write-Log {
	param([string]$Message)
	$Horodatage = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
	Add-Content -Path $CheminJournal -Value ('[' + $Horodatage + '] ' + $Message) -Encoding UTF8
	$Journal = Get-Content -LiteralPath $CheminJournal -ErrorAction SilentlyContinue
	if ($Journal.Count -gt 500) { $Journal | Select-Object -Last 200 | Set-Content -LiteralPath $CheminJournal -Encoding UTF8 }
}
foreach ($D in @($CheminGD, $CheminLogs, (Join-Path $Repertoire 'docs'))) { New-Item -ItemType Directory -Path $D -Force | Out-Null }
$Chrono = [System.Diagnostics.Stopwatch]::StartNew()
$FichiersEcrits = 0
if ($Liste) {
	Write-Host ('version socle : 6.0')
	Write-Host ('fichier gd : ' + $NomFichierGD)
	Write-Host ('outils : memgraph_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[MEMGRAPHKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[MEMGRAPHKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[MEMGRAPHKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name MemGraph
extends RefCounted
# Mandelkraft v6.0 - kit 704/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const NOEUDS_MAX: int = 64
const LIENS_MAX: int = 256
const PROFONDEUR_MAX: int = 4
const POIDS_MAX: int = 5
const GENRES: Array = ["cause", "suite", "contraire"]
const CHEMIN_ETAT: String = "user://mandelkraft/mem_graph_etat.json"
const OUTILS: Array = [{"nom": "memgraph_ops", "genre": "process"}]
var _noeuds: Dictionary = {}
var _liens: Array = []
var _meilleur_chemin: Array = []
var _meilleur_score: int = -1
func ajoute(cle: String) -> bool:
	if cle.is_empty(): return false
	if _noeuds.size() >= NOEUDS_MAX: return false
	if _noeuds.has(cle): return false
	_noeuds[cle] = true
	emit_signal("change", "ajoute", cle)
	return true
func lie(a: String, b: String, genre: String, poids: int = 1) -> bool:
	if not _noeuds.has(a) or not _noeuds.has(b) or a == b: return false
	if not GENRES.has(genre): return false
	if poids < 1 or poids > POIDS_MAX: return false
	if _liens.size() >= LIENS_MAX: return false
	for l in _liens:
		if String(l["de"]) == a and String(l["vers"]) == b and String(l["genre"]) == genre: return false
	_liens.append({"de": a, "vers": b, "genre": genre, "poids": poids})
	emit_signal("change", "lie", a + ">" + b)
	return true
func delie(a: String, b: String, genre: String) -> bool:
	for i in range(_liens.size()):
		var l: Dictionary = _liens[i]
		if String(l["de"]) == a and String(l["vers"]) == b and String(l["genre"]) == genre:
			_liens.remove_at(i)
			emit_signal("change", "delie", a + ">" + b)
			return true
	return false
func voisins(cle: String) -> Array:
	var resultats: Array = []
	if not _noeuds.has(cle): return resultats
	for l in _liens:
		if String(l["de"]) == cle: resultats.append({"noeud": String(l["vers"]), "genre": String(l["genre"]), "poids": int(l["poids"])})
	return resultats
func traversee(depart: String, profondeur: int) -> Array:
	var visites: Array = []
	if profondeur < 1 or profondeur > PROFONDEUR_MAX or not _noeuds.has(depart): return visites
	var file: Array = [{"noeud": depart, "prof": 0}]
	visites.append(depart)
	while not file.is_empty():
		var courant: Dictionary = file.pop_front()
		if int(courant["prof"]) >= profondeur: continue
		for l in _liens:
			if String(l["de"]) == String(courant["noeud"]):
				var suivant: String = String(l["vers"])
				if not visites.has(suivant):
					visites.append(suivant)
					file.append({"noeud": suivant, "prof": int(courant["prof"]) + 1})
	return visites
func _dfs(courant: String, arrivee: String, chemin: Array, score: int, profondeur: int) -> void:
	if courant == arrivee:
		if score > _meilleur_score:
			_meilleur_score = score
			_meilleur_chemin = chemin.duplicate()
		return
	if profondeur >= PROFONDEUR_MAX: return
	for l in _liens:
		if String(l["de"]) == courant and not chemin.has(String(l["vers"])):
			chemin.append(String(l["vers"]))
			_dfs(String(l["vers"]), arrivee, chemin, score + int(l["poids"]), profondeur + 1)
			chemin.pop_back()
func chemin_fort(depart: String, arrivee: String) -> Array:
	_meilleur_chemin = []
	_meilleur_score = -1
	if not _noeuds.has(depart) or not _noeuds.has(arrivee): return _meilleur_chemin
	_dfs(depart, arrivee, [depart], 0, 0)
	return _meilleur_chemin
func rapport() -> Dictionary:
	var poids_total: int = 0
	for l in _liens: poids_total = poids_total + int(l["poids"])
	return {"noeuds": _noeuds.size(), "liens": _liens.size(), "plafond_noeuds": NOEUDS_MAX, "plafond_liens": LIENS_MAX, "poids_total": poids_total}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "noeuds": _noeuds.keys(), "liens": _liens}
	var fichier = FileAccess.open(chemin_tmp, FileAccess.WRITE)
	if fichier == null: return false
	fichier.store_string(JSON.stringify(donnees))
	fichier.close()
	DirAccess.remove_absolute(CHEMIN_ETAT)
	var erreur = DirAccess.rename_absolute(chemin_tmp, CHEMIN_ETAT)
	return erreur == OK
func charge_etat() -> int:
	var fichier = FileAccess.open(CHEMIN_ETAT, FileAccess.READ)
	if fichier == null: return 0
	var texte_etat: String = fichier.get_as_text()
	fichier.close()
	var donnees = JSON.parse_string(texte_etat)
	if not (donnees is Dictionary) or not donnees.has("noeuds") or not donnees.has("liens"): return 0
	var noeuds_etat: Array = donnees["noeuds"]
	var liens_etat: Array = donnees["liens"]
	if noeuds_etat.size() > NOEUDS_MAX or liens_etat.size() > LIENS_MAX: return 0
	_noeuds = {}
	for n in noeuds_etat:
		_noeuds[String(n)] = true
	_liens = liens_etat
	return _noeuds.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memgraph_ops", "genre": "process", "usage": "outil memgraph_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["ajoute", "lie", "delie", "voisins", "traversee", "chemin_fort", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memgraph_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "lie":
		var fait: bool = lie(String(args.get("de", "")), String(args.get("vers", "")), String(args.get("genre", "")), int(args.get("poids", 1)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "traversee":
		var visites: Array = traversee(String(args.get("depart", "")), int(args.get("profondeur", 1)))
		return {"ok": true, "resultat": visites, "error": ""}
	if action == "chemin_fort":
		var chemin: Array = chemin_fort(String(args.get("depart", "")), String(args.get("arrivee", "")))
		return {"ok": not chemin.is_empty(), "resultat": chemin, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "ajoute": return ajoute(String(args.get("cle", "")))
	if action == "lie": return lie(String(args.get("de", "")), String(args.get("vers", "")), String(args.get("genre", "")), int(args.get("poids", 1)))
	if action == "delie": return delie(String(args.get("de", "")), String(args.get("vers", "")), String(args.get("genre", "")))
	if action == "voisins": return voisins(String(args.get("cle", "")))
	if action == "traversee": return traversee(String(args.get("depart", "")), int(args.get("profondeur", 1)))
	if action == "chemin_fort": return chemin_fort(String(args.get("depart", "")), String(args.get("arrivee", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memgraph_ops":
			return memgraph_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_noeuds", "test_liens", "test_traversee", "test_chemin_fort", "test_plafonds", "test_rapport", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_noeuds() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.ajoute("a") and frache.ajoute("b") and not frache.ajoute("") and not frache.ajoute("a")
	ok = ok and not frache.ajoute("a")
	return ok and int(frache.rapport()["noeuds"]) == 2 and not frache.delie("a", "b", "cause")
func test_liens() -> bool:
	var frache = get_script().new()
	frache.ajoute("a")
	frache.ajoute("b")
	frache.ajoute("c")
	var ok: bool = frache.lie("a", "b", "cause", 2) and not frache.lie("a", "a", "cause") and not frache.lie("a", "c", "mauvais") and not frache.lie("a", "c", "cause", 0) and not frache.lie("a", "c", "cause", POIDS_MAX + 1)
	ok = ok and not frache.lie("a", "b", "cause", 2) and frache.voisins("a").size() == 1 and String(frache.voisins("a")[0]["noeud"]) == "b" and int(frache.voisins("a")[0]["poids"]) == 2
	ok = ok and frache.delie("a", "b", "cause") and not frache.delie("a", "b", "cause") and frache.voisins("a").is_empty()
	return ok and frache.lie("a", "b", "cause") and frache.lie("b", "c", "suite") and frache.voisins("absent").is_empty()
func test_traversee() -> bool:
	var frache = get_script().new()
	for c in ["a", "b", "c", "d"]: frache.ajoute(c)
	frache.lie("a", "b", "cause")
	frache.lie("b", "c", "suite")
	frache.lie("c", "d", "cause")
	var ok: bool = frache.traversee("a", 1).size() == 2 and frache.traversee("a", 2).size() == 3 and frache.traversee("a", 3).size() == 4
	ok = ok and frache.traversee("a", 0).is_empty() and frache.traversee("a", PROFONDEUR_MAX + 1).is_empty() and frache.traversee("absent", 2).is_empty()
	return ok and String(frache.traversee("a", 3)[3]) == "d"
func test_chemin_fort() -> bool:
	var frache = get_script().new()
	for c in ["a", "b", "c"]: frache.ajoute(c)
	frache.lie("a", "b", "cause", 2)
	frache.lie("b", "c", "suite", 2)
	frache.lie("a", "c", "cause", 1)
	var chemin: Array = frache.chemin_fort("a", "c")
	var ok: bool = chemin.size() == 3 and String(chemin[0]) == "a" and String(chemin[1]) == "b" and String(chemin[2]) == "c"
	ok = ok and frache.chemin_fort("a", "absent").is_empty() and frache.chemin_fort("absent", "c").is_empty()
	frache.ajoute("x")
	return ok and frache.chemin_fort("x", "a").is_empty() and frache.chemin_fort("a", "a").size() == 1
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(NOEUDS_MAX): frache.ajoute("n" + str(i))
	var ok: bool = int(frache.rapport()["noeuds"]) == NOEUDS_MAX and not frache.ajoute("trop") and not frache.ajoute("n0")
	var compteur: int = 0
	for i in range(LIENS_MAX):
		if frache.lie("n" + str(i % NOEUDS_MAX), "n" + str((i + 1) % NOEUDS_MAX), "suite"):
			compteur = compteur + 1
	return ok and compteur == LIENS_MAX and not frache.lie("n0", "n5", "cause") and int(frache.rapport()["liens"]) == LIENS_MAX
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.ajoute("a")
	frache.ajoute("b")
	frache.lie("a", "b", "cause", 3)
	var r: Dictionary = frache.rapport()
	return int(r["noeuds"]) == 2 and int(r["liens"]) == 1 and int(r["poids_total"]) == 3 and int(r["plafond_noeuds"]) == NOEUDS_MAX
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.ajoute("a")
	frache.ajoute("b")
	frache.lie("a", "b", "cause", 2)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 2 and not autre.lie("a", "b", "cause", 1) and autre.voisins("a").size() == 1 and int(autre.voisins("a")[0]["poids"]) == 2 and autre.charge_etat() == 2
func test_run() -> bool:
	var frache = get_script().new()
	frache.ajoute("a")
	frache.ajoute("b")
	var r = frache.run("memgraph_ops", {"action": "lie", "de": "a", "vers": "b", "genre": "cause", "poids": 2})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memgraph_ops", {"action": "traversee", "depart": "a", "profondeur": 1})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 2
	var ch = frache.run("memgraph_ops", {"action": "chemin_fort", "depart": "a", "arrivee": "b"})
	ok = ok and (ch is Dictionary) and bool(ch["ok"]) and ch["resultat"].size() == 2
	var mauvais = frache.run("memgraph_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memgraph_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("ajoute") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and int(frache.run("rapport", {})["liens"]) == 1 and frache.run("delie", {"de": "a", "vers": "b", "genre": "cause"}) == true
'@
$DocMd = @'
# MemGraph (memgraphkit) - kit 704/800, volet 8 lot 1, socle v6.0. Resume : graphe d'associations : liens declares entre souvenirs (cause, suite, contraire)
- ajoute/lie/delie avec poids 1-5, voisins, traversee BFS plafonnee (profondeur 4), chemin_fort DFS par poids cumule, rapport
- Tests : self_test (8 points), banc 8 fonctions test_*
'@
$ContenuGD = $ContenuGD.Replace("`r`n", "`n").Replace("`n", "`r`n")
$DocMd = $DocMd.Replace("`r`n", "`n").Replace("`n", "`r`n")
$Encodage = New-Object System.Text.UTF8Encoding($false)
try {
	[System.IO.File]::WriteAllText($CheminCompletGD, $ContenuGD.TrimEnd("`r", "`n") + "`n", $Encodage)
	$FichiersEcrits = $FichiersEcrits + 1
	$__DirE = Split-Path -Parent $CheminDoc; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($DocMd -and -not $DocMd.EndsWith("`n")) { $DocMd = $DocMd + "`n" }; [System.IO.File]::WriteAllText($CheminDoc, $DocMd, $Encodage)
	$FichiersEcrits = $FichiersEcrits + 1
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { throw 'verification v11.00 : fichier manquant' }
	$Taille = (Get-Item -LiteralPath $CheminCompletGD).Length
	$Octets = [System.IO.File]::ReadAllBytes($CheminCompletGD)
	if ($Taille -eq 0 -or $Octets[$Octets.Length - 1] -ne 10) { throw 'verification v11.00 : fichier vide ou sans fin de ligne' }
	$TexteGD = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteGD -match '[^\x00-\x7F]' -or $TexteGD -match ':=' -or $TexteGD -match '(?m)^ ') { throw 'verification v11.00 : ascii, walrus ou indentation' }
	if (-not $TexteGD.Contains('class_name') -or -not $TexteGD.Contains('extends ') -or -not $TexteGD.Contains('signal change') -or -not $TexteGD.Contains('func self_test')) { throw 'verification v11.00 : contenu gd incomplet' }
	if (([regex]::Matches($TexteGD, '\{')).Count -ne ([regex]::Matches($TexteGD, '\}')).Count) { throw 'verification v11.00 : accolades desequilibrees' }
	if ((Get-Item -LiteralPath $CheminDoc).Length -eq 0) { throw 'verification v11.00 : doc vide' }
	$HashGD = (Get-FileHash -LiteralPath $CheminCompletGD -Algorithm SHA256).Hash
	$LignesManifeste = @(
		('date : ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))
		'version : 6.0'
		('outils : memgraph_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[MEMGRAPHKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[MEMGRAPHKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[MEMGRAPHKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
