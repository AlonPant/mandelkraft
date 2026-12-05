# ========================================
# Mandelkraft - volet 8 - kit 707/800 - lot 1
# build_mandelkraft_memscorekit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : MemScore - fichier : addons/mandelkrafter/ai/core/mem_score.gd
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
$NomMono = 'build_mandelkraft_memscorekit'
$NomFichierGD = 'mem_score.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('mem_score.md')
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
	Write-Host ('outils : memscore_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[MEMSCOREKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[MEMSCOREKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[MEMSCOREKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name MemScore
extends RefCounted
# Mandelkraft v6.0 - kit 707/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const CLES_MAX: int = 128
const SCORE_MAX: int = 1000
const RECLASSE_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/mem_score_etat.json"
const OUTILS: Array = [{"nom": "memscore_ops", "genre": "process"}]
var _scores: Dictionary = {}
func note(cle: String, decision: bool) -> bool:
	if cle.is_empty(): return false
	if not _scores.has(cle) and _scores.size() >= CLES_MAX: return false
	var s: Dictionary = {"usage": 0, "decision": 0, "ms": Time.get_ticks_msec()}
	if _scores.has(cle):
		var ancien: Dictionary = _scores[cle]
		s["usage"] = int(ancien["usage"])
		s["decision"] = int(ancien["decision"])
		s["ms"] = int(ancien["ms"])
	if decision: s["decision"] = 1
	_scores[cle] = s
	emit_signal("change", "note", cle)
	return true
func consulte(cle: String) -> int:
	if not _scores.has(cle): return -1
	var s: Dictionary = _scores[cle]
	s["usage"] = int(s["usage"]) + 1
	emit_signal("change", "consulte", cle)
	return int(s["usage"])
func score(cle: String) -> int:
	if not _scores.has(cle): return -1
	var s: Dictionary = _scores[cle]
	var brut: int = int(s["usage"]) * 10 + int(s["decision"]) * 100
	if brut > SCORE_MAX: brut = SCORE_MAX
	return brut
func reclasse(nb: int) -> Array:
	var resultats: Array = []
	if nb <= 0: return resultats
	var triees: Array = []
	for cle in _scores.keys(): triees.append({"cle": String(cle), "score": score(String(cle)), "ms": int(_scores[cle]["ms"])})
	triees.sort_custom(func(a, b): return int(a["score"]) > int(b["score"]) or (int(a["score"]) == int(b["score"]) and int(a["ms"]) < int(b["ms"])))
	for i in range(triees.size()):
		if resultats.size() >= nb or resultats.size() >= RECLASSE_MAX: break
		resultats.append(String(triees[i]["cle"]))
	return resultats
func oublie(cle: String) -> bool:
	if not _scores.has(cle): return false
	_scores.erase(cle)
	emit_signal("change", "oublie", cle)
	return true
func rapport() -> Dictionary:
	var decisions: int = 0
	var consultations: int = 0
	for cle in _scores.keys():
		decisions = decisions + int(_scores[cle]["decision"])
		consultations = consultations + int(_scores[cle]["usage"])
	return {"cles": _scores.size(), "plafond": CLES_MAX, "decisions": decisions, "consultations": consultations, "score_max": SCORE_MAX}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "scores": _scores}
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
	if not (donnees is Dictionary) or not donnees.has("scores"): return 0
	var etat: Dictionary = donnees["scores"]
	if etat.size() > CLES_MAX: return 0
	_scores = etat
	return _scores.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memscore_ops", "genre": "process", "usage": "outil memscore_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["note", "consulte", "score", "reclasse", "oublie", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memscore_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "note":
		var fait: bool = note(String(args.get("cle", "")), bool(args.get("decision", false)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "reclasse":
		var cles: Array = reclasse(int(args.get("nb", 0)))
		return {"ok": true, "resultat": cles, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "note": return note(String(args.get("cle", "")), bool(args.get("decision", false)))
	if action == "consulte": return consulte(String(args.get("cle", "")))
	if action == "score": return score(String(args.get("cle", "")))
	if action == "reclasse": return reclasse(int(args.get("nb", 0)))
	if action == "oublie": return oublie(String(args.get("cle", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memscore_ops":
			return memscore_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_note", "test_score", "test_reclasse", "test_plafonds", "test_rapport", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_note() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.note("a", true) and frache.note("b", false) and not frache.note("", true)
	ok = ok and frache.consulte("a") == 1 and frache.consulte("a") == 2 and frache.consulte("absente") == -1
	ok = ok and frache.note("a", false) and int(frache.rapport()["consultations"]) == 2
	return ok and frache.note("a", true) and int(frache.rapport()["decisions"]) == 1
func test_score() -> bool:
	var frache = get_script().new()
	frache.note("a", true)
	frache.note("b", false)
	for i in range(3): frache.consulte("a")
	for i in range(5): frache.consulte("b")
	var ok: bool = frache.score("a") == 130 and frache.score("b") == 50 and frache.score("absente") == -1
	for i in range(200): frache.consulte("b")
	return ok and frache.score("b") == SCORE_MAX and frache.score("a") < frache.score("b")
func test_reclasse() -> bool:
	var frache = get_script().new()
	frache.note("faible", false)
	frache.note("fort", true)
	frache.note("moyen", false)
	frache.consulte("fort")
	frache.consulte("fort")
	frache.consulte("moyen")
	var cles: Array = frache.reclasse(3)
	var ok: bool = cles.size() == 3 and String(cles[0]) == "fort" and String(cles[1]) == "moyen" and String(cles[2]) == "faible"
	ok = ok and frache.reclasse(0).is_empty() and frache.reclasse(-1).is_empty() and frache.reclasse(100).size() == 3
	return ok and frache.oublie("fort") and String(frache.reclasse(3)[0]) == "moyen" and not frache.oublie("fort")
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(CLES_MAX):
		if not frache.note("k" + str(i), false):
			return false
	var ok: bool = int(frache.rapport()["cles"]) == CLES_MAX and not frache.note("trop", false)
	ok = ok and frache.note("k0", true) and frache.score("k0") >= 100
	return ok and int(frache.rapport()["cles"]) == CLES_MAX and frache.reclasse(CLES_MAX).size() == RECLASSE_MAX
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.note("a", true)
	frache.consulte("a")
	var r: Dictionary = frache.rapport()
	return int(r["cles"]) == 1 and int(r["decisions"]) == 1 and int(r["consultations"]) == 1 and int(r["plafond"]) == CLES_MAX and int(r["score_max"]) == SCORE_MAX
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.note("persiste", true)
	frache.consulte("persiste")
	frache.consulte("persiste")
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and autre.score("persiste") == 120 and autre.consulte("persiste") == 3 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memscore_ops", {"action": "note", "cle": "k", "decision": true})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memscore_ops", {"action": "reclasse", "nb": 5})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 1
	var mauvais = frache.run("memscore_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memscore_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("note") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and frache.run("consulte", {"cle": "k"}) == 1 and frache.run("score", {"cle": "k"}) == 110 and frache.run("oublie", {"cle": "k"}) == true
'@
$DocMd = @'
# MemScore (memscorekit) - kit 707/800, volet 8 lot 1, socle v6.0. Resume : score d'importance : facteurs declares (usage, decision)
- note (decision persistante), consulte (usage), score plafonne a 1000, reclasse tri score puis recence, oublie, rapport
- Tests : self_test (7 points), banc 7 fonctions test_*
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
		('outils : memscore_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[MEMSCOREKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[MEMSCOREKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[MEMSCOREKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
