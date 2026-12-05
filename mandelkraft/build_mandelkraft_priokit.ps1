# ========================================
# Mandelkraft - volet 1 - kit 82/100 - lot 9
# build_mandelkraft_priokit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : PrioQueue - fichier : addons/mandelkrafter/ai/core/prio_queue.gd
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
$NomMono = 'build_mandelkraft_priokit'
$NomFichierGD = 'prio_queue.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('prio_queue.md')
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
	Write-Host ('outils : prioqueue_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[PRIOKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[PRIOKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[PRIOKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name PrioQueue
extends RefCounted
# Mandelkraft v6.0 - kit 82/100 (volet 1, lot 9)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const PLAFOND_MAX: int = 256
const CHEMIN_ETAT: String = "user://mandelkraft/prio_queue_etat.json"
const OUTILS: Array = [{"nom": "prioqueue_ops", "genre": "process"}]
var _tas: Array = []
var _mode: String = "min"
var _seq: int = 0
var _refus: int = 0
func _avant(a: Dictionary, b: Dictionary) -> bool:
	if _mode == "max": return int(a["p"]) > int(b["p"]) or (int(a["p"]) == int(b["p"]) and int(a["s"]) < int(b["s"]))
	return int(a["p"]) < int(b["p"]) or (int(a["p"]) == int(b["p"]) and int(a["s"]) < int(b["s"]))
func _echange(i: int, j: int) -> void:
	var tmp: Dictionary = _tas[i]
	_tas[i] = _tas[j]
	_tas[j] = tmp
func _montre(i: int) -> void:
	var courant: int = i
	while courant > 0:
		var parent: int = (courant - 1) / 2
		if _avant(_tas[courant], _tas[parent]):
			_echange(courant, parent)
			courant = parent
		else:
			break
func _descend(i: int) -> void:
	var courant: int = i
	while true:
		var gauche: int = courant * 2 + 1
		var droite: int = gauche + 1
		var meilleur: int = courant
		if gauche < _tas.size() and _avant(_tas[gauche], _tas[meilleur]): meilleur = gauche
		if droite < _tas.size() and _avant(_tas[droite], _tas[meilleur]): meilleur = droite
		if meilleur == courant: break
		_echange(courant, meilleur)
		courant = meilleur
func set_comparateur(mode: String) -> bool:
	if mode != "min" and mode != "max": return false
	_mode = mode
	_repare()
	emit_signal("change", "comparateur", mode)
	return true
func _repare() -> void:
	var copie: Array = _tas
	_tas = []
	for entree in copie:
		_tas.append(entree)
	for i in range(_tas.size() / 2, -1, -1):
		_descend(i)
func push(valeur, priorite: int = 0) -> bool:
	if _tas.size() >= PLAFOND_MAX:
		_refus = _refus + 1
		emit_signal("change", "refus", "plafond")
		return false
	_tas.append({"v": valeur, "p": priorite, "s": _seq})
	_seq = _seq + 1
	_montre(_tas.size() - 1)
	emit_signal("change", "push", str(valeur))
	return true
func pop():
	if _tas.is_empty(): return null
	var racine: Dictionary = _tas[0]
	var dernier: Dictionary = _tas[_tas.size() - 1]
	_tas[_tas.size() - 1] = racine
	_tas[0] = dernier
	_tas.pop_back()
	if not _tas.is_empty(): _descend(0)
	emit_signal("change", "pop", str(racine["v"]))
	return racine["v"]
func maj(valeur, priorite: int) -> bool:
	var indice: int = -1
	for i in range(_tas.size()):
		if _tas[i]["v"] == valeur:
			indice = i
			break
	if indice < 0: return false
	var ancienne: int = int(_tas[indice]["p"])
	_tas[indice]["p"] = priorite
	if priorite < ancienne and _mode == "min": _montre(indice)
	elif priorite > ancienne and _mode == "max": _montre(indice)
	else: _descend(indice)
	emit_signal("change", "maj", str(valeur))
	return true
func contient(valeur) -> bool:
	for entree in _tas:
		if entree["v"] == valeur: return true
	return false
func taille() -> int: return _tas.size()
func est_vide() -> bool: return _tas.is_empty()
func regarder():
	if _tas.is_empty(): return null
	return _tas[0]["v"]
func vers_liste() -> Array:
	var copie: Array = _tas.duplicate(true)
	var sortie: Array = []
	while not copie.is_empty():
		var meilleur: int = 0
		for i in range(copie.size()):
			if _avant(copie[i], copie[meilleur]): meilleur = i
		sortie.append(copie[meilleur]["v"])
		copie.remove_at(meilleur)
	return sortie
func stats() -> Dictionary:
	return {"taille": _tas.size(), "plafond": PLAFOND_MAX, "mode": _mode, "refus": _refus, "version": VERSION}
func prioqueue_ops(arguments: Dictionary) -> Dictionary:
	var operation: String = String(arguments.get("operation", ""))
	if operation == "push": return {"ok": push(arguments.get("valeur", null), int(arguments.get("priorite", 0)))}
	if operation == "pop": return {"ok": true, "resultat": pop()}
	if operation == "maj": return {"ok": maj(arguments.get("valeur", null), int(arguments.get("priorite", 0)))}
	if operation == "liste": return {"ok": true, "resultat": vers_liste()}
	if operation == "stats": return {"ok": true, "resultat": stats()}
	return {"ok": false, "error": "operation inconnue : " + operation}
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "prioqueue_ops", "genre": "process", "usage": "outil prioqueue_ops : push, pop, maj, liste, stats"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["push", "pop", "maj", "contient", "taille", "est_vide", "regarder", "vers_liste", "set_comparateur", "stats", "aide", "version", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"taille": taille, "est_vide": est_vide, "regarder": regarder, "vers_liste": vers_liste, "stats": stats, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "push": return push(args.get("valeur", null), int(args.get("priorite", 0)))
	if action == "pop": return pop()
	if action == "maj": return maj(args.get("valeur", null), int(args.get("priorite", 0)))
	if action == "contient": return contient(args.get("valeur", null))
	if action == "set_comparateur": return set_comparateur(String(args.get("mode", "min")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"prioqueue_ops":
			return prioqueue_ops(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_push_pop", "test_ordre_min", "test_comparateur_max", "test_maj_prio", "test_plafond", "test_drain", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_push_pop() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.est_vide() and frache.pop() == null and frache.regarder() == null
	ok = ok and frache.push("a", 5) and frache.push("b", 1) and frache.taille() == 2 and String(frache.regarder()) == "b"
	return ok and String(frache.pop()) == "b" and String(frache.pop()) == "a" and frache.est_vide()
func test_ordre_min() -> bool:
	var frache = get_script().new()
	for couple in [[9, "i"], [3, "c"], [7, "g"], [1, "a"], [5, "e"]]:
		if not frache.push(couple[1], couple[0]):
			return false
	var sortie: Array = frache.vers_liste()
	var attendu: Array = ["a", "c", "e", "g", "i"]
	return sortie == attendu and int(frache.stats()["taille"]) == 5
func test_comparateur_max() -> bool:
	var frache = get_script().new()
	if not frache.set_comparateur("max"):
		return false
	frache.push("a", 1)
	frache.push("b", 9)
	frache.push("c", 5)
	var ok: bool = String(frache.regarder()) == "b" and frache.vers_liste() == ["b", "c", "a"]
	return ok and not frache.set_comparateur("zip") and String(frache.stats()["mode"]) == "max"
func test_maj_prio() -> bool:
	var frache = get_script().new()
	frache.push("a", 5)
	frache.push("b", 2)
	var ok: bool = frache.maj("a", 1) and String(frache.regarder()) == "a" and frache.maj("a", 8) and String(frache.regarder()) == "b"
	return ok and not frache.maj("inconnu", 1) and frache.contient("b") and not frache.contient("inconnu")
func test_plafond() -> bool:
	var frache = get_script().new()
	var ok: bool = true
	for i in range(PLAFOND_MAX):
		ok = ok and frache.push(i, i)
	if not ok:
		return false
	ok = not frache.push("trop", 1) and frache.taille() == PLAFOND_MAX and int(frache.stats()["refus"]) == 1
	return ok and frache.pop() == 0 and frache.push("libre", 0) and frache.taille() == PLAFOND_MAX
func test_drain() -> bool:
	var frache = get_script().new()
	for i in range(20):
		frache.push(i, (i * 7) % 13)
	var precedente: int = -1
	var ok: bool = true
	while not frache.est_vide():
		var courant: int = int(frache.pop())
		if courant < precedente:
			return false
		precedente = courant
	return ok and frache.vers_liste().is_empty() and frache.taille() == 0
func test_run() -> bool:
	var frache = get_script().new()
	var p: Dictionary = frache.run("prioqueue_ops", {"operation": "push", "valeur": "x", "priorite": 3})
	var o: Dictionary = frache.run("prioqueue_ops", {"operation": "pop"})
	var ok: bool = bool(p["ok"]) and bool(o["ok"]) and String(o["resultat"]) == "x"
	var inconnu: Dictionary = frache.run("prioqueue_ops", {"operation": "zzz"})
	ok = ok and not bool(inconnu["ok"]) and frache.run("version", {}) == "6.0" and frache.actions_disponibles().has("prioqueue_ops") and not frache.aide().is_empty()
	return ok and frache.run("inconnu", {}) == null
'@
$DocMd = @'
# PrioQueue (priokit) - kit 82/100, volet 1 lot 9, socle v6.0. Resume : file de priorite binaire push/pop O(log n)
- comparateur min/max parametrable, maj de priorite, plafond 256, drain trie, stats, refus journalises
- Outil : prioqueue_ops (push, pop, maj, liste, stats) ; commande /prio ; tests self_test (7 points)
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
		('outils : prioqueue_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[PRIOKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[PRIOKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[PRIOKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
