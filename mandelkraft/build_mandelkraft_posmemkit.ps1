# ========================================
# Mandelkraft - volet 8 - kit 703/800 - lot 1
# build_mandelkraft_posmemkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : PosMem - fichier : addons/mandelkrafter/ai/core/pos_mem.gd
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
$NomMono = 'build_mandelkraft_posmemkit'
$NomFichierGD = 'pos_mem.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('pos_mem.md')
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
	Write-Host ('outils : posmem_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[POSMEMKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[POSMEMKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[POSMEMKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name PosMem
extends RefCounted
# Mandelkraft v6.0 - kit 703/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const ELEMENTS_MAX: int = 128
const PROCHES_MAX: int = 16
const COORD_MAX: int = 1000000
const CHEMIN_ETAT: String = "user://mandelkraft/pos_mem_etat.json"
const OUTILS: Array = [{"nom": "posmem_ops", "genre": "process"}]
var _elements: Dictionary = {}
var _nb_notes: int = 0
func note_point(cle: String, x: int, y: int) -> bool:
	if cle.is_empty() or abs(x) > COORD_MAX or abs(y) > COORD_MAX: return false
	if not _elements.has(cle) and _elements.size() >= ELEMENTS_MAX: return false
	_elements[cle] = {"genre": "point", "x": x, "y": y, "l": 0, "h": 0}
	_nb_notes = _nb_notes + 1
	emit_signal("change", "note", cle)
	return true
func note_zone(cle: String, x: int, y: int, largeur: int, hauteur: int) -> bool:
	if cle.is_empty() or largeur <= 0 or hauteur <= 0: return false
	if abs(x) > COORD_MAX or abs(y) > COORD_MAX: return false
	if not _elements.has(cle) and _elements.size() >= ELEMENTS_MAX: return false
	_elements[cle] = {"genre": "zone", "x": x, "y": y, "l": largeur, "h": hauteur}
	_nb_notes = _nb_notes + 1
	emit_signal("change", "note", cle)
	return true
func rappel(cle: String):
	if not _elements.has(cle): return null
	return (_elements[cle] as Dictionary).duplicate(true)
func contient(cle: String, x: int, y: int) -> bool:
	if not _elements.has(cle): return false
	var e: Dictionary = _elements[cle]
	if String(e["genre"]) == "point": return int(e["x"]) == x and int(e["y"]) == y
	return x >= int(e["x"]) and x < int(e["x"]) + int(e["l"]) and y >= int(e["y"]) and y < int(e["y"]) + int(e["h"])
func proches(x: int, y: int, rayon: int) -> Array:
	var resultats: Array = []
	if rayon < 0: return resultats
	for cle in _elements.keys():
		if resultats.size() >= PROCHES_MAX: break
		var e: Dictionary = _elements[cle]
		var dx: int = int(e["x"]) - x
		var dy: int = int(e["y"]) - y
		if dx * dx + dy * dy <= rayon * rayon: resultats.append(String(cle))
	return resultats
func oublie(cle: String) -> bool:
	if not _elements.has(cle): return false
	_elements.erase(cle)
	emit_signal("change", "oublie", cle)
	return true
func rapport() -> Dictionary:
	var points: int = 0
	var zones: int = 0
	for cle in _elements.keys():
		if String(_elements[cle]["genre"]) == "point": points = points + 1
		else: zones = zones + 1
	return {"total": _elements.size(), "plafond": ELEMENTS_MAX, "points": points, "zones": zones, "notes": _nb_notes}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "total": _elements.size(), "elements": _elements}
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
	if not (donnees is Dictionary) or not donnees.has("elements"): return 0
	var etat: Dictionary = donnees["elements"]
	if etat.size() > ELEMENTS_MAX: return 0
	_elements = etat
	return _elements.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "posmem_ops", "genre": "process", "usage": "outil posmem_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["note_point", "note_zone", "rappel", "contient", "proches", "oublie", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func posmem_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "note_point":
		var fait: bool = note_point(String(args.get("cle", "")), int(args.get("x", 0)), int(args.get("y", 0)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "note_zone":
		var fait_zone: bool = note_zone(String(args.get("cle", "")), int(args.get("x", 0)), int(args.get("y", 0)), int(args.get("l", 0)), int(args.get("h", 0)))
		return {"ok": fait_zone, "resultat": fait_zone, "error": ""}
	if action == "proches":
		var trouves: Array = proches(int(args.get("x", 0)), int(args.get("y", 0)), int(args.get("rayon", 0)))
		return {"ok": true, "resultat": trouves, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "note_point": return note_point(String(args.get("cle", "")), int(args.get("x", 0)), int(args.get("y", 0)))
	if action == "note_zone": return note_zone(String(args.get("cle", "")), int(args.get("x", 0)), int(args.get("y", 0)), int(args.get("l", 0)), int(args.get("h", 0)))
	if action == "rappel": return rappel(String(args.get("cle", "")))
	if action == "contient": return contient(String(args.get("cle", "")), int(args.get("x", 0)), int(args.get("y", 0)))
	if action == "proches": return proches(int(args.get("x", 0)), int(args.get("y", 0)), int(args.get("rayon", 0)))
	if action == "oublie": return oublie(String(args.get("cle", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"posmem_ops":
			return posmem_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_points", "test_zones", "test_contient", "test_proches", "test_plafonds", "test_rapport", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_points() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.note_point("bouton_ok", 10, 20) and not frache.note_point("", 0, 0) and not frache.note_point("hors", COORD_MAX + 1, 0)
	var p = frache.rappel("bouton_ok")
	ok = ok and (p is Dictionary) and String(p["genre"]) == "point" and int(p["x"]) == 10 and int(p["y"]) == 20
	ok = ok and frache.note_point("bouton_ok", 30, 40) and int(frache.rappel("bouton_ok")["x"]) == 30
	return ok and frache.rappel("absente") == null
func test_zones() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.note_zone("panneau", 100, 100, 50, 30) and not frache.note_zone("mauvais", 0, 0, 0, 30) and not frache.note_zone("mauvais2", 0, 0, 50, 0)
	var z = frache.rappel("panneau")
	ok = ok and (z is Dictionary) and String(z["genre"]) == "zone" and int(z["l"]) == 50 and int(z["h"]) == 30
	return ok and frache.oublie("panneau") and not frache.oublie("panneau") and frache.rappel("panneau") == null
func test_contient() -> bool:
	var frache = get_script().new()
	frache.note_point("pt", 5, 5)
	frache.note_zone("z", 10, 10, 20, 10)
	var ok: bool = frache.contient("pt", 5, 5) and not frache.contient("pt", 6, 5)
	ok = ok and frache.contient("z", 10, 10) and frache.contient("z", 29, 19) and not frache.contient("z", 30, 20) and not frache.contient("z", 9, 10)
	return ok and not frache.contient("absente", 0, 0) and frache.contient("z", 15, 12)
func test_proches() -> bool:
	var frache = get_script().new()
	frache.note_point("a", 0, 0)
	frache.note_point("b", 3, 4)
	frache.note_point("c", 100, 100)
	var ok: bool = frache.proches(0, 0, 0).size() == 1 and String(frache.proches(0, 0, 0)[0]) == "a"
	ok = ok and frache.proches(0, 0, 5).size() == 2 and frache.proches(0, 0, 200).size() == 3
	return ok and frache.proches(0, 0, -1).is_empty() and frache.proches(500, 500, 10).is_empty()
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(ELEMENTS_MAX): frache.note_point("k" + str(i), i, i)
	var ok: bool = int(frache.rapport()["total"]) == ELEMENTS_MAX and not frache.note_point("trop", 1, 1)
	ok = ok and frache.note_point("k0", 999, 999) and int(frache.rappel("k0")["x"]) == 999
	return ok and int(frache.rapport()["total"]) == ELEMENTS_MAX and int(frache.rapport()["notes"]) == ELEMENTS_MAX + 1
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.note_point("p", 1, 1)
	frache.note_zone("z", 2, 2, 5, 5)
	var r: Dictionary = frache.rapport()
	return int(r["total"]) == 2 and int(r["points"]) == 1 and int(r["zones"]) == 1 and int(r["plafond"]) == ELEMENTS_MAX and int(r["notes"]) == 2
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.note_zone("persiste", 7, 8, 9, 10)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	var z = autre.rappel("persiste")
	return n == 1 and (z is Dictionary) and int(z["x"]) == 7 and int(z["l"]) == 9 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("posmem_ops", {"action": "note_point", "cle": "k", "x": 1, "y": 2})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("posmem_ops", {"action": "proches", "x": 0, "y": 0, "rayon": 10})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 1
	var mauvais = frache.run("posmem_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("posmem_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("note_zone") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and int(frache.run("rapport", {})["total"]) == 1 and frache.run("contient", {"cle": "k", "x": 1, "y": 2}) == true and frache.run("oublie", {"cle": "k"}) == true
'@
$DocMd = @'
# PosMem (posmemkit) - kit 703/800, volet 8 lot 1, socle v6.0. Resume : memoire spatiale : positions et zones declarees
- note_point/note_zone, rappel, contient (point et rectangle), proches par rayon, oublie, plafond 128 elements, rapport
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
		('outils : posmem_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[POSMEMKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[POSMEMKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[POSMEMKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
