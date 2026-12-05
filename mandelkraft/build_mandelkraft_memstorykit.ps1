# ========================================
# Mandelkraft - volet 8 - kit 710/800 - lot 1
# build_mandelkraft_memstorykit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : MemStory - fichier : addons/mandelkrafter/ai/tools/mem_story.gd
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
$NomMono = 'build_mandelkraft_memstorykit'
$NomFichierGD = 'mem_story.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/tools'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('mem_story.md')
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
	Write-Host ('outils : memstory_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[MEMSTORYKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[MEMSTORYKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[MEMSTORYKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name MemStory
extends RefCounted
# Mandelkraft v6.0 - kit 710/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const ETAPES_MAX: int = 64
const TITRE_MAX: int = 64
const DETAIL_MAX: int = 256
const GENRES: Array = ["etape", "decision", "resultat"]
const CHEMIN_ETAT: String = "user://mandelkraft/mem_story_etat.json"
const OUTILS: Array = [{"nom": "memstory_ops", "genre": "process"}]
var _etapes: Array = []
func etape(genre: String, titre: String, detail: String, horodatage_ms: int) -> bool:
	if not GENRES.has(genre): return false
	if titre.strip_edges().is_empty() or titre.length() > TITRE_MAX: return false
	if detail.length() > DETAIL_MAX: return false
	if horodatage_ms < 0: return false
	if _etapes.size() >= ETAPES_MAX: return false
	_etapes.append({"genre": genre, "titre": titre.strip_edges(), "detail": detail.strip_edges(), "t": horodatage_ms})
	emit_signal("change", "etape", str(_etapes.size()))
	return true
func recit() -> String:
	var sortie: String = ""
	for i in range(_etapes.size()):
		var e: Dictionary = _etapes[i]
		sortie = sortie + str(i + 1) + ". [" + String(e["genre"]) + "] " + String(e["titre"]) + " : " + String(e["detail"]) + "\n"
	return sortie
func decisions() -> Array:
	var resultats: Array = []
	for e in _etapes:
		if String(e["genre"]) == "decision": resultats.append(String(e["titre"]))
	return resultats
func rapport() -> Dictionary:
	var etapes_n: int = 0
	var decisions_n: int = 0
	var resultats_n: int = 0
	for e in _etapes:
		var genre: String = String(e["genre"])
		if genre == "etape": etapes_n = etapes_n + 1
		elif genre == "decision": decisions_n = decisions_n + 1
		else: resultats_n = resultats_n + 1
	var duree: int = 0
	if _etapes.size() > 1: duree = int(_etapes[_etapes.size() - 1]["t"]) - int(_etapes[0]["t"])
	return {"total": _etapes.size(), "plafond": ETAPES_MAX, "etapes": etapes_n, "decisions": decisions_n, "resultats": resultats_n, "duree_ms": duree}
func export_etat() -> String:
	return JSON.stringify({"version": VERSION, "etapes": _etapes})
func import_etat(texte: String) -> int:
	var d = JSON.parse_string(texte)
	if not (d is Dictionary) or not d.has("etapes"): return -1
	var etapes: Array = d["etapes"]
	if etapes.size() > ETAPES_MAX: return -1
	for e in etapes:
		if not (e is Dictionary) or not GENRES.has(String(e.get("genre", ""))): return -1
	_etapes = etapes
	emit_signal("change", "import", str(_etapes.size()))
	return _etapes.size()
func vide() -> int:
	var n: int = _etapes.size()
	_etapes = []
	emit_signal("change", "vide", str(n))
	return n
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "etapes": _etapes}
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
	if not (donnees is Dictionary) or not donnees.has("etapes"): return 0
	var etat: Array = donnees["etapes"]
	if etat.size() > ETAPES_MAX: return 0
	for e in etat:
		if not (e is Dictionary) or not GENRES.has(String(e.get("genre", ""))): return 0
	_etapes = etat
	return _etapes.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memstory_ops", "genre": "process", "usage": "outil memstory_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["etape", "recit", "decisions", "rapport", "export_etat", "import_etat", "vide", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memstory_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "etape":
		var fait: bool = etape(String(args.get("genre", "")), String(args.get("titre", "")), String(args.get("detail", "")), int(args.get("t", 0)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "recit":
		var texte: String = recit()
		return {"ok": not texte.is_empty(), "resultat": texte, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"recit": recit, "decisions": decisions, "rapport": rapport, "export_etat": export_etat, "vide": vide, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "etape": return etape(String(args.get("genre", "")), String(args.get("titre", "")), String(args.get("detail", "")), int(args.get("t", 0)))
	if action == "import_etat": return import_etat(String(args.get("texte", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memstory_ops":
			return memstory_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_etape", "test_recit", "test_decisions", "test_rapport", "test_import_export", "test_plafonds", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_etape() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.etape("etape", "ouverture", "session demarree", 100) and not frache.etape("mauvais", "x", "y", 0)
	ok = ok and not frache.etape("etape", "", "x", 0) and not frache.etape("etape", "x".repeat(TITRE_MAX + 1), "y", 0) and not frache.etape("etape", "t", "x".repeat(DETAIL_MAX + 1), 0) and not frache.etape("etape", "t", "d", -1)
	ok = ok and frache.etape("decision", "choix moteur", "ollama local", 200) and frache.etape("resultat", "fin", "session close", 300)
	return ok and int(frache.rapport()["total"]) == 3
func test_recit() -> bool:
	var frache = get_script().new()
	var vide_recit: String = frache.recit()
	var ok: bool = vide_recit.is_empty()
	frache.etape("etape", "debut", "lancement", 10)
	frache.etape("decision", "choix", "option b", 20)
	var texte: String = frache.recit()
	ok = ok and texte.begins_with("1. [etape] debut : lancement\n") and texte.contains("2. [decision] choix : option b\n")
	ok = ok and texte.ends_with("\n") and texte.split("\n").size() == 3
	return ok and frache.vide() == 2 and frache.recit().is_empty()
func test_decisions() -> bool:
	var frache = get_script().new()
	frache.etape("etape", "e1", "x", 10)
	frache.etape("decision", "d1", "x", 20)
	frache.etape("decision", "d2", "x", 30)
	frache.etape("resultat", "r1", "x", 40)
	var dec: Array = frache.decisions()
	var ok: bool = dec.size() == 2 and String(dec[0]) == "d1" and String(dec[1]) == "d2"
	return ok and int(frache.rapport()["decisions"]) == 2 and int(frache.rapport()["resultats"]) == 1 and int(frache.rapport()["duree_ms"]) == 30
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.etape("etape", "e", "x", 0)
	var r: Dictionary = frache.rapport()
	var ok: bool = int(r["total"]) == 1 and int(r["plafond"]) == ETAPES_MAX and int(r["etapes"]) == 1 and int(r["decisions"]) == 0 and int(r["duree_ms"]) == 0
	return ok and frache.vide() == 1 and int(frache.rapport()["total"]) == 0
func test_import_export() -> bool:
	var frache = get_script().new()
	frache.etape("etape", "e", "x", 10)
	frache.etape("decision", "d", "y", 20)
	var texte: String = frache.export_etat()
	var ok: bool = texte.contains("etapes") and frache.vide() == 2 and frache.import_etat(texte) == 2 and frache.recit().contains("decision")
	ok = ok and frache.import_etat("nimporte") == -1 and frache.import_etat("{}") == -1
	ok = ok and frache.import_etat("{\"etapes\": [{\"genre\": \"mauvais\", \"titre\": \"t\", \"detail\": \"d\", \"t\": 0}]}") == -1
	return ok and frache.import_etat("{\"etapes\": []}") == 0
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(ETAPES_MAX):
		if not frache.etape("etape", "t" + str(i), "d", i):
			return false
	var ok: bool = int(frache.rapport()["total"]) == ETAPES_MAX and not frache.etape("etape", "trop", "d", ETAPES_MAX)
	ok = ok and frache.recit().split("\n").size() == ETAPES_MAX + 1
	return ok and frache.vide() == ETAPES_MAX and int(frache.rapport()["total"]) == 0
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.etape("etape", "persiste", "recit garde", 42)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and autre.recit().contains("persiste : recit garde") and int(autre.rapport()["total"]) == 1 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memstory_ops", {"action": "etape", "genre": "etape", "titre": "t", "detail": "d", "t": 1})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memstory_ops", {"action": "recit"})
	ok = ok and (c is Dictionary) and bool(c["ok"]) and String(c["resultat"]).contains("[etape] t : d")
	var mauvais = frache.run("memstory_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memstory_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("etape") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and frache.run("decisions", {}).is_empty() and int(frache.run("rapport", {})["total"]) == 1 and frache.run("import_etat", {"texte": "x"}) == -1
'@
$DocMd = @'
# MemStory (memstorykit) - kit 710/800, volet 8 lot 1, socle v6.0. Resume : recit de session : reconstruction narrative declaree des evenements
- etape (etape/decision/resultat horodatees), recit numerote, decisions, rapport par genre, export/import JSON, vide, plafond 64 etapes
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
		('outils : memstory_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[MEMSTORYKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[MEMSTORYKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[MEMSTORYKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
