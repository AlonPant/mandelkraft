# ========================================
# Mandelkraft - volet 8 - kit 706/800 - lot 1
# build_mandelkraft_memtagkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : MemTag - fichier : addons/mandelkrafter/ai/core/mem_tag.gd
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
$NomMono = 'build_mandelkraft_memtagkit'
$NomFichierGD = 'mem_tag.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/core'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('mem_tag.md')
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
	Write-Host ('outils : memtag_ops')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[MEMTAGKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[MEMTAGKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[MEMTAGKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name MemTag
extends RefCounted
# Mandelkraft v6.0 - kit 706/800 (volet 8, lot 1)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const CLES_MAX: int = 128
const ETIQUETTES_MAX: int = 16
const TAXONOMIE_MAX: int = 64
const ETIQUETTE_MAX: int = 32
const SUGGESTIONS_MAX: int = 8
const CHEMIN_ETAT: String = "user://mandelkraft/mem_tag_etat.json"
const OUTILS: Array = [{"nom": "memtag_ops", "genre": "process"}]
var _etiquettes: Dictionary = {}
func _taxonomie() -> Array:
	var tous: Array = []
	for cle in _etiquettes.keys():
		for e in _etiquettes[cle]:
			var nom: String = String(e)
			if not tous.has(nom): tous.append(nom)
	return tous
func etiquette(cle: String, liste: Array) -> bool:
	if cle.is_empty() or liste.is_empty(): return false
	if not _etiquettes.has(cle) and _etiquettes.size() >= CLES_MAX: return false
	var actuelles: Array = []
	if _etiquettes.has(cle): actuelles = (_etiquettes[cle] as Array).duplicate()
	var taxonomie: Array = _taxonomie()
	for e in liste:
		var nom: String = String(e).strip_edges().to_lower()
		if nom.is_empty() or nom.length() > ETIQUETTE_MAX: continue
		if actuelles.has(nom): continue
		if actuelles.size() >= ETIQUETTES_MAX: continue
		if not taxonomie.has(nom) and taxonomie.size() >= TAXONOMIE_MAX: continue
		if not taxonomie.has(nom): taxonomie.append(nom)
		actuelles.append(nom)
	if actuelles.is_empty(): return false
	_etiquettes[cle] = actuelles
	emit_signal("change", "etiquette", cle)
	return true
func retire(cle: String, nom: String) -> bool:
	if not _etiquettes.has(cle): return false
	var nom_bas: String = nom.to_lower()
	var actuelles: Array = _etiquettes[cle]
	if not actuelles.has(nom_bas): return false
	actuelles.erase(nom_bas)
	if actuelles.is_empty(): _etiquettes.erase(cle)
	emit_signal("change", "retire", cle)
	return true
func filtre(nom: String) -> Array:
	var resultats: Array = []
	var nom_bas: String = nom.to_lower()
	for cle in _etiquettes.keys():
		if (_etiquettes[cle] as Array).has(nom_bas): resultats.append(String(cle))
	return resultats
func cles_etiquettes(cle: String) -> Array:
	if not _etiquettes.has(cle): return []
	return (_etiquettes[cle] as Array).duplicate()
func suggere(cle: String) -> Array:
	var compte: Dictionary = {}
	for autre in _etiquettes.keys():
		if String(autre) == cle: continue
		for e in _etiquettes[autre]:
			var nom: String = String(e)
			compte[nom] = int(compte.get(nom, 0)) + 1
	var triees: Array = []
	for nom in compte.keys(): triees.append({"nom": String(nom), "n": int(compte[nom])})
	triees.sort_custom(func(a, b): return int(a["n"]) > int(b["n"]))
	var resultats: Array = []
	for i in range(triees.size()):
		if resultats.size() >= SUGGESTIONS_MAX: break
		resultats.append(String(triees[i]["nom"]))
	return resultats
func repartition() -> Dictionary:
	var compte: Dictionary = {}
	for cle in _etiquettes.keys():
		for e in _etiquettes[cle]:
			var nom: String = String(e)
			compte[nom] = int(compte.get(nom, 0)) + 1
	return compte
func rapport() -> Dictionary:
	var total: int = 0
	for cle in _etiquettes.keys(): total = total + (_etiquettes[cle] as Array).size()
	return {"cles": _etiquettes.size(), "plafond_cles": CLES_MAX, "taxonomie": _taxonomie().size(), "plafond_taxonomie": TAXONOMIE_MAX, "etiquettes_total": total}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "etiquettes": _etiquettes}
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
	if not (donnees is Dictionary) or not donnees.has("etiquettes"): return 0
	var etat: Dictionary = donnees["etiquettes"]
	if etat.size() > CLES_MAX: return 0
	for cle in etat.keys():
		if not (etat[cle] is Array): return 0
	_etiquettes = etat
	return _etiquettes.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "memtag_ops", "genre": "process", "usage": "outil memtag_ops"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["etiquette", "retire", "filtre", "cles_etiquettes", "suggere", "repartition", "rapport", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func memtag_ops_outil(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	if action == "etiquette":
		var fait: bool = etiquette(String(args.get("cle", "")), args.get("liste", []))
		return {"ok": fait, "resultat": fait, "error": ""}
	if action == "filtre":
		var trouves: Array = filtre(String(args.get("nom", "")))
		return {"ok": true, "resultat": trouves, "error": ""}
	return {"ok": false, "resultat": null, "error": "action inconnue"}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"repartition": repartition, "rapport": rapport, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "etiquette": return etiquette(String(args.get("cle", "")), args.get("liste", []))
	if action == "retire": return retire(String(args.get("cle", "")), String(args.get("nom", "")))
	if action == "filtre": return filtre(String(args.get("nom", "")))
	if action == "cles_etiquettes": return cles_etiquettes(String(args.get("cle", "")))
	if action == "suggere": return suggere(String(args.get("cle", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"memtag_ops":
			return memtag_ops_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_etiquette", "test_retire", "test_filtre", "test_suggere", "test_repartition", "test_plafonds", "test_persistence", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_etiquette() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.etiquette("souvenir_a", ["travail", "Urgent "]) and not frache.etiquette("", ["x"]) and not frache.etiquette("souvenir_b", [])
	var ok_cles: bool = frache.cles_etiquettes("souvenir_a").size() == 2 and frache.cles_etiquettes("souvenir_a").has("urgent")
	ok = ok and ok_cles and frache.etiquette("souvenir_a", ["TRAVAIL"]) and frache.cles_etiquettes("souvenir_a").size() == 2
	ok = ok and not frache.etiquette("souvenir_c", ["x".repeat(ETIQUETTE_MAX + 1)])
	return ok and frache.cles_etiquettes("absente").is_empty()
func test_retire() -> bool:
	var frache = get_script().new()
	frache.etiquette("a", ["un", "deux"])
	var ok: bool = frache.retire("a", "un") and frache.cles_etiquettes("a").size() == 1
	ok = ok and not frache.retire("a", "inconnue") and frache.retire("a", "deux")
	return ok and frache.cles_etiquettes("a").is_empty() and not frache.retire("a", "un") and not frache.retire("absente", "un")
func test_filtre() -> bool:
	var frache = get_script().new()
	frache.etiquette("a", ["travail"])
	frache.etiquette("b", ["travail", "maison"])
	frache.etiquette("c", ["maison"])
	var ok: bool = frache.filtre("travail").size() == 2 and frache.filtre("TRAVAIL").size() == 2 and frache.filtre("maison").size() == 2
	return ok and frache.filtre("inconnue").is_empty() and frache.filtre("").is_empty()
func test_suggere() -> bool:
	var frache = get_script().new()
	frache.etiquette("a", ["travail", "rapide"])
	frache.etiquette("b", ["travail"])
	frache.etiquette("c", ["travail", "maison"])
	var suggestions: Array = frache.suggere("a")
	var ok: bool = suggestions.size() >= 1 and String(suggestions[0]) == "travail"
	ok = ok and suggestions.has("maison") and suggestions.has("rapide")
	return ok and frache.suggere("absente").size() == 3 and frache.suggere("").size() == 3
func test_repartition() -> bool:
	var frache = get_script().new()
	frache.etiquette("a", ["travail"])
	frache.etiquette("b", ["travail", "maison"])
	var rep: Dictionary = frache.repartition()
	var ok: bool = int(rep["travail"]) == 2 and int(rep["maison"]) == 1 and rep.size() == 2
	var r: Dictionary = frache.rapport()
	return ok and int(r["cles"]) == 2 and int(r["etiquettes_total"]) == 3 and int(r["taxonomie"]) == 2
func test_plafonds() -> bool:
	var frache = get_script().new()
	var longue: Array = []
	for i in range(ETIQUETTES_MAX + 4): longue.append("tag" + str(i))
	var ok: bool = frache.etiquette("a", longue) and frache.cles_etiquettes("a").size() == ETIQUETTES_MAX
	for i in range(CLES_MAX):
		if not frache.etiquette("cle" + str(i), ["t" + str(i % TAXONOMIE_MAX)]):
			return false
	ok = ok and int(frache.rapport()["cles"]) == CLES_MAX and not frache.etiquette("trop", ["nouveau"])
	return ok and frache.etiquette("cle0", ["tag0"]) and int(frache.rapport()["cles"]) == CLES_MAX
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.etiquette("persiste", ["travail", "urgent"])
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and autre.cles_etiquettes("persiste").size() == 2 and autre.filtre("urgent").size() == 1 and autre.charge_etat() == 1
func test_run() -> bool:
	var frache = get_script().new()
	var r = frache.run("memtag_ops", {"action": "etiquette", "cle": "k", "liste": ["alpha"]})
	var ok: bool = (r is Dictionary) and bool(r["ok"])
	var c = frache.run("memtag_ops", {"action": "filtre", "nom": "alpha"})
	ok = ok and (c is Dictionary) and (c["resultat"] is Array) and c["resultat"].size() == 1
	var mauvais = frache.run("memtag_ops", {"action": "inconnue"})
	ok = ok and (mauvais is Dictionary) and not bool(mauvais["ok"]) and frache.run("memtag_ops", {}).has("error")
	var noms: Array = frache.actions_disponibles()
	ok = ok and noms.has("etiquette") and noms.has(String(OUTILS[0]["nom"])) and frache.run("version", {}) == "6.0" and not frache.aide().is_empty()
	return ok and int(frache.run("rapport", {})["cles"]) == 1 and frache.run("retire", {"cle": "k", "nom": "alpha"}) == true and int(frache.run("rapport", {})["cles"]) == 0
'@
$DocMd = @'
# MemTag (memtagkit) - kit 706/800, volet 8 lot 1, socle v6.0. Resume : etiquettes de souvenirs : taxonomie declaree (themes, types, projets)
- etiquette (normalisee minuscule), retire, filtre, cles_etiquettes, suggere par frequence, repartition, plafonds 128 cles / 64 tags, rapport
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
		('outils : memtag_ops')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[MEMTAGKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[MEMTAGKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[MEMTAGKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
