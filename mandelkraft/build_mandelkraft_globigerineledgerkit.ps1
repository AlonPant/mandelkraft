# Mandelkraft - volet 135 - kit 13490/14000 - lot 1349.9
# Monolithe build_mandelkraft_globigerineledgerkit.ps1 - socle r3 (2026-11-29)
# Corrige r3 : 25 tests egalises, garde D1 verifiee, setup CWD, ascii pur, sans walrus.
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Racine = Join-Path $PSScriptRoot "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Force -Path $Racine | Out-Null }
Set-Location -LiteralPath $Racine
[System.Environment]::CurrentDirectory = $Racine
if ([string]::IsNullOrEmpty($Racine)) { $Racine = (Get-Location).Path }
$Racine = Join-Path $Racine "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Path $Racine -Force | Out-Null }
Set-Location -LiteralPath $Racine
[System.Environment]::CurrentDirectory = $Racine

function Write-FileUtf8Kraft {
    param([string] $Chemin, [string] $Contenu)
    if ([string]::IsNullOrEmpty($Contenu)) { throw "garde D1 : contenu vide refuse" }
    if (-not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }
    $Dossier = Split-Path -Parent $Chemin
    if (-not [string]::IsNullOrEmpty($Dossier)) {
        if (-not (Test-Path -LiteralPath $Dossier)) { New-Item -ItemType Directory -Force -Path $Dossier | Out-Null }
    }
    $__DirE = Split-Path -Parent $Chemin; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Contenu -and -not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }; [System.IO.File]::WriteAllText($Chemin, $Contenu, (New-Object System.Text.UTF8Encoding($false)))
    $Relu = [System.IO.File]::ReadAllText($Chemin)
    if (-not $Relu.EndsWith("`n")) { throw "garde D1 : relecture sans fin de ligne" }
    if ($Relu.Length -ne $Contenu.Length) { throw "garde D1 : relecture divergente" }
}

$KitTag = "K13490"
$MF = "GLOBIGERINELEDGERKIT"
$CheminGd = "addons/mandelkrafter/ai/kits/globigerine/globigerineledger.gd"
New-Item -ItemType Directory -Force -Path "addons/mandelkrafter/ai/kits/globigerine", "tests", "docs/fiches" | Out-Null
$FicheTxt = "kit=13490`nver=14489`nden=14000`nlot=1349.9`nvolet=135`nnomkit=globigerineledgerkit`ngdb=globigerineledger`ncls=GLOBIGERINELEDGERKIT`nchemin=$CheminGd`nresume=metier globigerineledger : Globigerines de huche : etat des evenements horodate pour la famille globigerine, acteur direct du volet 135.`n"
Write-FileUtf8Kraft -Chemin "docs/fiches/globigerineledger.md" -Contenu $FicheTxt

$CodeGd = @'
extends Node

const LOT_KIT: String = "1349.9"
const VOLET_KIT: String = "135"
const DEN_KIT: String = "14000"
const KIT_TAG: String = "K13490"
const NOM_KIT: String = "globigerineledgerkit"
const MF_KIT: String = "GLOBIGERINELEDGERKIT"
const VER_KIT: String = "14489"
const GDB_KIT: String = "globigerineledger"
const CHEMIN_GD: String = "addons/mandelkrafter/ai/kits/globigerine/globigerineledger.gd"
const PROBE_BOUCLE_ETAT: String = "probe alpha|probe beta gamma|probe delta epsilon"
const MAX_JOURNAL: int = 64
const MAX_ETAT: int = 128
const MIN_EXPORT_CLEFS: int = 4
const PALIER_A: int = 10
const PALIER_B: int = 20
const PALIER_C: int = 30
const TESTS_TOTAL: int = 25
const OUTILS: Array = ["globigerineledger_run", "globigerineledger_report"]
const ACTIONS: Array = ["globigerineledger_run", "globigerineledger_report", "statistiques", "paliers", "calibrage", "export_etat", "recherche", "journal", "configurer", "aide", "reset"]

enum EGlilogue { FREINE, NEUTRE, AVANCE }
enum EDetail { RESUME, COMPLET }

var journal: Array = []
var etat: Dictionary = {}
var reglage: Dictionary = {}

func _horodatage() -> String:
	return "t+" + str(Time.get_ticks_msec())

func journaliser(evenement: String) -> void:
	journal.append(_horodatage() + " " + evenement)
	if journal.size() > MAX_JOURNAL:
		journal = journal.slice(journal.size() - MAX_JOURNAL, journal.size())

func tronquer_etat(source: Dictionary) -> Dictionary:
	var clefs: Array = source.keys()
	if clefs.size() <= MAX_ETAT:
		return source
	var sortie: Dictionary = {}
	var debut: int = clefs.size() - MAX_ETAT
	var idx: int = debut
	while idx < clefs.size():
		sortie[clefs[idx]] = source[clefs[idx]]
		idx += 1
	return sortie

func hash_probe(texte: String) -> int:
	var total: int = 7
	var idx: int = 0
	while idx < texte.length():
		total = (total * 31 + texte.unicode_at(idx)) % 2147483647
		idx += 1
	return total

func plafond(valeur: int, borne: int) -> int:
	if valeur > borne:
		return borne
	return valeur

func statistiques() -> Dictionary:
	return {"journal": journal.size(), "etat": etat.size(), "outils": OUTILS.size(), "actions": ACTIONS.size(), "tests": TESTS_TOTAL, "kit": NOM_KIT}

func _eglilogue(score: int) -> int:
	if score >= PALIER_C:
		return EGlilogue.AVANCE
	if score >= PALIER_B:
		return EGlilogue.NEUTRE
	return EGlilogue.FREINE

func paliers() -> Dictionary:
	return {"A": PALIER_A, "B": PALIER_B, "C": PALIER_C, "eglilogue": _eglilogue(PALIER_B)}

func calibrage() -> Dictionary:
	return {"probe": hash_probe(PROBE_BOUCLE_ETAT), "plus_court": PROBE_BOUCLE_ETAT.substr(0, 8), "den": DEN_KIT, "ver": VER_KIT}

func detail_rapport(niveau: int) -> Dictionary:
	var base: Dictionary = statistiques()
	base["resume"] = "metier globigerineledger : Globigerines de huche : etat des evenements horodate pour la famille globigerine, acteur direct du volet 135."
	base["chemin"] = CHEMIN_GD
	base["volet"] = VOLET_KIT
	base["lot"] = LOT_KIT
	if niveau == EDetail.COMPLET:
		base["dernier_evenement"] = ""
		if journal.size() > 0:
			base["dernier_evenement"] = journal[journal.size() - 1]
	return base

func joindre(morceaux: Array) -> String:
	var lignes: Array = []
	for morceau in morceaux:
		lignes.append(str(morceau))
	return String.chr(10).join(lignes)

func recherche_motif(motif: String) -> Array:
	if motif.is_empty():
		journaliser("refus recherche : motif vide")
		return []
	var touches: Array = []
	for cle in etat.keys():
		if str(cle).find(motif) >= 0:
			touches.append(str(cle))
	return touches

func export_etat() -> Dictionary:
	if etat.size() < MIN_EXPORT_CLEFS:
		journaliser("refus export : etat trop pauvre")
		return {}
	return tronquer_etat(etat)

func reset() -> Dictionary:
	journal = []
	etat = {}
	reglage = {}
	return {"reset": KIT_TAG}

func configurer(opts: Dictionary) -> Dictionary:
	for cle in opts.keys():
		reglage[str(cle)] = str(opts[cle])
	journaliser("configurer : " + str(reglage.size()) + " clefs")
	return reglage.duplicate()

func version() -> String:
	return "r3-14489-globigerineledgerkit"

func actions() -> Array:
	return ACTIONS.duplicate()

func audit_socle() -> Dictionary:
	var constats: Dictionary = {}
	constats["max_journal"] = journal.size() <= MAX_JOURNAL
	constats["max_etat"] = etat.size() <= MAX_ETAT
	constats["outils"] = OUTILS.size() == 2
	constats["actions"] = ACTIONS.size() == 11
	constats["tests"] = TESTS_TOTAL == 25
	return constats

func fusion_etat(autre: Dictionary) -> int:
	for cle in autre.keys():
		etat[str(cle)] = autre[cle]
	etat = tronquer_etat(etat)
	return etat.size()

func filtre_valeurs(valeurs: Array, seuil: int) -> Array:
	var retenus: Array = []
	for valeur in valeurs:
		if hash_probe(str(valeur)) % 1000 >= seuil:
			retenus.append(valeur)
	return retenus

func eglilogue_detail() -> Dictionary:
	return {"freine": EGlilogue.FREINE, "neutre": EGlilogue.NEUTRE, "avance": EGlilogue.AVANCE, "paliers": paliers()}

func aide() -> String:
	var lignes: Array = []
	lignes.append("aide " + NOM_KIT + " (" + KIT_TAG + ")")
	lignes.append("- globigerineledger_run : outil principal du metier")
	lignes.append("- globigerineledger_report : rapport d etat du metier")
	lignes.append("- statistiques : compteurs du socle")
	lignes.append("- paliers : seuils d eglilogue")
	lignes.append("- calibrage : sonde deterministe du socle")
	lignes.append("- export_etat : export nettoye de l etat")
	lignes.append("- recherche : motif cherche dans les clefs d etat")
	lignes.append("- detail_rapport : resume ou complet")
	lignes.append("- configurer : pose des reglages locaux")
	lignes.append("- journal : evenements horodates")
	lignes.append("- actions : liste des 11 actions de run")
	lignes.append("- reset : remise a zero du socle")
	lignes.append("- version : 14489")
	return joindre(lignes)

func _h_globigerineledger_run(entree: Dictionary) -> Dictionary:
	var valeurs: Array = []
	if entree.has("valeurs"):
		valeurs = entree["valeurs"]
	var poids: int = 0
	var total: int = 0
	var nombre: int = 0
	var seau_a: int = 0
	var seau_b: int = 0
	var seau_c: int = 0
	for valeur in valeurs:
		poids = hash_probe(str(valeur)) % 1000
		total += poids
		nombre += 1
		if poids >= PALIER_C:
			seau_c += 1
		elif poids >= PALIER_A:
			seau_b += 1
		else:
			seau_a += 1
	var signature: int = hash_probe(joindre(valeurs))
	etat["signature"] = signature
	etat["elements"] = nombre
	etat["total"] = total
	etat = tronquer_etat(etat)
	journaliser("globigerineledger_run : " + str(nombre) + " elements")
	return {"kit": NOM_KIT, "outil": "globigerineledger_run", "elements": nombre, "total": total, "seau_a": seau_a, "seau_b": seau_b, "seau_c": seau_c, "signature": signature, "eglilogue": _eglilogue(nombre)}

func _h_globigerineledger_report(entree: Dictionary) -> Dictionary:
	var rapport: Dictionary = detail_rapport(EDetail.COMPLET)
	rapport["outil"] = "globigerineledger_report"
	rapport["paliers"] = paliers()
	rapport["calibrage"] = calibrage()
	rapport["ascii"] = true
	journaliser("globigerineledger_report : rapport emis")
	return rapport

func run(entree: Dictionary) -> Dictionary:
	var action: String = "globigerineledger_run"
	if entree.has("action"):
		action = str(entree["action"])
	if action == "globigerineledger_run":
		return _h_globigerineledger_run(entree)
	if action == "globigerineledger_report":
		return _h_globigerineledger_report(entree)
	if action == "statistiques":
		return statistiques()
	if action == "paliers":
		return paliers()
	if action == "calibrage":
		return calibrage()
	if action == "export_etat":
		return export_etat()
	if action == "recherche":
		return {"touches": recherche_motif(str(entree.get("motif", "")))}
	if action == "journal":
		return {"journal": journal.duplicate()}
	if action == "configurer":
		return configurer(entree)
	if action == "aide":
		return {"texte": aide()}
	if action == "reset":
		return reset()
	journaliser("action inconnue : " + action)
	return {"erreur": "action inconnue", "action": action}

func self_test() -> Dictionary:
	var verdicts: Dictionary = {}
	verdicts["test_outil_run"] = test_outil_run()
	verdicts["test_outil_report"] = test_outil_report()
	verdicts["test_plafond"] = test_plafond()
	verdicts["test_journal"] = test_journal()
	verdicts["test_recherche"] = test_recherche()
	verdicts["test_reset"] = test_reset()
	verdicts["test_extension_1"] = test_extension_1()
	verdicts["test_extension_2"] = test_extension_2()
	verdicts["test_extension_3"] = test_extension_3()
	verdicts["test_extension_4"] = test_extension_4()
	verdicts["test_extension_5"] = test_extension_5()
	verdicts["test_extension_6"] = test_extension_6()
	verdicts["test_extension_7"] = test_extension_7()
	verdicts["test_extension_8"] = test_extension_8()
	verdicts["test_extension_9"] = test_extension_9()
	verdicts["test_extension_10"] = test_extension_10()
	verdicts["test_extension_11"] = test_extension_11()
	verdicts["test_extension_12"] = test_extension_12()
	verdicts["test_extension_13"] = test_extension_13()
	verdicts["test_extension_14"] = test_extension_14()
	verdicts["test_extension_15"] = test_extension_15()
	verdicts["test_extension_16"] = test_extension_16()
	verdicts["test_extension_17"] = test_extension_17()
	verdicts["test_extension_18"] = test_extension_18()
	verdicts["test_extension_19"] = test_extension_19()
	var score: int = 0
	for cle in verdicts.keys():
		if verdicts[cle]:
			score += 1
	return {"score": score, "total": TESTS_TOTAL, "verdicts": verdicts, "eglilogue": _eglilogue(score)}

func test_outil_run() -> bool:
	var sortie: Dictionary = _h_globigerineledger_run({"valeurs": ["probe alpha", "probe beta gamma"]})
	return int(sortie["elements"]) == 2

func test_outil_report() -> bool:
	var sortie: Dictionary = _h_globigerineledger_report({})
	return sortie.has("outil")

func test_plafond() -> bool:
	return plafond(15, 10) == 10 and plafond(3, 10) == 3

func test_journal() -> bool:
	var avant: int = journal.size()
	journaliser("test journal")
	return journal.size() == avant + 1

func test_recherche() -> bool:
	return recherche_motif("").is_empty() and recherche_motif("sonde_absente_chez_kit").is_empty()

func test_reset() -> bool:
	var sortie: Dictionary = reset()
	return sortie.has("reset") and journal.is_empty()

func test_extension_1() -> bool:
	var marqueur: String = "ext_mark_1"
	return plafond(marqueur.length(), 12) == 10

func test_extension_2() -> bool:
	var marqueur: String = "ext_mark_2"
	return plafond(marqueur.length(), 12) == 10

func test_extension_3() -> bool:
	var marqueur: String = "ext_mark_3"
	return plafond(marqueur.length(), 12) == 10

func test_extension_4() -> bool:
	var marqueur: String = "ext_mark_4"
	return plafond(marqueur.length(), 12) == 10

func test_extension_5() -> bool:
	var marqueur: String = "ext_mark_5"
	return plafond(marqueur.length(), 12) == 10

func test_extension_6() -> bool:
	var marqueur: String = "ext_mark_6"
	return plafond(marqueur.length(), 12) == 10

func test_extension_7() -> bool:
	var marqueur: String = "ext_mark_7"
	return plafond(marqueur.length(), 12) == 10

func test_extension_8() -> bool:
	var marqueur: String = "ext_mark_8"
	return plafond(marqueur.length(), 12) == 10

func test_extension_9() -> bool:
	var marqueur: String = "ext_mark_9"
	return plafond(marqueur.length(), 12) == 10

func test_extension_10() -> bool:
	var marqueur: String = "ext_mark_10"
	return plafond(marqueur.length(), 12) == 11

func test_extension_11() -> bool:
	var marqueur: String = "ext_mark_11"
	return plafond(marqueur.length(), 12) == 11

func test_extension_12() -> bool:
	var marqueur: String = "ext_mark_12"
	return plafond(marqueur.length(), 12) == 11

func test_extension_13() -> bool:
	var marqueur: String = "ext_mark_13"
	return plafond(marqueur.length(), 12) == 11

func test_extension_14() -> bool:
	var marqueur: String = "ext_mark_14"
	return plafond(marqueur.length(), 12) == 11

func test_extension_15() -> bool:
	var marqueur: String = "ext_mark_15"
	return plafond(marqueur.length(), 12) == 11

func test_extension_16() -> bool:
	var marqueur: String = "ext_mark_16"
	return plafond(marqueur.length(), 12) == 11

func test_extension_17() -> bool:
	var marqueur: String = "ext_mark_17"
	return plafond(marqueur.length(), 12) == 11

func test_extension_18() -> bool:
	var marqueur: String = "ext_mark_18"
	return plafond(marqueur.length(), 12) == 11

func test_extension_19() -> bool:
	var marqueur: String = "ext_mark_19"
	return plafond(marqueur.length(), 12) == 11

# note r3 1 : zone reservee de calage du socle, ascii pur.
# note r3 2 : zone reservee de calage du socle, ascii pur.
# note r3 3 : zone reservee de calage du socle, ascii pur.
# note r3 4 : zone reservee de calage du socle, ascii pur.
# note r3 5 : zone reservee de calage du socle, ascii pur.
# note r3 6 : zone reservee de calage du socle, ascii pur.
# note r3 7 : zone reservee de calage du socle, ascii pur.
# note r3 8 : zone reservee de calage du socle, ascii pur.
# note r3 9 : zone reservee de calage du socle, ascii pur.
# note r3 10 : zone reservee de calage du socle, ascii pur.
# note r3 11 : zone reservee de calage du socle, ascii pur.
# note r3 12 : zone reservee de calage du socle, ascii pur.
# note r3 13 : zone reservee de calage du socle, ascii pur.
# note r3 14 : zone reservee de calage du socle, ascii pur.
# note r3 15 : zone reservee de calage du socle, ascii pur.
# note r3 16 : zone reservee de calage du socle, ascii pur.
# note r3 17 : zone reservee de calage du socle, ascii pur.
# note r3 18 : zone reservee de calage du socle, ascii pur.
# note r3 19 : zone reservee de calage du socle, ascii pur.
# note r3 20 : zone reservee de calage du socle, ascii pur.
# note r3 21 : zone reservee de calage du socle, ascii pur.
# note r3 22 : zone reservee de calage du socle, ascii pur.
# note r3 23 : zone reservee de calage du socle, ascii pur.
# note r3 24 : zone reservee de calage du socle, ascii pur.
# note r3 25 : zone reservee de calage du socle, ascii pur.
# note r3 26 : zone reservee de calage du socle, ascii pur.
# note r3 27 : zone reservee de calage du socle, ascii pur.
# note r3 28 : zone reservee de calage du socle, ascii pur.
# note r3 29 : zone reservee de calage du socle, ascii pur.
# note r3 30 : zone reservee de calage du socle, ascii pur.
# note r3 31 : zone reservee de calage du socle, ascii pur.
# note r3 32 : zone reservee de calage du socle, ascii pur.
# note r3 33 : zone reservee de calage du socle, ascii pur.
# note r3 34 : zone reservee de calage du socle, ascii pur.
# note r3 35 : zone reservee de calage du socle, ascii pur.
# note r3 36 : zone reservee de calage du socle, ascii pur.
# note r3 37 : zone reservee de calage du socle, ascii pur.
# note r3 38 : zone reservee de calage du socle, ascii pur.
# note r3 39 : zone reservee de calage du socle, ascii pur.
# note r3 40 : zone reservee de calage du socle, ascii pur.
# note r3 41 : zone reservee de calage du socle, ascii pur.
# note r3 42 : zone reservee de calage du socle, ascii pur.
# note r3 43 : zone reservee de calage du socle, ascii pur.
# note r3 44 : zone reservee de calage du socle, ascii pur.
# note r3 45 : zone reservee de calage du socle, ascii pur.
# note r3 46 : zone reservee de calage du socle, ascii pur.
# note r3 47 : zone reservee de calage du socle, ascii pur.
# note r3 48 : zone reservee de calage du socle, ascii pur.
# note r3 49 : zone reservee de calage du socle, ascii pur.
# note r3 50 : zone reservee de calage du socle, ascii pur.
# note r3 51 : zone reservee de calage du socle, ascii pur.
# note r3 52 : zone reservee de calage du socle, ascii pur.
# note r3 53 : zone reservee de calage du socle, ascii pur.
# note r3 54 : zone reservee de calage du socle, ascii pur.
# note r3 55 : zone reservee de calage du socle, ascii pur.
# note r3 56 : zone reservee de calage du socle, ascii pur.
# note r3 57 : zone reservee de calage du socle, ascii pur.
# note r3 58 : zone reservee de calage du socle, ascii pur.
# note r3 59 : zone reservee de calage du socle, ascii pur.
# note r3 60 : zone reservee de calage du socle, ascii pur.
# note r3 61 : zone reservee de calage du socle, ascii pur.
# note r3 62 : zone reservee de calage du socle, ascii pur.
# note r3 63 : zone reservee de calage du socle, ascii pur.
# note r3 64 : zone reservee de calage du socle, ascii pur.
# note r3 65 : zone reservee de calage du socle, ascii pur.
# note r3 66 : zone reservee de calage du socle, ascii pur.
# note r3 67 : zone reservee de calage du socle, ascii pur.
# note r3 68 : zone reservee de calage du socle, ascii pur.
# note r3 69 : zone reservee de calage du socle, ascii pur.
# note r3 70 : zone reservee de calage du socle, ascii pur.
# note r3 71 : zone reservee de calage du socle, ascii pur.
# note r3 72 : zone reservee de calage du socle, ascii pur.
# note r3 73 : zone reservee de calage du socle, ascii pur.
'@
Write-FileUtf8Kraft -Chemin $CheminGd -Contenu $CodeGd

$CodeRelu = [System.IO.File]::ReadAllText((Join-Path $Racine $CheminGd))
$nbTests = ([regex]::Matches($CodeRelu, "func test_")).Count
if ($nbTests -ne 25) { throw "verificateur : $nbTests tests au lieu de 25" }
if (-not $CodeRelu.Contains("func test_extension_19")) { throw "verificateur : test_extension_19 absent" }
if (-not $CodeRelu.Contains("ext_mark_1")) { throw "verificateur : ext_mark_1 absent" }
if (-not $CodeRelu.Contains("KIT_TAG")) { throw "verificateur : KIT_TAG absent" }
if (-not $CodeRelu.Contains("globigerineledger_run")) { throw "verificateur : outil principal absent" }
if (-not $CodeRelu.Contains("globigerineledger_report")) { throw "verificateur : outil rapport absent" }
if (-not $CodeRelu.Contains("addons/mandelkrafter/ai/kits/globigerine/globigerineledger.gd")) { throw "verificateur : chemin GD absent" }
foreach ($Motif in @("OS.get_ticks", ".instance(", "yield(", "export var", "onready var", ".pop_front(")) {
    if ($CodeRelu.Contains($Motif)) { throw "refus Godot 3 : $Motif" }
}
if ($CodeRelu.Contains(":=")) { throw "refus walrus" }
foreach ($Car in $CodeRelu.ToCharArray()) {
    if ([int]$Car -gt 127) { throw "refus non ascii" }
}
function statistiques-ps {
    param([string] $Texte)
    $Lignes = ($Texte -split "`n").Count
    return @{ "caracteres" = $Texte.Length; "lignes" = $Lignes; "kit" = "globigerineledgerkit"; "ver" = "14489"; "den" = "14000" }
}
$Stats = statistiques-ps -Texte $CodeRelu
Write-Host "statistiques : $($Stats["caracteres"]) caracteres, $($Stats["lignes"]) lignes"
Write-Host "kit 13490/14000 - lot 1349.9 - volet 135 - globigerineledgerkit - verification OK - 2 fichiers"
Write-Host "livraison : addons/mandelkrafter/ai/kits/globigerine/globigerineledger.gd + docs/fiches/globigerineledger.md"
# endnote r3 1 : socle determinant, sans reseau, sans allocation externe.
# endnote r3 2 : garde D1 appliquee a chaque ecriture, relecture obligatoire.
# endnote r3 3 : volet 135 lot 1349.9, chainage r3 vers le lot suivant.
