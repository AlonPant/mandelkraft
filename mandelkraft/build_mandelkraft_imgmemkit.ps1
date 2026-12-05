# ========================================
# Mandelkraft - volet 8 - kit 701/800 - lot 1
# build_mandelkraft_imgmemkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : ImgMem - fichier : addons/mandelkrafter/ai/core/img_mem.gd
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
$NomMono = 'build_mandelkraft_imgmemkit'
$NomFichierGD = 'img_mem.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('img_mem.md')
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
	Write-Host ('outils : imgmem_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[IMGMEMKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[IMGMEMKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[IMGMEMKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name ImgMem
extends RefCounted
# Mandelkraft v6.0 - kit 701/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const VIGNETTES_MAX: int = 128
const DESCRIPTION_MAX: int = 256
const CHERCHE_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/img_mem_etat.json"
const OUTILS: Array = [{"nom": "imgmem_ops", "genre": "process"}]
var _vignettes: Dictionary = {}
var _nb_depots: int = 0
var _nb_evictions: int = 0
func depose(cle: String, largeur: int, hauteur: int, description: String) -> bool:
	if cle.is_empty() or largeur <= 0 or hauteur <= 0: return false
	if description.length() > DESCRIPTION_MAX: return false
	if not _vignettes.has(cle) and _vignettes.size() >= VIGNETTES_MAX: _evince()
	_vignettes[cle] = {"largeur": largeur, "hauteur": hauteur, "description": description.strip_edges(), "ms": Time.get_ticks_msec(), "hits": 0}
	_nb_depots = _nb_depots + 1
	emit_signal("change", "depose", cle)
	return true
func _evince() -> void:
	var cible: String = ""
	var meilleur: int = -1
	for cle in _vignettes.keys():
		var v: Dictionary = _vignettes[cle]
		var score: int = int(v["hits"]) * 1000000000 + int(v["ms"])
		if meilleur < 0 or score < meilleur: meilleur = score; cible = String(cle)
	if cible != "":
		_vignettes.erase(cible)
		_nb_evictions = _nb_evictions + 1
		emit_signal("change", "evince", cible)
func lit(cle: String):
	if not _vignettes.has(cle): return null
	var v: Dictionary = _vignettes[cle]
	v["hits"] = int(v["hits"]) + 1
	return v.duplicate(true)
func cherche(motif: String) -> Array:
	var resultats: Array = []
	if motif.is_empty(): return resultats
	var motif_bas: String = motif.to_lower()
	for cle in _vignettes.keys():
		if resultats.size() >= CHERCHE_MAX: break
		if String(_vignettes[cle]["description"]).to_lower().find(motif_bas) >= 0: resultats.append(String(cle))
	return resultats
func oublie(cle: String) -> bool:
	if not _vignettes.has(cle): return false
	_vignettes.erase(cle)
	emit_signal("change", "oublie", cle)
	return true
func retention(nb: int) -> int:
	if nb < 0 or nb >= _vignettes.size(): return 0
	var triees: Array = []
	for cle in _vignettes.keys(): triees.append({"cle": String(cle), "ms": int(_vignettes[cle]["ms"])})
	triees.sort_custom(func(a, b): return int(a["ms"]) > int(b["ms"]))
	var gardees: Dictionary = {}
	for i in range(nb): gardees[triees[i]["cle"]] = true
	var cles: Array = _vignettes.keys()
	var evincees: int = 0
	for cle in cles:
		if not gardees.has(String(cle)):
			_vignettes.erase(cle)
			evincees = evincees + 1
	_nb_evictions = _nb_evictions + evincees
	return evincees
func rapport() -> Dictionary:
	var somme_desc: int = 0
	for cle in _vignettes.keys(): somme_desc = somme_desc + String(_vignettes[cle]["description"]).length()
	var moyenne: int = 0
	if _vignettes.size() > 0: moyenne = somme_desc / _vignettes.size()
	return {"total": _vignettes.size(), "plafond": VIGNETTES_MAX, "depots": _nb_depots, "evictions": _nb_evictions, "description_moyenne": moyenne}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "total": _vignettes.size(), "vignettes": _vignettes}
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
	if not (donnees is Dictionary) or not donnees.has("vignettes"): return 0
	var etat: Dictionary = donnees["vignettes"]
	if etat.size() > VIGNETTES_MAX: return 0
	_vignettes = etat
	return _vignettes.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "imgmem_ops", "genre": "process", "usage": "outil imgmem_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["depose", "lit", "cherche", "oublie", "retention", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func imgmem_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "depose":
		var fait: bool = depose(String(args.get("cle", "")), int(args.get("largeur", 0)), int(args.get("hauteur", 0)), String(args.get("description", "")))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "cherche":
		var trouves: Array = cherche(String(args.get("motif", "")))
		return {"ok": true, "resultat": trouves, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "depose": return depose(String(args.get("cle", "")), int(args.get("largeur", 0)), int(args.get("hauteur", 0)), String(args.get("description", "")))
	if action == "lit": return lit(String(args.get("cle", "")))
	if action == "cherche": return cherche(String(args.get("motif", "")))
	if action == "oublie": return oublie(String(args.get("cle", "")))
	if action == "retention": return retention(int(args.get("nb", 0)))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"imgmem_ops":
			return imgmem_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_depose", "test_recherche", "test_retention", "test_eviction", "test_rapport", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_depose() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.depose("img_a", 32, 32, "bouton rond bleu") and not frache.depose("", 32, 32, "x") and not frache.depose("img_b", 0, 32, "x")
	ok = ok and not frache.depose("img_c", 32, 32, "x".repeat(DESCRIPTION_MAX + 1))
	var v = frache.lit("img_a")
	ok = ok and (v is Dictionary) and int(v["largeur"]) == 32 and String(v["description"]) == "bouton rond bleu"
	return ok and frache.lit("absente") == null and int(v["hits"]) == 1
func test_recherche() -> bool:
	var frache = get_script().new()
	frache.depose("a", 8, 8, "fenetre principale")
	frache.depose("b", 8, 8, "bouton quitter")
	var ok: bool = frache.cherche("FENETRE").size() == 1 and String(frache.cherche("fenetre")[0]) == "a"
	ok = ok and frache.cherche("").is_empty() and frache.cherche("zz").is_empty()
	return ok and frache.oublie("b") and not frache.oublie("b") and frache.cherche("bouton").is_empty()
func test_retention() -> bool:
	var frache = get_script().new()
	for i in range(6): frache.depose("k" + str(i), 4, 4, "desc " + str(i))
	var evincees: int = frache.retention(2)
	return evincees == 4 and int(frache.rapport()["total"]) == 2 and frache.retention(0) == 2 and int(frache.rapport()["total"]) == 0
func test_eviction() -> bool:
	var frache = get_script().new()
	for i in range(VIGNETTES_MAX): frache.depose("k" + str(i), 4, 4, "d" + str(i))
	var ok: bool = int(frache.rapport()["total"]) == VIGNETTES_MAX and frache.depose("nouvelle", 4, 4, "n")
	return ok and int(frache.rapport()["total"]) == VIGNETTES_MAX and int(frache.rapport()["evictions"]) == 1 and frache.lit("k0") == null
func test_rapport() -> bool:
	var frache = get_script().new()
	frache.depose("a", 8, 8, "abcd")
	var r: Dictionary = frache.rapport()
	return int(r["total"]) == 1 and int(r["plafond"]) == VIGNETTES_MAX and int(r["depots"]) == 1 and int(r["evictions"]) == 0 and int(r["description_moyenne"]) == 4
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.depose("persiste", 16, 16, "epingle")
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	var v = autre.lit("persiste")
	return n == 1 and (v is Dictionary) and String(v["description"]) == "epingle" and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("imgmem_ops", {"action": "depose", "cle": "k", "largeur": 8, "hauteur": 8, "description": "test"})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("imgmem_ops", {"action": "cherche", "motif": "test"})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 1
	var mauvais = frache.run("imgmem_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("imgmem_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("depose") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and int(frache.run("rapport", {})["total"]) == 1 and frache.run("retention", {"nb": 0}) == 0 and frache.run("oublie", {"cle": "k"}) == true
'@
$DocMd = @'
# ImgMem (imgmemkit) - kit 701/800, volet 8 lot 1, socle v6.0. Resume : memoire d'images : vignettes plafonnees des images traitees
- depose/lit/cherche par description declaree, oublie, retention par fraicheur, eviction a plafond 128, rapport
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
		('outils : imgmem_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[IMGMEMKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[IMGMEMKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[IMGMEMKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
