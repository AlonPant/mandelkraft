# ========================================
# Mandelkraft - volet 8 - kit 709/800 - lot 1
# build_mandelkraft_memarchkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : MemArch - fichier : addons/mandelkrafter/ai/core/mem_arch.gd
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
$NomMono = 'build_mandelkraft_memarchkit'
$NomFichierGD = 'mem_arch.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('mem_arch.md')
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
	Write-Host ('outils : memarch_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[MEMARCHKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[MEMARCHKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[MEMARCHKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name MemArch
extends RefCounted
# Mandelkraft v6.0 - kit 709/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const PAQUETS_MAX: int = 64
const CONTENU_MAX: int = 4096
const JOURNAL_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/mem_arch_etat.json"
const OUTILS: Array = [{"nom": "memarch_ops", "genre": "process"}]
var _paquets: Dictionary = {}
var _journal: Array = []
func _note(action: String, cle: String, t: int) -> void:
	_journal.append({"action": action, "cle": cle, "t": t})
	if _journal.size() > JOURNAL_MAX: _journal.pop_front()
func archive(cle: String, contenu: String, horodatage_ms: int) -> bool:
	if cle.is_empty() or contenu.is_empty() or contenu.length() > CONTENU_MAX or horodatage_ms < 0: return false
	if not _paquets.has(cle) and _paquets.size() >= PAQUETS_MAX: return false
	_paquets[cle] = {"contenu": contenu, "t": horodatage_ms}
	_note("archive", cle, horodatage_ms)
	emit_signal("change", "archive", cle)
	return true
func liste() -> Array:
	var resultats: Array = []
	for cle in _paquets.keys(): resultats.append({"cle": String(cle), "t": int(_paquets[cle]["t"])})
	resultats.sort_custom(func(a, b): return int(a["t"]) < int(b["t"]))
	return resultats
func restaure(cle: String) -> Dictionary:
	if not _paquets.has(cle): return {"ok": false, "contenu": "", "t": 0, "error": "paquet absent"}
	var p: Dictionary = _paquets[cle]
	_note("restaure", cle, int(p["t"]))
	emit_signal("change", "restaure", cle)
	return {"ok": true, "contenu": String(p["contenu"]), "t": int(p["t"]), "error": ""}
func verifie(cle: String) -> bool:
	if not _paquets.has(cle): return false
	var p: Dictionary = _paquets[cle]
	return not String(p["contenu"]).is_empty() and int(p["t"]) >= 0
func supprime(cle: String) -> bool:
	if not _paquets.has(cle): return false
	_paquets.erase(cle)
	_note("supprime", cle, 0)
	emit_signal("change", "supprime", cle)
	return true
func journal() -> Array:
	return _journal.duplicate(true)
func rapport() -> Dictionary:
	var octets: int = 0
	for cle in _paquets.keys(): octets = octets + String(_paquets[cle]["contenu"]).length()
	return {"paquets": _paquets.size(), "plafond": PAQUETS_MAX, "octets": octets, "journal": _journal.size()}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "paquets": _paquets, "journal": _journal}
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
	if not (donnees is Dictionary) or not donnees.has("paquets"): return 0
	var paquets_etat: Dictionary = donnees["paquets"]
	if paquets_etat.size() > PAQUETS_MAX: return 0
	_paquets = paquets_etat
	if donnees.has("journal") and (donnees["journal"] is Array): _journal = donnees["journal"]
	return _paquets.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memarch_ops", "genre": "process", "usage": "outil memarch_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["archive", "liste", "restaure", "verifie", "supprime", "journal", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memarch_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "archive":
		var fait: bool = archive(String(args.get("cle", "")), String(args.get("contenu", "")), int(args.get("t", 0)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "restaure":
		var resultat: Dictionary = restaure(String(args.get("cle", "")))
		return {"ok": bool(resultat["ok"]), "resultat": resultat, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"liste": liste, "verifie": verifie, "journal": journal, "rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "archive": return archive(String(args.get("cle", "")), String(args.get("contenu", "")), int(args.get("t", 0)))
	if action == "restaure": return restaure(String(args.get("cle", "")))
	if action == "supprime": return supprime(String(args.get("cle", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memarch_ops":
			return memarch_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_archive", "test_restaure", "test_liste", "test_journal", "test_plafonds", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_archive() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.archive("p1", "contenu alpha", 1000) and not frache.archive("", "x", 0) and not frache.archive("p2", "", 0)
	ok = ok and not frache.archive("p2", "x".repeat(CONTENU_MAX + 1), 0) and not frache.archive("p2", "x", -1)
	ok = ok and frache.verifie("p1") and not frache.verifie("absent") and frache.archive("p1", "remplace", 2000)
	return ok and String(frache.restaure("p1")["contenu"]) == "remplace" and int(frache.restaure("p1")["t"]) == 2000
func test_restaure() -> bool:
	var frache = get_script().new()
	frache.archive("p", "donnees", 500)
	var r: Dictionary = frache.restaure("p")
	var ok: bool = bool(r["ok"]) and String(r["contenu"]) == "donnees" and int(r["t"]) == 500 and String(r["error"]) == ""
	var mauvais: Dictionary = frache.restaure("absent")
	ok = ok and not bool(mauvais["ok"]) and String(mauvais["error"]) == "paquet absent"
	ok = ok and frache.supprime("p") and not frache.supprime("p") and not frache.verifie("p")
	return ok and not bool(frache.restaure("p")["ok"])
func test_liste() -> bool:
	var frache = get_script().new()
	frache.archive("c", "troisieme", 300)
	frache.archive("a", "premier", 100)
	frache.archive("b", "deuxieme", 200)
	var liste: Array = frache.liste()
	var ok: bool = liste.size() == 3 and String(liste[0]["cle"]) == "a" and String(liste[1]["cle"]) == "b" and String(liste[2]["cle"]) == "c"
	ok = ok and int(liste[0]["t"]) == 100 and frache.archive("a", "maj", 50) and String(frache.liste()[0]["cle"]) == "a"
	return ok and int(frache.liste()[0]["t"]) == 50
func test_journal() -> bool:
	var frache = get_script().new()
	frache.archive("p", "x", 10)
	frache.restaure("p")
	frache.supprime("p")
	var j: Array = frache.journal()
	var ok: bool = j.size() == 3 and String(j[0]["action"]) == "archive" and String(j[1]["action"]) == "restaure" and String(j[2]["action"]) == "supprime"
	ok = ok and String(j[0]["cle"]) == "p" and int(j[0]["t"]) == 10
	for i in range(JOURNAL_MAX + 5): frache.archive("k" + str(i), "c", i)
	return ok and frache.journal().size() == JOURNAL_MAX and String(frache.journal()[0]["action"]) == "archive" and int(frache.rapport()["journal"]) == JOURNAL_MAX
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(PAQUETS_MAX):
		if not frache.archive("k" + str(i), "c" + str(i), i):
			return false
	var ok: bool = int(frache.rapport()["paquets"]) == PAQUETS_MAX and not frache.archive("trop", "x", 0)
	ok = ok and frache.archive("k0", "remplace", 999) and int(frache.liste()[0]["t"]) != 999
	var petit = get_script().new()
	ok = ok and not petit.archive("gros", "x".repeat(CONTENU_MAX), 0) and petit.archive("limite", "x".repeat(CONTENU_MAX), 0)
	return ok and int(frache.rapport()["paquets"]) == PAQUETS_MAX
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.archive("persiste", "paquet froid", 777)
	frache.restaure("persiste")
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and String(autre.restaure("persiste")["contenu"]) == "paquet froid" and autre.journal().size() == 3 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memarch_ops", {"action": "archive", "cle": "k", "contenu": "c", "t": 5})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memarch_ops", {"action": "restaure", "cle": "k"})
	ok = ok and (c is Dictionary) and bool(c["ok"]) and String(c["resultat"]["contenu"]) == "c"
	var mauvais = frache.run("memarch_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memarch_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("archive") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and frache.run("liste", {}).size() == 1 and frache.run("verifie", {"cle": "k"}) == true and frache.run("supprime", {"cle": "k"}) == true and int(frache.run("rapport", {})["paquets"]) == 0
'@
$DocMd = @'
# MemArch (memarchkit) - kit 709/800, volet 8 lot 1, socle v6.0. Resume : archivage des souvenirs froids : paquets horodates declares
- archive/restaure/verifie/supprime, liste triee par horodatage, journal plafonne 32 entrees, plafond 64 paquets, rapport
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
		('outils : memarch_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[MEMARCHKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[MEMARCHKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[MEMARCHKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
