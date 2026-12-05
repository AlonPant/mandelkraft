# ========================================
# Mandelkraft - volet 8 - kit 708/800 - lot 1
# build_mandelkraft_memcoolkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : MemCool - fichier : addons/mandelkrafter/ai/core/mem_cool.gd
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
$NomMono = 'build_mandelkraft_memcoolkit'
$NomFichierGD = 'mem_cool.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('mem_cool.md')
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
	Write-Host ('outils : memcool_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[MEMCOOLKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[MEMCOOLKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[MEMCOOLKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name MemCool
extends RefCounted
# Mandelkraft v6.0 - kit 708/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const ELEMENTS_MAX: int = 128
const CHAUD_MS: int = 60000
const TIEDE_MS: int = 300000
const CHEMIN_ETAT: String = "user://mandelkraft/mem_cool_etat.json"
const OUTILS: Array = [{"nom": "memcool_ops", "genre": "process"}]
var _elements: Dictionary = {}
func enregistre(cle: String, maintenant_ms: int) -> bool:
	if cle.is_empty() or maintenant_ms < 0: return false
	if not _elements.has(cle) and _elements.size() >= ELEMENTS_MAX: return false
	_elements[cle] = {"touche_ms": maintenant_ms}
	emit_signal("change", "enregistre", cle)
	return true
func touche(cle: String, maintenant_ms: int) -> bool:
	if not _elements.has(cle) or maintenant_ms < 0: return false
	_elements[cle]["touche_ms"] = maintenant_ms
	emit_signal("change", "touche", cle)
	return true
func niveau(cle: String, maintenant_ms: int) -> String:
	if not _elements.has(cle): return "absent"
	var inactivite: int = maintenant_ms - int(_elements[cle]["touche_ms"])
	if inactivite < CHAUD_MS: return "chaud"
	if inactivite < TIEDE_MS: return "tiede"
	return "froid"
func actions(maintenant_ms: int) -> Dictionary:
	var compression: Array = []
	var archivage: Array = []
	for cle in _elements.keys():
		var niveau_actuel: String = niveau(String(cle), maintenant_ms)
		if niveau_actuel == "tiede": compression.append(String(cle))
		elif niveau_actuel == "froid": archivage.append(String(cle))
	return {"compression": compression, "archivage": archivage}
func oublie(cle: String) -> bool:
	if not _elements.has(cle): return false
	_elements.erase(cle)
	emit_signal("change", "oublie", cle)
	return true
func rapport(maintenant_ms: int) -> Dictionary:
	var chauds: int = 0
	var tiedes: int = 0
	var froids: int = 0
	for cle in _elements.keys():
		var niveau_actuel: String = niveau(String(cle), maintenant_ms)
		if niveau_actuel == "chaud": chauds = chauds + 1
		elif niveau_actuel == "tiede": tiedes = tiedes + 1
		else: froids = froids + 1
	return {"total": _elements.size(), "plafond": ELEMENTS_MAX, "chauds": chauds, "tiedes": tiedes, "froids": froids, "chaud_ms": CHAUD_MS, "tiede_ms": TIEDE_MS}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "elements": _elements}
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
		{"nom": "memcool_ops", "genre": "process", "usage": "outil memcool_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["enregistre", "touche", "niveau", "actions", "oublie", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memcool_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "enregistre":
		var fait: bool = enregistre(String(args.get("cle", "")), int(args.get("maintenant_ms", 0)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "niveau":
		var niveau_actuel: String = niveau(String(args.get("cle", "")), int(args.get("maintenant_ms", 0)))
		return {"ok": niveau_actuel != "absent", "resultat": niveau_actuel, "error": ""}
	if action == "actions":
		var plan: Dictionary = actions(int(args.get("maintenant_ms", 0)))
		return {"ok": true, "resultat": plan, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "enregistre": return enregistre(String(args.get("cle", "")), int(args.get("maintenant_ms", 0)))
	if action == "touche": return touche(String(args.get("cle", "")), int(args.get("maintenant_ms", 0)))
	if action == "niveau": return niveau(String(args.get("cle", "")), int(args.get("maintenant_ms", 0)))
	if action == "actions": return actions(int(args.get("maintenant_ms", 0)))
	if action == "oublie": return oublie(String(args.get("cle", "")))
	if action == "rapport": return rapport(int(args.get("maintenant_ms", 0)))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memcool_ops":
			return memcool_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_enregistre", "test_niveaux", "test_touche", "test_actions", "test_plafonds", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_enregistre() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.enregistre("a", 1000) and not frache.enregistre("", 1000) and not frache.enregistre("b", -1)
	var ok_rappel: bool = frache.niveau("a", 1000) == "chaud" and frache.niveau("absente", 1000) == "absent"
	return ok and ok_rappel and frache.oublie("a") and not frache.oublie("a") and frache.niveau("a", 1000) == "absent"
func test_niveaux() -> bool:
	var frache = get_script().new()
	frache.enregistre("chaud", 100000)
	frache.enregistre("tiede", 100000)
	frache.enregistre("froid", 100000)
	var ok: bool = frache.niveau("chaud", 100000 + CHAUD_MS - 1) == "chaud" and frache.niveau("chaud", 100000 + CHAUD_MS) == "tiede"
	ok = ok and frache.niveau("tiede", 100000 + TIEDE_MS - 1) == "tiede" and frache.niveau("tiede", 100000 + TIEDE_MS) == "froid"
	return ok and frache.niveau("froid", 100000) == "chaud" and frache.niveau("froid", 999999999) == "froid"
func test_touche() -> bool:
	var frache = get_script().new()
	frache.enregistre("a", 0)
	var ok: bool = frache.niveau("a", CHAUD_MS) == "tiede" and frache.touche("a", CHAUD_MS)
	ok = ok and frache.niveau("a", CHAUD_MS) == "chaud" and not frache.touche("absente", 0) and not frache.touche("a", -5)
	return ok and frache.niveau("a", CHAUD_MS + TIEDE_MS) == "froid" and frache.touche("a", CHAUD_MS + TIEDE_MS) and frache.niveau("a", CHAUD_MS + TIEDE_MS) == "chaud"
func test_actions() -> bool:
	var frache = get_script().new()
	frache.enregistre("froid", 0)
	frache.enregistre("tiede", 0)
	frache.enregistre("chaud", 0)
	var plan: Dictionary = frache.actions(TIEDE_MS)
	var ok: bool = (plan["archivage"] as Array).size() == 1 and String((plan["archivage"] as Array)[0]) == "froid"
	ok = ok and (plan["compression"] as Array).size() == 1 and String((plan["compression"] as Array)[0]) == "tiede"
	var r: Dictionary = frache.rapport(TIEDE_MS)
	return ok and int(r["froids"]) == 1 and int(r["tiedes"]) == 1 and int(r["chauds"]) == 1 and int(r["total"]) == 3
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(ELEMENTS_MAX):
		if not frache.enregistre("k" + str(i), 0):
			return false
	var ok: bool = int(frache.rapport(0)["total"]) == ELEMENTS_MAX and not frache.enregistre("trop", 0)
	ok = ok and frache.enregistre("k0", 1000) and frache.niveau("k0", 1000) == "chaud"
	return ok and int(frache.rapport(0)["total"]) == ELEMENTS_MAX
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.enregistre("persiste", 12345)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and autre.niveau("persiste", 12345 + CHAUD_MS - 1) == "chaud" and autre.touche("persiste", 0) and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memcool_ops", {"action": "enregistre", "cle": "k", "maintenant_ms": 500})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var n = frache.run("memcool_ops", {"action": "niveau", "cle": "k", "maintenant_ms": 600})
	ok = ok and (n is Dictionary) and bool(n["ok"]) and String(n["resultat"]) == "chaud"
	var a = frache.run("memcool_ops", {"action": "actions", "maintenant_ms": TIEDE_MS})
	ok = ok and (a is Dictionary) and (a["resultat"] is Dictionary) and (a["resultat"]["archivage"] as Array).size() == 1
	var mauvais = frache.run("memcool_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memcool_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("enregistre") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and String(frache.run("niveau", {"cle": "k", "maintenant_ms": 600})) == "chaud" and frache.run("oublie", {"cle": "k"}) == true and int(frache.run("rapport", {"maintenant_ms": 0})["total"]) == 0
'@
$DocMd = @'
# MemCool (memcoolkit) - kit 708/800, volet 8 lot 1, socle v6.0. Resume : refroidissement progressif : chaud puis tiede puis froid selon inactivite
- horodatage passe en parametre (deterministe), niveau, actions (compression tiede, archivage froid), oublie, rapport par niveau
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
		('outils : memcool_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[MEMCOOLKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[MEMCOOLKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[MEMCOOLKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
