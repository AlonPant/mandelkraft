# ========================================
# Mandelkraft - volet 8 - kit 702/800 - lot 1
# build_mandelkraft_soundmemkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : SoundMem - fichier : addons/mandelkrafter/ai/core/sound_mem.gd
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
$NomMono = 'build_mandelkraft_soundmemkit'
$NomFichierGD = 'sound_mem.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('sound_mem.md')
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
	Write-Host ('outils : soundmem_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[SOUNDMEMKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[SOUNDMEMKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[SOUNDMEMKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name SoundMem
extends RefCounted
# Mandelkraft v6.0 - kit 702/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const EMPREINTES_MAX: int = 128
const DUREE_MAX: int = 3600000
const INTENSITE_MAX: int = 100
const CHERCHE_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/sound_mem_etat.json"
const OUTILS: Array = [{"nom": "soundmem_ops", "genre": "process"}]
var _empreintes: Dictionary = {}
var _nb_deposes: int = 0
var _nb_evictions: int = 0
func empreinte(cle: String, duree_ms: int, intensite: int) -> bool:
	if cle.is_empty() or duree_ms <= 0 or duree_ms > DUREE_MAX: return false
	if intensite < 0 or intensite > INTENSITE_MAX: return false
	if not _empreintes.has(cle) and _empreintes.size() >= EMPREINTES_MAX: _evince()
	_empreintes[cle] = {"duree_ms": duree_ms, "intensite": intensite, "ms": Time.get_ticks_msec(), "hits": 0}
	_nb_deposes = _nb_deposes + 1
	emit_signal("change", "empreinte", cle)
	return true
func _evince() -> void:
	var cible: String = ""
	var meilleur: int = -1
	for cle in _empreintes.keys():
		var e: Dictionary = _empreintes[cle]
		var score: int = int(e["hits"]) * 1000000000 + int(e["ms"])
		if meilleur < 0 or score < meilleur: meilleur = score; cible = str(cle)
	if cible != "":
		_empreintes.erase(cible)
		_nb_evictions = _nb_evictions + 1
		emit_signal("change", "evince", cible)
func lit(cle: String):
	if not _empreintes.has(cle): return null
	var e: Dictionary = _empreintes[cle]
	e["hits"] = int(e["hits"]) + 1
	return e.duplicate(true)
func cherche_criteres(duree_min: int, duree_max: int, intensite_min: int, intensite_max: int) -> Array:
	var resultats: Array = []
	for cle in _empreintes.keys():
		if resultats.size() >= CHERCHE_MAX: break
		var e: Dictionary = _empreintes[cle]
		var duree: int = int(e["duree_ms"])
		var intensite: int = int(e["intensite"])
		if duree >= duree_min and duree <= duree_max and intensite >= intensite_min and intensite <= intensite_max: resultats.append(str(cle))
	return resultats
func oublie(cle: String) -> bool:
	if not _empreintes.has(cle): return false
	_empreintes.erase(cle)
	emit_signal("change", "oublie", cle)
	return true
func retention(nb: int) -> int:
	if nb < 0 or nb >= _empreintes.size(): return 0
	var triees: Array = []
	for cle in _empreintes.keys(): triees.append({"cle": str(cle), "ms": int(_empreintes[cle]["ms"])})
	triees.sort_custom(func(a, b): return int(a["ms"]) > int(b["ms"]))
	var gardees: Dictionary = {}
	for i in range(nb): gardees[triees[i]["cle"]] = true
	var cles: Array = _empreintes.keys()
	var evincees: int = 0
	for cle in cles:
		if not gardees.has(str(cle)):
			_empreintes.erase(cle)
			evincees = evincees + 1
	_nb_evictions = _nb_evictions + evincees
	return evincees
func rapport() -> Dictionary:
	var somme_duree: int = 0
	var intensite_max: int = -1
	for cle in _empreintes.keys():
		somme_duree = somme_duree + int(_empreintes[cle]["duree_ms"])
		if int(_empreintes[cle]["intensite"]) > intensite_max: intensite_max = int(_empreintes[cle]["intensite"])
	var moyenne: int = 0
	if _empreintes.size() > 0: moyenne = somme_duree / _empreintes.size()
	return {"total": _empreintes.size(), "plafond": EMPREINTES_MAX, "deposes": _nb_deposes, "evictions": _nb_evictions, "duree_moyenne_ms": moyenne, "intensite_max": intensite_max}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "total": _empreintes.size(), "empreintes": _empreintes}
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
	if not (donnees is Dictionary) or not donnees.has("empreintes"): return 0
	var etat: Dictionary = donnees["empreintes"]
	if etat.size() > EMPREINTES_MAX: return 0
	_empreintes = etat
	return _empreintes.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "soundmem_ops", "genre": "process", "usage": "outil soundmem_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["empreinte", "lit", "cherche_criteres", "oublie", "retention", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(str(outil["nom"]))
	return noms
func soundmem_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", ""))
	if action == "depose":
		var fait: bool = empreinte(str(args.get("cle", "")), int(args.get("duree_ms", 0)), int(args.get("intensite", 0)))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "cherche":
		var trouves: Array = cherche_criteres(int(args.get("duree_min", 0)), int(args.get("duree_max", DUREE_MAX)), int(args.get("intensite_min", 0)), int(args.get("intensite_max", INTENSITE_MAX)))
		return {"ok": true, "resultat": trouves, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "empreinte": return empreinte(str(args.get("cle", "")), int(args.get("duree_ms", 0)), int(args.get("intensite", 0)))
	if action == "lit": return lit(str(args.get("cle", "")))
	if action == "cherche_criteres": return cherche_criteres(int(args.get("duree_min", 0)), int(args.get("duree_max", DUREE_MAX)), int(args.get("intensite_min", 0)), int(args.get("intensite_max", INTENSITE_MAX)))
	if action == "oublie": return oublie(str(args.get("cle", "")))
	if action == "retention": return retention(int(args.get("nb", 0)))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"soundmem_ops":
			return soundmem_ops_outil(args)
		_:
			return null
func _empreinte(txt: String) -> int:
	var total: int = 0
	var i: int = 0
	while i < txt.length():
		total = int((total * 31 + txt.unicode_at(i)) % 2147483647)
		i += 1
	return total
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_empreinte", "test_criteres", "test_retention", "test_eviction", "test_rapport", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_empreinte() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.empreinte("son_a", 2500, 40) and not frache.empreinte("", 100, 40) and not frache.empreinte("son_b", 0, 40) and not frache.empreinte("son_b", DUREE_MAX + 1, 40)
	ok = ok and not frache.empreinte("son_b", 100, -1) and not frache.empreinte("son_b", 100, INTENSITE_MAX + 1)
	var e = frache.lit("son_a")
	ok = ok and (e is Dictionary) and int(e["duree_ms"]) == 2500 and int(e["intensite"]) == 40
	return ok and frache.lit("absente") == null and int(e["hits"]) == 1
func test_criteres() -> bool:
	var frache = get_script().new()
	frache.empreinte("court", 500, 10)
	frache.empreinte("moyen", 5000, 50)
	frache.empreinte("long", 60000, 90)
	var ok: bool = frache.cherche_criteres(0, 1000, 0, 100).size() == 1 and str(frache.cherche_criteres(0, 1000, 0, 100)[0]) == "court"
	ok = ok and frache.cherche_criteres(0, 100000, 0, 100).size() == 3 and frache.cherche_criteres(4000, 6000, 40, 60).size() == 1
	return ok and frache.cherche_criteres(0, 1000, 80, 100).is_empty() and frache.oublie("moyen") and frache.cherche_criteres(0, 100000, 0, 100).size() == 2
func test_retention() -> bool:
	var frache = get_script().new()
	for i in range(6): frache.empreinte("k" + str(i), 100 + i, 10)
	var evincees: int = frache.retention(2)
	return evincees == 4 and int(frache.rapport()["total"]) == 2 and frache.retention(0) == 2 and int(frache.rapport()["total"]) == 0
func test_eviction() -> bool:
	var frache = get_script().new()
	for i in range(EMPREINTES_MAX): frache.empreinte("k" + str(i), 100, 10)
	var ok: bool = int(frache.rapport()["total"]) == EMPREINTES_MAX and frache.empreinte("nouvelle", 100, 10)
	return ok and int(frache.rapport()["total"]) == EMPREINTES_MAX and int(frache.rapport()["evictions"]) == 1 and frache.lit("k0") == null
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.empreinte("a", 1000, 70)
	var r: Dictionary = frache.rapport()
	return int(r["total"]) == 1 and int(r["plafond"]) == EMPREINTES_MAX and int(r["deposes"]) == 1 and int(r["duree_moyenne_ms"]) == 1000 and int(r["intensite_max"]) == 70
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.empreinte("persiste", 1234, 55)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	var e = autre.lit("persiste")
	return n == 1 and (e is Dictionary) and int(e["duree_ms"]) == 1234 and int(e["intensite"]) == 55 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("soundmem_ops", {"action": "depose", "cle": "k", "duree_ms": 800, "intensite": 30})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("soundmem_ops", {"action": "cherche", "duree_min": 0, "duree_max": 1000})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 1
	var mauvais = frache.run("soundmem_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("soundmem_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("empreinte") and noms.has(str(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and int(frache.run("rapport", {})["total"]) == 1 and frache.run("retention", {"nb": 0}) == 0 and frache.run("oublie", {"cle": "k"}) == true
'@
$DocMd = @'
# SoundMem (soundmemkit) - kit 702/800, volet 8 lot 1, socle v6.0. Resume : memoire de sons : empreintes courtes declarees (duree, intensite)
- empreinte/lit/cherche_criteres (duree et intensite bornes), oublie, retention plafonnee, eviction a plafond 128, rapport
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
		('outils : soundmem_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[SOUNDMEMKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[SOUNDMEMKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[SOUNDMEMKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
