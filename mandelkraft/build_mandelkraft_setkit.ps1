# ========================================
# Mandelkraft - volet 1 - kit 81/100 - lot 9
# build_mandelkraft_setkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : SetOps - fichier : addons/mandelkrafter/ai/tools/set_ops.gd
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
$NomMono = 'build_mandelkraft_setkit'
$NomFichierGD = 'set_ops.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/tools'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('set_ops.md')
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
	Write-Host ('outils : setops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[SETKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[SETKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[SETKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name SetOps
extends RefCounted
# Mandelkraft v6.0 - kit 81/100 (volet 1, lot 9)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const PLAFOND_TAILLE_MAX: int = 8192
const OPERATIONS_MAX: int = 64
const CHEMIN_ETAT: String = "user://mandelkraft/set_ops_etat.json"
const OUTILS: Array = [{"nom": "setops", "genre": "process"}]
var _operations: int = 0
var _refus: int = 0
func _garde_taille(tableau: Array) -> bool:
	if tableau.size() > PLAFOND_TAILLE_MAX:
		_refus = _refus + 1
		emit_signal("change", "refus", "taille")
		return false
	return true
func normalise(tableau: Array) -> Array:
	if not _garde_taille(tableau): return []
	var vus: Dictionary = {}
	var sortie: Array = []
	for element in tableau:
		if not vus.has(element):
			vus[element] = true
			sortie.append(element)
	return sortie
func dedup_stable(tableau: Array) -> Array:
	return normalise(tableau)
func union(a: Array, b: Array) -> Array:
	if not _garde_taille(a) or not _garde_taille(b): return []
	var vus: Dictionary = {}
	for element in a: vus[element] = true
	for element in b: vus[element] = true
	var sortie: Array = vus.keys()
	sortie.sort()
	_operations = _operations + 1
	emit_signal("change", "union", str(sortie.size()))
	return sortie
func intersection(a: Array, b: Array) -> Array:
	if not _garde_taille(a) or not _garde_taille(b): return []
	var vus: Dictionary = {}
	for element in b: vus[element] = true
	var sortie: Array = []
	for element in a:
		if vus.has(element) and not sortie.has(element): sortie.append(element)
	sortie.sort()
	_operations = _operations + 1
	emit_signal("change", "intersection", str(sortie.size()))
	return sortie
func difference(a: Array, b: Array) -> Array:
	if not _garde_taille(a) or not _garde_taille(b): return []
	var vus: Dictionary = {}
	for element in b: vus[element] = true
	var sortie: Array = []
	for element in a:
		if not vus.has(element) and not sortie.has(element): sortie.append(element)
	sortie.sort()
	_operations = _operations + 1
	emit_signal("change", "difference", str(sortie.size()))
	return sortie
func est_sous_ensemble(a: Array, b: Array) -> bool:
	if a.size() > b.size():
		_refus = _refus + 1
		return false
	var vus: Dictionary = {}
	for element in b: vus[element] = true
	for element in a:
		if not vus.has(element): return false
	_operations = _operations + 1
	return true
func stats() -> Dictionary:
	return {"operations": _operations, "refus": _refus, "plafond": PLAFOND_TAILLE_MAX, "version": VERSION}
func setops(arguments: Dictionary) -> Dictionary:
	var operation: String = String(arguments.get("operation", ""))
	var a: Array = arguments.get("a", [])
	var b: Array = arguments.get("b", [])
	if not (a is Array) or not (b is Array): return {"ok": false, "error": "arguments non tableaux"}
	if operation == "union": return {"ok": true, "resultat": union(a, b)}
	if operation == "intersection": return {"ok": true, "resultat": intersection(a, b)}
	if operation == "difference": return {"ok": true, "resultat": difference(a, b)}
	if operation == "sous_ensemble": return {"ok": true, "resultat": est_sous_ensemble(a, b)}
	if operation == "dedup": return {"ok": true, "resultat": dedup_stable(a)}
	return {"ok": false, "error": "operation inconnue : " + operation}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var fichier = FileAccess.open(chemin_tmp, FileAccess.WRITE)
	if fichier == null: return false
	fichier.store_string(JSON.stringify(stats()))
	fichier.close()
	DirAccess.remove_absolute(CHEMIN_ETAT)
	var erreur = DirAccess.rename_absolute(chemin_tmp, CHEMIN_ETAT)
	return erreur == OK
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "setops", "genre": "process", "usage": "outil setops : union, intersection, difference, sous_ensemble, dedup"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["union", "intersection", "difference", "est_sous_ensemble", "dedup_stable", "normalise", "stats", "sauve_etat", "aide", "version", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"stats": stats, "sauve_etat": sauve_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "union": return union(args.get("a", []), args.get("b", []))
	if action == "intersection": return intersection(args.get("a", []), args.get("b", []))
	if action == "difference": return difference(args.get("a", []), args.get("b", []))
	if action == "est_sous_ensemble": return est_sous_ensemble(args.get("a", []), args.get("b", []))
	if action == "dedup_stable": return dedup_stable(args.get("a", []))
	if action == "normalise": return normalise(args.get("a", []))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"setops":
			return setops(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_union", "test_intersection", "test_difference", "test_sous_ensemble", "test_dedup", "test_plafonds", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_union() -> bool:
	var frache = get_script().new()
	var u: Array = frache.union([3, 1, 2], [2, 4])
	var vide: Array = frache.union([], [])
	var recus: Array = []
	frache.change.connect(func(kind, cle): recus.append(kind))
	return u == [1, 2, 3, 4] and vide.is_empty() and frache.union(["a"], ["a"]) == ["a"] and recus.size() == 3
func test_intersection() -> bool:
	var frache = get_script().new()
	var i: Array = frache.intersection([1, 2, 3, 2], [2, 3, 5])
	return i == [2, 3] and frache.intersection([1], [2]).is_empty() and frache.intersection([1, 1, 1], [1]) == [1]
func test_difference() -> bool:
	var frache = get_script().new()
	var d: Array = frache.difference([1, 2, 3], [2])
	return d == [1, 3] and frache.difference([1], [1, 2]).is_empty() and frache.difference([], [1]).is_empty()
func test_sous_ensemble() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.est_sous_ensemble([1, 2], [1, 2, 3]) and frache.est_sous_ensemble([], [1]) and not frache.est_sous_ensemble([1, 4], [1, 2, 3])
	ok = ok and not frache.est_sous_ensemble([1, 2, 3, 4], [1, 2])
	return ok and int(frache.stats()["refus"]) == 1
func test_dedup() -> bool:
	var frache = get_script().new()
	var d: Array = frache.dedup_stable(["b", "a", "b", "c", "a"])
	return d == ["b", "a", "c"] and frache.dedup_stable([]).is_empty() and frache.dedup_stable([1]) == [1]
func test_plafonds() -> bool:
	var frache = get_script().new()
	var gros: Array = []
	for i in range(PLAFOND_TAILLE_MAX + 1): gros.append(i)
	var ok: bool = frache.union(gros, [1]).is_empty() and frache.normalise(gros).is_empty()
	var op_inconnue: Dictionary = frache.setops({"operation": "xyz", "a": [1], "b": [2]})
	var sans_op: Dictionary = frache.setops({"a": [1], "b": [2]})
	var mauvais: Dictionary = frache.setops({"operation": "union", "a": 1, "b": [2]})
	return ok and not bool(op_inconnue["ok"]) and not bool(sans_op["ok"]) and not bool(mauvais["ok"]) and int(frache.stats()["refus"]) >= 2
func test_run() -> bool:
	var frache = get_script().new()
	var r: Dictionary = frache.run("setops", {"operation": "union", "a": [1], "b": [2]})
	var ok: bool = bool(r["ok"]) and (r["resultat"] as Array) == [1, 2]
	ok = ok and (frache.run("union", {"a": [1], "b": [1]}) as Array) == [1]
	ok = ok and frache.run("version", {}) == "6.0" and not frache.aide().is_empty() and frache.actions_disponibles().has("setops")
	return ok and frache.run("setops", {"operation": "inconnu"}).has("error") and frache.run("inconnu", {}) == null
'@
$DocMd = @'
# SetOps (setkit) - kit 81/100, volet 1 lot 9, socle v6.0. Resume : operations ensemblistes sur Array tries
- union, intersection, difference, est_sous_ensemble, dedup_stable, plafond 8192 elements, stats, sauve_etat atomique
- Outil : setops (operation, a, b) ; commande /setops ; tests self_test (7 points)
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
		('outils : setops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[SETKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[SETKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[SETKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
