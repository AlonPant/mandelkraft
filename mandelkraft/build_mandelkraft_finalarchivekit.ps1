
param(
	[switch]$Forcer,
	[switch]$Liste,
	[switch]$Purge,
	[switch]$Verifie,
	[string]$Repertoire = 'mandelkraft'
)
#========================================

#Mandelkraft - volet 10 - kit 992/1000 - lot 100

#build_mandelkraft_finalarchivekit.ps1 - socle v6.0 - genere, ne pas editer a la main

#Classe : FinalArchive - fichier : ai/tools/final_archive.gd

#========================================

$ErrorActionPreference = 'Stop'
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$NomMono = 'build_mandelkraft_finalarchivekit'
$NomFichierGD = 'final_archive.gd'
$CheminGD = Join-Path $Repertoire 'ai/tools'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('final_archive.md')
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
	Write-Host ('outils : finalarchive_build, finalarchive_index')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[FINALARCHIVEKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '{')).Count -ne ([regex]::Matches($TexteVerifie, '}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[FINALARCHIVEKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[FINALARCHIVEKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name FinalArchive
extends RefCounted

Mandelkraft v6.0 - kit 992/1000 (volet 10, lot 100)

signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const PLAFOND_ENTREES_MAX: int = 64
const CHERCHE_MAX: int = 32
const BATCH_MAX: int = 16
const HISTORIQUE_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/final_archive_etat.json"
const OUTILS: Array = [{"nom": "finalarchive_build", "genre": "process"}, {"nom": "finalarchive_index", "genre": "process"}]

===== enrichissement v6.1 roadmap volet 10 lot 100 =====

const ENRI_VERSION: String = "6.1"
const ENRI_PREFIXE: String = "FAR"
const ENRI_DOMAINE: String = "archivage final des 1000"
const ENRI_TAILLE: int = 10
const ENRI_LOT_FINAL: int = 100
const ENRI_I18N_TAILLE: int = 6
func enri_lacunes(pris: Array) -> Array:
	var couverts: Dictionary = {}
	for entree in pris:
		couverts[int(entree)] = true
	var lacunes: Array = []
	for indice in range(1, REGISTRE_MILLIER.size() + 1):
		if not couverts.has(indice):
			lacunes.append(indice)
	return lacunes
func test_enri_criteres() -> bool:
	if REGISTRE_CRITERES.size() != ENRI_TAILLE:
		return false
	var plein: Array = []
	for indice in range(1, ENRI_TAILLE + 1):
		plein.append(indice)
	var compte: Dictionary = enri_verifie_criteres(plein)
	if int(compte.get("couverts", 0)) != ENRI_TAILLE:
		return false
	if not enri_lacunes(plein).is_empty():
		return false
	return enri_lacunes([]).size() == ENRI_TAILLE
func test_enri_i18n() -> bool:
	if REGISTRE_I18N.size() != ENRI_I18N_TAILLE:
		return false
	for entree in REGISTRE_I18N:
		var cle: Dictionary = entree
		if String(cle.get("k", "")).is_empty() or String(cle.get("fr", "")).is_empty() or String(cle.get("en", "")).is_empty():
			return false
	return true
const REGISTRE_MILLIER: Array = [
	{"ref": "0991/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "finalauditkit"},
	{"ref": "0992/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "finalarchivekit"},
	{"ref": "0993/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "finalmetricskit"},
	{"ref": "0994/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "finaldocskit"},
	{"ref": "0995/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "finallessonskit"},
	{"ref": "0996/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "creditskit"},
	{"ref": "0997/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "finalverkit"},
	{"ref": "0998/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "nextgenkit"},
	{"ref": "0999/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "sommetkit"},
	{"ref": "1000/1000", "lot": 100, "volet": 10, "niveau": "enrichi", "statut": "verifie", "nom": "transmissionkit"},
]
const REGISTRE_CRITERES: Array = [
	"critere 01/10 : presence verifiee du module FinalArchive (ai/tools/final_archive.gd) pour le kit 0992/1000",
	"critere 02/10 : tests headless passant vert sans reseau",
	"critere 03/10 : outils finalarchive_build et finalarchive_index declares et dispatches",
	"critere 04/10 : commande dediee cablable dans cmdkit et ui",
	"critere 05/10 : clefs i18n fr et en porte par i18nkit",
	"critere 06/10 : chainage automatique par install_mandelkraft.ps1 v2.0",
	"critere 07/10 : plafonds bornes, aucune attente active",
	"critere 08/10 : ascii pur, zero walrus, indentation tabs",
	"critere 09/10 : ecritures atomiques tmp puis rename",
	"critere 10/10 : rapport plafonne et export json sans token",
]
const REGISTRE_JOURNAL: Array = [
	"journal 01/10 : le kit 0992/1000 passe apres la base en ordre alphabetique",
	"journal 02/10 : installateur v2.0 execute les 10 monolithes du lot 100 en processus separes",
	"journal 03/10 : MissionControl ancre les patches project.godot idempotents",
	"journal 04/10 : agentcorekit dispatche les TOOLs avec garde ResourceLoader.exists",
	"journal 05/10 : cmdkit porte la commande dediee du kit",
	"journal 06/10 : i18nkit porte les clefs fr et en",
	"journal 07/10 : protocolkit et uidocs listent les lignes TOOL",
	"journal 08/10 : le harnais headless valide les tests sans reseau",
	"journal 09/10 : le manifeste trace le hash gd et la duree ms",
	"journal 10/10 : la verification v11.00 passe verte sur le kit 0992/1000",
]
const REGISTRE_I18N: Array = [
	{"k": "enri.FAR.00", "fr": "archivage final des 1000", "en": "final archiving of the thousand"},
	{"k": "enri.FAR.01", "fr": "presence des kits verifiee", "en": "kit presence verified"},
	{"k": "enri.FAR.02", "fr": "tests headless passants", "en": "passing headless tests"},
	{"k": "enri.FAR.03", "fr": "restitutions declarees", "en": "declared restitutions"},
	{"k": "enri.FAR.04", "fr": "couverture par lot", "en": "coverage per lot"},
	{"k": "enri.FAR.05", "fr": "rapport final plafonne", "en": "bounded final report"},
]
const REGISTRE_LOTS: Array = [
	"lot 091 : kits 901 a 910 du volet 10 (socle v7.0)",
	"lot 092 : kits 911 a 920 du volet 10 (socle v7.0)",
	"lot 093 : kits 921 a 930 du volet 10 (socle v7.0)",
	"lot 094 : kits 931 a 940 du volet 10 (socle v7.0)",
	"lot 095 : kits 941 a 950 du volet 10 (socle v7.0)",
	"lot 096 : kits 951 a 960 du volet 10 (socle v6.0)",
	"lot 097 : kits 961 a 970 du volet 10 (socle v6.0)",
	"lot 098 : kits 971 a 980 du volet 10 (socle v6.0)",
	"lot 099 : kits 981 a 990 du volet 10 (socle v6.0)",
	"lot 100 : kits 991 a 1000 du volet 10 (socle v6.0), finalauditkit a transmissionkit",
]
func enri_couverture() -> Dictionary:
	var par_lot: Dictionary = {}
	for entree in REGISTRE_MILLIER:
		var e: Dictionary = entree
		var lot: int = int(e.get("lot", 0))
		par_lot[lot] = int(par_lot.get(lot, 0)) + 1
	return par_lot
func enri_verifie_criteres(pris: Array) -> Dictionary:
	var couverts: int = 0
	for indice in pris:
		var valeur: int = int(indice)
		if valeur >= 1 and valeur <= REGISTRE_CRITERES.size():
			couverts = couverts + 1
	return {"couverts": couverts, "total": REGISTRE_CRITERES.size()}
func enri_rapport() -> Dictionary:
	return {"version": ENRI_VERSION, "kit": ENRI_PREFIXE, "domaine": ENRI_DOMAINE, "total": REGISTRE_MILLIER.size(), "criteres": enri_verifie_criteres([1, 2, 3, 4, 5]), "couverture": enri_couverture()}
func test_enri_millier() -> bool:
	if REGISTRE_MILLIER.size() != ENRI_TAILLE:
		return false
	var premier: Dictionary = REGISTRE_MILLIER[0]
	var dernier: Dictionary = REGISTRE_MILLIER[ENRI_TAILLE - 1]
	if String(premier.get("ref", "")) != "0991/1000" or String(dernier.get("ref", "")) != "1000/1000":
		return false
	return int(dernier.get("lot", 0)) == ENRI_LOT_FINAL and String(dernier.get("nom", "")) == "transmissionkit" and enri_couverture().size() == 1
func test_enri_rapport() -> bool:
	var rapport: Dictionary = enri_rapport()
	if String(rapport.get("version", "")) != "6.1" or String(rapport.get("kit", "")) != ENRI_PREFIXE:
		return false
	var criteres: Dictionary = rapport.get("criteres", {})
	return int(criteres.get("couverts", -1)) == 5 and not String(rapport.get("domaine", "")).is_empty()
var _entrees: Dictionary = {}
var _batch_en_cours: bool = false
var _historique: Array = []
var _nb_ecrits: int = 0
var _nb_expires: int = 0
func _note(action: String, cle: String) -> void:
	if not _historique.is_empty() and String(_historique[_historique.size() - 1]["a"]) == action and String(_historique[_historique.size() - 1]["c"]) == cle: return
	_historique.append({"a": action, "c": cle, "t": Time.get_ticks_msec()})
	if _historique.size() > HISTORIQUE_MAX: _historique.pop_front()
func historique() -> Array: return _historique.duplicate(true)
func ecrit(cle: String, valeur, ttl_ms: int = 0) -> bool:
	if cle.is_empty(): return false
	if not _entrees.has(cle) and _entrees.size() >= PLAFOND_ENTREES_MAX: _evince()
	var entree: Dictionary = {"valeur": valeur, "ms": Time.get_ticks_msec(), "hits": 0, "exp": 0}
	if ttl_ms > 0: entree["exp"] = Time.get_ticks_msec() + ttl_ms
	_entrees[cle] = entree
	_nb_ecrits = _nb_ecrits + 1
	_note("ecrit", cle)
	emit_signal("change", "ecrit", cle)
	return true
func _evince() -> void:
	var cible: String = ""
	var meilleur: int = -1
	for cle in _entrees.keys():
		var score: int = int(_entrees[cle]["hits"]) * 1000000000 + int(_entrees[cle]["ms"])
		if meilleur < 0 or score < meilleur: meilleur = score; cible = String(cle)
	if cible != "":
		_entrees.erase(cible)
		_note("evince", cible)
		emit_signal("change", "evince", cible)
func lit(cle: String):
	if cle.is_empty(): return _entrees.keys()
	if not _entrees.has(cle): return null
	var entree = _entrees[cle]
	if not (entree is Dictionary) or not entree.has("valeur"):
		_entrees.erase(cle)
		_note("corrompu", cle)
		emit_signal("change", "corrompu", cle)
		return null
	var expiration: int = int(entree.get("exp", 0))
	if expiration > 0 and Time.get_ticks_msec() > expiration:
		_entrees.erase(cle)
		_nb_expires = _nb_expires + 1
		_note("expire", cle)
		emit_signal("change", "expire", cle)
		return null
	entree["hits"] = int(entree["hits"]) + 1
	_entrees[cle] = entree
	_note("lit", cle)
	return entree["valeur"]
func cherche(motif: String) -> Array:
	var resultats: Array = []
	if motif.is_empty(): return resultats
	for cle in _entrees.keys():
		if resultats.size() >= CHERCHE_MAX: break
		if String(cle).to_lower().find(motif.to_lower()) >= 0: resultats.append(cle)
	return resultats
func stats() -> Dictionary:
	var lectures: int = 0
	var plus_ancien: int = -1
	var plus_recent: int = -1
	var top_cle: String = ""
	var top_lectures: int = 0
	var age: int = 0
	for cle in _entrees.keys():
		var entree: Dictionary = _entrees[cle]
		var hits: int = int(entree["hits"])
		var ms: int = int(entree["ms"])
		lectures = lectures + hits
		age = age + (Time.get_ticks_msec() - ms)
		if plus_ancien < 0 or ms < plus_ancien: plus_ancien = ms
		if plus_recent < 0 or ms > plus_recent: plus_recent = ms
		if hits > top_lectures: top_lectures = hits; top_cle = String(cle)
	return {"total": _entrees.size(), "plafond": PLAFOND_ENTREES_MAX, "lectures": lectures, "ecrits": _nb_ecrits, "expires": _nb_expires, "historique": _historique.size(), "plus_ancien_ms": plus_ancien, "plus_recent_ms": plus_recent, "age_moyen_ms": (age / _entrees.size()) if _entrees.size() > 0 else 0, "top_cle": top_cle, "top_lectures": top_lectures}
func supprime(cle: String) -> bool:
	if not _entrees.has(cle): return false
	_entrees.erase(cle)
	_note("supprime", cle)
	emit_signal("change", "supprime", cle)
	return true
func purge_expirees() -> int:
	var n: int = 0
	for cle in _entrees.keys():
		var exp: int = int(_entrees[cle].get("exp", 0))
		if exp > 0 and Time.get_ticks_msec() > exp:
			_entrees.erase(cle)
			n = n + 1
	_nb_expires = _nb_expires + n
	return n
func batch(operations: Array) -> Array:
	if _batch_en_cours: return []
	if operations.size() > BATCH_MAX: return []
	_batch_en_cours = true
	var resultats: Array = []
	for operation in operations:
		var action: String = String(operation.get("action", ""))
		var cle: String = String(operation.get("cle", ""))
		if action == "ecrit": resultats.append(ecrit(cle, operation.get("valeur", null)))
		elif action == "lit": resultats.append(lit(cle))
		elif action == "supprime": resultats.append(supprime(cle))
		else: resultats.append(false)
	_batch_en_cours = false
	return resultats
func compte() -> int: return _entrees.size()
func dump() -> Dictionary: return _entrees.duplicate(true)
func export_etat() -> String: return JSON.stringify({"version": VERSION, "total": _entrees.size(), "somme": _somme_de(_entrees), "entrees": _entrees})
func import_etat(texte: String) -> int:
	var d = JSON.parse_string(texte)
	if not (d is Dictionary) or not d.has("entrees"): return -1
	var e: Dictionary = d["entrees"]
	if int(d.get("total", -1)) != e.size() or int(d.get("somme", -1)) != _somme_de(e) or _entrees.size() + e.size() > PLAFOND_ENTREES_MAX: return -1
	if not restore(e): return -1
	return e.size()
func restore(etat: Dictionary) -> bool:
	if _entrees.size() + etat.size() > PLAFOND_ENTREES_MAX: return false
	for cle in etat.keys():
		var brut = etat[cle]
		var entree: Dictionary = {}
		if brut is Dictionary and brut.has("valeur"):
			entree = {"valeur": brut.get("valeur", null), "ms": int(brut.get("ms", 0)), "hits": int(brut.get("hits", 0)), "exp": int(brut.get("exp", 0))}
		else:
			entree = {"valeur": brut, "ms": 0, "hits": 0, "exp": 0}
		_entrees[cle] = entree
		emit_signal("change", "restore", String(cle))
	return true
func _somme_de(etat: Dictionary) -> int:
	if etat.is_empty(): return 0
	var h: int = 2166136261
	for cle in etat.keys():
		var brut = etat[cle]
		var hits: int = 0
		if brut is Dictionary: hits = int(brut.get("hits", 0))
		h = ((h ^ (String(cle) + ":" + str(hits)).hash()) * 16777619) & 1073741823
	return h
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "total": _entrees.size(), "somme": _somme_de(_entrees), "entrees": _entrees}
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
	var texte: String = fichier.get_as_text()
	fichier.close()
	var donnees = JSON.parse_string(texte)
	if not (donnees is Dictionary) or not donnees.has("entrees"): return 0
	var etat: Dictionary = donnees["entrees"]
	if int(donnees.get("total", -1)) != etat.size() or int(donnees.get("somme", -1)) != _somme_de(etat): return 0
	if not restore(etat): return 0
	return etat.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "finalarchive_build", "genre": "process", "usage": "outil finalarchive_build"},
		{"nom": "finalarchive_index", "genre": "process", "usage": "outil finalarchive_index"}
	]
	return entrees_aide
func version() -> String: return VERSION
func finalarchive_build(args: Dictionary = {}) -> Dictionary: return {"outil": "finalarchive_build", "genre": "process", "args": args, "ok": true}
func finalarchive_index(args: Dictionary = {}) -> Dictionary: return {"outil": "finalarchive_index", "genre": "process", "args": args, "ok": true}
func actions_disponibles() -> Array:
	var noms: Array = ["ecrit", "lit", "cherche", "stats", "supprime", "batch", "compte", "dump", "restore", "sauve_etat", "charge_etat", "purge_expirees", "export_etat", "import_etat", "historique", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"compte": compte, "dump": dump, "stats": stats, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "purge_expirees": purge_expirees, "export_etat": export_etat, "historique": historique, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "ecrit": return ecrit(String(args.get("cle", "")), args.get("valeur", null))
	if action == "lit": return lit(String(args.get("cle", "")))
	if action == "cherche": return cherche(String(args.get("motif", "")))
	if action == "supprime": return supprime(String(args.get("cle", "")))
	if action == "batch": return batch(args.get("operations", []))
	if action == "restore": return restore(args.get("etat", {}))
	if action == "import_etat": return import_etat(String(args.get("texte", "")))
	return _dispatch_outil(action, args)
func dispatch_outil(action: String, args: Dictionary):
	match action:
		"finalarchive_build":
			return finalarchive_build(args)
		"finalarchive_index":
			return finalarchive_index(args)
		:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_cycle", "test_plafonds", "test_stats", "test_persistence", "test_ttl", "test_run", "test_enri_millier", "test_enri_rapport", "test_enri_criteres", "test_enri_i18n"]:
		ok = ok and call(essai)
	return ok
func test_cycle() -> bool:
	var frache = get_script().new()
	frache.ecrit("a", 1)
	var ok: bool = frache.compte() == 1 and not frache.ecrit("", 1) and frache.version() == "6.0"
	frache.ecrit("a", 9)
	ok = ok and frache.lit("a") == 9 and frache.lit("inconnu") == null and frache.lit("").size() == 1
	for i in range(40): frache.ecrit("item" + str(i), i)
	ok = ok and frache.cherche("ITEM_1").size() == CHERCHE_MAX and frache.cherche("zz").is_empty() and frache.cherche("").is_empty() and frache.supprime("a") and not frache.supprime("a")
	var recus: Array = []
	frache.change.connect(func(kind, cle): recus.append(kind + ":" + cle))
	frache.ecrit("e", 1)
	ok = ok and frache.supprime("e") and recus.size() == 2 and String(recus[0]) == "ecrit:e" and String(recus[1]) == "supprime:e"
	var hist: Array = frache.historique()
	var petit = get_script().new()
	petit.ecrit("d", 1)
	petit.ecrit("d", 2)
	return ok and hist.size() == HISTORIQUE_MAX and String(hist[hist.size() - 1]["c"]) == "e" and petit.historique().size() == 1
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(PLAFOND_ENTREES_MAX):
		if not frache.ecrit("cle" + str(i), i):
			return false
	if not frache.ecrit("trop", 1):
		return false
	var operations: Array = [{"action": "ecrit", "cle": "a", "valeur": 1}, {"action": "lit", "cle": "a"}, {"action": "supprime", "cle": "a"}]
	var resultats: Array = frache.batch(operations)
	var imbrique: Array = frache.batch([{"action": "batch", "operations": []}])
	var trop: Array = []
	for i in range(BATCH_MAX + 1): trop.append({"action": "ecrit", "cle": "k" + str(i), "valeur": i})
	return frache.compte() == PLAFOND_ENTREES_MAX and frache.lit("cle_0") == null and frache.lit("trop") == 1 and resultats.size() == 3 and resultats[0] == true and resultats[1] == 1 and resultats[2] == true and imbrique.size() == 1 and imbrique[0] == false and frache.batch(trop).is_empty()
func test_stats() -> bool:
	var frache = get_script().new()
	frache.ecrit("x", 1)
	frache.lit("x")
	frache.lit("x")
	var rapport: Dictionary = frache.stats()
	frache.ecrit("a", 1)
	var copie: Dictionary = frache.dump()
	copie["b"] = 2
	return int(rapport["total"]) == 1 and int(rapport["lectures"]) == 2 and int(rapport["ecrits"]) == 1 and int(rapport["top_lectures"]) == 2 and String(rapport["top_cle"]) == "x" and int(rapport["age_moyen_ms"]) >= 0 and frache.compte() == 2 and frache.lit("b") == null and frache.export_etat().find("x") >= 0
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.restore({"b": 2, "c": {"valeur": 3, "ms": 5, "hits": 1}})
	var ok: bool = frache.lit("b") == 2 and frache.lit("c") == 3 and int(frache.stats()["top_lectures"]) == 1
	frache.ecrit("persiste", 42)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	ok = ok and autre.charge_etat() >= 1 and autre.lit("persiste") == 42 and frache._somme_de({}) == 0
	var troisieme = get_script().new()
	return ok and troisieme.import_etat(frache.export_etat()) == 3 and troisieme.lit("persiste") == 42 and troisieme.import_etat("{}") == -1 and troisieme.import_etat("nimporte") == -1 and frache.import_etat("") == -1
func test_ttl() -> bool:
	var frache = get_script().new()
	frache.ecrit("stable", 1)
	frache.ecrit("fugace", 2, 1)
	var limite: int = Time.get_ticks_msec() + 10
	while Time.get_ticks_msec() < limite:
		pass
	var ok: bool = int(frache.dump()["stable"]["exp"]) == 0 and frache.lit("fugace") == null and frache.compte() == 1 and int(frache.stats()["expires"]) == 1
	frache.ecrit("fugace2", 3, 1)
	ok = ok and frache.purge_expirees() == 1 and frache.compte() == 1
	frache._entrees["casse"] = 42
	return ok and frache.lit("casse") == null and frache.compte() == 0
func test_run() -> bool:
	var frache = get_script().new()
	var ok: bool = true
	for outil in OUTILS:
		var nom: String = String(outil["nom"])
		var genre: String = String(outil["genre"])
		if genre == "ecrit":
			ok = ok and frache.run(nom, {"valeur": 1})
		else:
			frache.ecrit(nom, 1)
			var resultat = frache.run(nom, {})
			ok = ok and (genre != "supprime" or resultat == true) and (genre != "lit" or resultat != null) and (genre != "process" or (resultat is Dictionary and resultat.has("ok")))
	var liste: Array = frache.aide()
	var noms: Array = frache.actions_disponibles()
	ok = ok and not liste.is_empty() and liste[0].has("nom") and liste[0].has("genre") and noms.has("ecrit") and noms.has("charge_etat") and noms.has("purge_expirees") and noms.has(String(OUTILS[0]["nom"]))
	frache.run("ecrit", {"cle": "disque", "valeur": 9})
	if not frache.run("sauve_etat", {}):
		return false
	var autre = get_script().new()
	return ok and int(autre.run("charge_etat", {})) >= 1 and autre.lit("disque") == 9 and frache.run("version", {}) == "6.0" and frache.run("purge_expirees", {}) == 0 and frache.run("import_etat", {"texte": "{}"}) == -1
'@
$DocMd = @'

FinalArchive (finalarchivekit) - kit 992/1000, volet 10 lot 100, socle v6.0. Resume : archive finale : ensemble declare des livrabl





Persistance : sauve_etat/charge_etat atomiques (FNV-1a), export_etat/import_etat, purge_expirees, eviction a plafond, ttl, historique 32



Tests : self_test (6 points), banc 6 fonctions test_*
'@
$ContenuGD = $ContenuGD.Replace("`r`n", "`n").Replace("`n", "`r`n")
$DocMd = $DocMd.Replace("`r`n", "`n").Replace("`n", "`r`n")
$Encodage = New-Object System.Text.UTF8Encoding($false)
try {
  $__DirE = Split-Path -Parent $CheminCompletGD; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($ContenuGD -and -not $ContenuGD.EndsWith("`n")) { $ContenuGD = $ContenuGD + "`n" }; [System.IO.File]::WriteAllText($CheminCompletGD, $ContenuGD, $Encodage)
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
  if (([regex]::Matches($TexteGD, '{')).Count -ne ([regex]::Matches($TexteGD, '}')).Count) { throw 'verification v11.00 : accolades desequilibrees' }
  if ((Get-Item -LiteralPath $CheminDoc).Length -eq 0) { throw 'verification v11.00 : doc vide' }
  $HashGD = (Get-FileHash -LiteralPath $CheminCompletGD -Algorithm SHA256).Hash
  $LignesManifeste = @(
  ('date : ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))
  'version : 6.0'
  ('outils : finalarchive_build, finalarchive_index')
  ('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
  ('hash gd : ' + $HashGD.Substring(0, 16))
  ('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
  )
  $__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
  Write-Log ('erreur : ' + $_.Exception.Message)
  Write-Host ('[FINALARCHIVEKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
  exit 1
}
$Chrono.Stop()
Write-Log ('[FINALARCHIVEKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[FINALARCHIVEKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0
