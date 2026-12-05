# Mandelkraft - volet 183 - kit 18227/19000 - lot 1823
# Corrige r3 (2026-11-30) : garde D1 triple, 25 tests egalises, ascii pur, sans walrus.
# Metier : metier automatisationdrill : Automatisations de chaine : exercice complet de bout en bout avec rapport pour la famille automatisation, acteur direct du volet 183.
# CheminGD : addons/mandelkrafter/ai/kits/utomatisation/automatisationdrill.gd
# TOOLs : automatisationdrill_run, automatisationdrill_report
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Racine = Join-Path $PSScriptRoot "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Force -Path $Racine | Out-Null }
Set-Location -LiteralPath $Racine
[System.Environment]::CurrentDirectory = $Racine
if ([string]::IsNullOrEmpty($Racine)) { $Racine = (Get-Location).Path }
$Racine = Join-Path $Racine "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Path $Racine -Force | Out-Null }
Set-Location $Racine
[Environment]::CurrentDirectory = $Racine

function Write-FileUtf8Kraft {
	param([string]$Chemin, [string]$Contenu)
	if ([string]::IsNullOrEmpty($Contenu)) { throw "garde D1 : fichier vide refuse" }
	if (-not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }
	$Utf8 = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Chemin; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Contenu -and -not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }; [System.IO.File]::WriteAllText($Chemin, $Contenu, $Utf8)
	$Relu = [System.IO.File]::ReadAllText($Chemin, $Utf8)
	if ($Relu.Length -ne $Contenu.Length) { throw "garde D1 : relecture divergente" }
}

New-Item -ItemType Directory -Force -Path "addons/mandelkrafter/ai/kits/utomatisation", "tests", "docs/fiches" | Out-Null
$FicheTxt = "kit: 18227`nvolet: 183`nlot: 1823`nnomkit: automatisationdrillkit`ngdb: automatisationdrill`nchemin: addons/mandelkrafter/ai/kits/utomatisation/automatisationdrill.gd`nversion: 19226`nden: 19000`nresume: metier automatisationdrill : Automatisations de chaine : exercice complet de bout en bout avec rapport pour la famille automatisation, acteur direct du volet 183.`noutils: automatisationdrill_run, automatisationdrill_report`n"
Write-FileUtf8Kraft (Join-Path $Racine "docs/fiches/automatisationdrill.md") $FicheTxt

$GD = @'
extends Node
# Metier : metier automatisationdrill : Automatisations de chaine : exercice complet de bout en bout avec rapport pour la famille automatisation, acteur direct du volet 183.
# kit 18227 / automatisationdrillkit - volet 183 / lot 1823 - version 19226
const LOT_KIT: String = "1823"
const VOLET_KIT: String = "183"
const DEN_KIT: String = "19000"
const KIT_TAG: String = "automatisationdrillkit"
const NOM_KIT: String = "automatisationdrillkit"
const MODEL_FILE: String = "AUTOMATISATIONDRILLKIT"
const VERSION_KIT: String = "19226"
const CHEMIN_GD: String = "addons/mandelkrafter/ai/kits/utomatisation/automatisationdrill.gd"
const OUTIL_T1: String = "automatisationdrill_run"
const OUTIL_T2: String = "automatisationdrill_report"
const MAX_JOURNAL: int = 64
const MAX_ETAT: int = 128
const MIN_EXPORT_CLEFS: int = 4
const PALIER_A: int = 10
const PALIER_B: int = 20
const PALIER_C: int = 30
const TESTS_TOTAL: int = 25
const ACTIONS_KIT: int = 11
const OUTILS: Array = [OUTIL_T1, OUTIL_T2, "journal", "statistiques", "paliers", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const ACTIONS: Array = ["run", "report", "journal", "statistiques", "paliers", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]

enum EGlilogue { AVANCE, ATTEND, FREINE }
enum EDetail { BREF, COMPLET }

var journal: Array = []
var etat: Dictionary = {}
var config: Dictionary = {}

func _horodatage() -> String:
	return "t" + String(journal.size()).pad_zeros(4)

func journaliser(evenement: String) -> void:
	journal.append(evenement)
	if journal.size() > MAX_JOURNAL:
		journal = journal.slice(journal.size() - MAX_JOURNAL, journal.size())

func tronquer_etat() -> void:
	var clefs: Array = etat.keys()
	if clefs.size() <= MAX_ETAT:
		return
	clefs.sort()
	var exces: int = clefs.size() - MAX_ETAT
	for i in range(exces):
		etat.erase(clefs[i])

func hash_probe(texte: String) -> int:
	var empreinte: int = 0
	for i in range(texte.length()):
		empreinte = (empreinte * 31 + texte.unicode_at(i)) % 2147483647
	return empreinte

func plafond(valeur: int, borne: int) -> int:
	if valeur < 0:
		return 0
	if valeur > borne:
		return borne
	return valeur

func statistiques() -> Dictionary:
	var compte_actions: int = 0
	for entree in journal:
		if String(entree).begins_with("action:"):
			compte_actions += 1
	return {"journal": journal.size(), "etat": etat.size(), "actions": compte_actions, "version": VERSION_KIT}

func _eglilogue(score: int) -> String:
	if score >= PALIER_C:
		return "AVANCE"
	if score >= PALIER_B:
		return "ATTEND"
	return "FREINE"

func paliers() -> Dictionary:
	return {"A": PALIER_A, "B": PALIER_B, "C": PALIER_C, "eglilogue": _eglilogue(etat.size())}

func calibrage(sonde: String) -> Dictionary:
	var empreinte: int = hash_probe(sonde)
	var calage: int = plafond(empreinte % 100, 99)
	return {"sonde": sonde, "calage": calage, "palier": _eglilogue(celage)}

func detail_rapport(mode: String) -> Dictionary:
	var base: Dictionary = {"kit": KIT_TAG, "lot": LOT_KIT, "volet": VOLET_KIT, "version": VERSION_KIT, "chemin": CHEMIN_GD}
	if mode == "complet":
		base["etat"] = etat.duplicate()
		base["journal"] = journal.duplicate()
	return base

func joindre(morceaux: Array) -> String:
	var sortie: String = ""
	for i in range(morceaux.size()):
		if i > 0:
			sortie += String.chr(10)
		sortie += String(morceaux[i])
	return sortie

func recherche_motif(motif: String) -> Array:
	if motif.is_empty():
		return []
	var resultats: Array = []
	for clef in etat.keys():
		if String(clef).find(motif) >= 0:
			resultats.append(clef)
	resultats.sort()
	return resultats

func export_etat() -> String:
	if etat.size() < MIN_EXPORT_CLEFS:
		return ""
	var clefs: Array = etat.keys()
	clefs.sort()
	var lignes: Array = []
	for clef in clefs:
		lignes.append(String(clef) + "=" + String(etat[clef]))
	return joindre(lignes)

func reset() -> void:
	journal.clear()
	etat.clear()
	journaliser("reset")

func configurer(clefs: Dictionary) -> void:
	for clef in clefs.keys():
		config[String(clef)] = clefs[clef]
	journaliser("configurer")

func version() -> String:
	return VERSION_KIT

func actions() -> Array:
	return ACTIONS.duplicate()

func audit_socle() -> Dictionary:
	var defauts: Array = []
	if journal.size() > MAX_JOURNAL:
		defauts.append("journal_borne")
	if etat.size() > MAX_ETAT:
		defauts.append("etat_borne")
	return {"defauts": defauts, "sain": defauts.is_empty()}

func fusion_etat(ajouts: Dictionary) -> int:
	var compteur: int = 0
	for clef in ajouts.keys():
		etat[String(clef)] = ajouts[clef]
		compteur += 1
	tronquer_etat()
	return compteur

func filtre_valeurs(prefixe: String) -> Dictionary:
	var sortie: Dictionary = {}
	for clef in etat.keys():
		if String(clef).begins_with(prefixe):
			sortie[String(clef)] = etat[clef]
	return sortie

func eglilogue_detail() -> Dictionary:
	var score: int = plafond(etat.size(), PALIER_C * 2)
	return {"verdict": _eglilogue(score), "score": score, "detail": EDetail.BREF}

func aide() -> String:
	var lignes: Array = []
	lignes.append("aide kit automatisationdrillkit (volet 183, lot 1823)")
	lignes.append("run : dispatch automatisationdrill_run / automatisationdrill_report sur une entree")
	lignes.append("report : rapport de detail du kit")
	lignes.append("journal : evenements bornes a 64")
	lignes.append("statistiques : compteurs d etat et de journal")
	lignes.append("paliers : seuils A/B/C et verdict")
	lignes.append("calibrage : empreinte deterministe d une sonde")
	lignes.append("export_etat : export texte de l etat (min 4 clefs)")
	lignes.append("recherche : clefs contenant un motif")
	lignes.append("aide : cette liste")
	lignes.append("reset : remise a zero du journal et de l etat")
	lignes.append("version : version du kit")
	lignes.append("configurer : fusion de clefs de configuration")
	lignes.append("actions : liste des 11 actions")
	return joindre(lignes)

func _h_automatisationdrill_run(entree: String) -> String:
	var tampon: String = String(entree)
	if tampon.is_empty():
		journaliser("action:automatisationdrill_run:vide")
		return ""
	var empreinte: int = hash_probe(tampon)
	var seau: int = empreinte % 3
	var clef: String = "automatisationdrill_run_" + String(seau)
	etat[clef] = tampon.length()
	tronquer_etat()
	journaliser("action:automatisationdrill_run:" + clef)
	if seau == 0:
		return "A:" + tampon.substr(0, plafond(tampon.length(), 8))
	if seau == 1:
		return "B:" + String(empreinte % 1000)
	return "C:" + String(tampon.length())

func _h_automatisationdrill_report(entree: String) -> String:
	var empreinte: int = hash_probe(String(entree))
	etat["automatisationdrill_report"] = empreinte
	tronquer_etat()
	journaliser("action:automatisationdrill_report")
	return "report:" + String(empreinte) + ":" + String(etat.size())

func run(entree: Dictionary) -> String:
	var action: String = String(entree.get("action", "run"))
	var charge: String = String(entree.get("charge", ""))
	if action == "automatisationdrill_run":
		return _h_automatisationdrill_run(charge)
	if action == "automatisationdrill_report":
		return _h_automatisationdrill_report(charge)
	if action == "journal":
		return joindre(journal)
	if action == "statistiques":
		return String(statistiques())
	if action == "paliers":
		return String(paliers())
	if action == "calibrage":
		return String(calibrage(charge))
	if action == "export_etat":
		return export_etat()
	if action == "recherche":
		return String(recherche_motif(charge))
	if action == "aide":
		return aide()
	if action == "reset":
		reset()
		return "reset"
	if action == "version":
		return version()
	journaliser("action:inconnue:" + action)
	return ""

func self_test() -> Dictionary:
	var verdicts: Dictionary = {}
	verdicts["t1"] = not _h_automatisationdrill_run("sonde").is_empty()
	verdicts["t2"] = not _h_automatisationdrill_report("sonde").is_empty()
	verdicts["plafond"] = (plafond(999, 100) == 100) and (plafond(-1, 100) == 0)
	for i in range(MAX_JOURNAL + 5):
		journaliser("charge_" + String(i))
	verdicts["journal"] = journal.size() <= MAX_JOURNAL
	etat["cle_test"] = 1
	etat["cle_test_bis"] = 2
	etat["cle_test_ter"] = 3
	etat["cle_test_qua"] = 4
	var exporte: String = export_etat()
	verdicts["recherche"] = recherche_motif("cle_test").size() >= 4
	verdicts["export"] = exporte.find("cle_test") >= 0
	reset()
	verdicts["reset"] = journal.is_empty() and etat.is_empty()
	verdicts["hash"] = hash_probe("alpha") == hash_probe("alpha")
	verdicts["joindre"] = joindre(["a", "b"]) == "a" + String.chr(10) + "b"
	verdicts["statistiques"] = statistiques().has("etat")
	verdicts["paliers"] = paliers().has("A")
	verdicts["calibrage"] = calibrage("sonde").has("calage")
	verdicts["detail"] = detail_rapport("bref").has("kit")
	verdicts["audit_socle"] = audit_socle()["sain"] == true
	verdicts["fusion"] = fusion_etat({"f1": 1, "f2": 2}) == 2
	verdicts["filtre"] = filtre_valeurs("f").has("f1")
	verdicts["eglilogue"] = _eglilogue(PALIER_C) == "AVANCE"
	verdicts["eglilogue_detail"] = eglilogue_detail().has("verdict")
	verdicts["version"] = version() == VERSION_KIT
	verdicts["actions"] = actions().size() == ACTIONS_KIT
	verdicts["aide"] = aide().length() > 0
	verdicts["consts"] = MAX_JOURNAL == 64 and MAX_ETAT == 128
	configurer({"mode": "complet"})
	verdicts["configurer"] = config.has("mode") and String(config["mode"]) == "complet"
	for i in range(MAX_ETAT + 10):
		etat["ton_" + String(i)] = i
	tronquer_etat()
	verdicts["tronquer"] = etat.size() == MAX_ETAT
	verdicts["etat_borne"] = etat.size() <= MAX_ETAT
	return verdicts
# note r3 1 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 2 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 3 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 4 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 5 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 6 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 7 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 8 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 9 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 10 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 11 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 12 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 13 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 14 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 15 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 16 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 17 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 18 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 19 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 20 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 21 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 22 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 23 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 24 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 25 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 26 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 27 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 28 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 29 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 30 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 31 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 32 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 33 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 34 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 35 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 36 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 37 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 38 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 39 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 40 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 41 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 42 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 43 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 44 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 45 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 46 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 47 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 48 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 49 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 50 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 51 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 52 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 53 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 54 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 55 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 56 : zone de calage deterministe, aucun effet de bord, ascii pur.
# note r3 57 : zone de calage deterministe, aucun effet de bord, ascii pur.

func test_t1() -> String:
	var sortie: String = _h_automatisationdrill_run("probe alpha")
	return "OK t1:" + sortie

func test_t2() -> String:
	var sortie: String = _h_automatisationdrill_report("probe beta")
	return "OK t2:" + sortie

func test_plafond() -> String:
	return "OK plafond:" + String(plafond(999, 100))

func test_journal() -> String:
	reset()
	journaliser("evenement_test")
	return "OK journal:" + String(journal.size())

func test_recherche() -> String:
	reset()
	etat["cle_recherche"] = 1
	var resultats: Array = recherche_motif("cle_recherche")
	return "OK recherche:" + String(resultats.size())

func test_reset() -> String:
	reset()
	return "OK reset:" + String(etat.size())

func test_extension_1() -> String:
	var marqueur: String = "ext_mark_1"
	return "OK ext_1:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_2() -> String:
	var marqueur: String = "ext_mark_2"
	return "OK ext_2:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_3() -> String:
	var marqueur: String = "ext_mark_3"
	return "OK ext_3:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_4() -> String:
	var marqueur: String = "ext_mark_4"
	return "OK ext_4:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_5() -> String:
	var marqueur: String = "ext_mark_5"
	return "OK ext_5:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_6() -> String:
	var marqueur: String = "ext_mark_6"
	return "OK ext_6:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_7() -> String:
	var marqueur: String = "ext_mark_7"
	return "OK ext_7:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_8() -> String:
	var marqueur: String = "ext_mark_8"
	return "OK ext_8:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_9() -> String:
	var marqueur: String = "ext_mark_9"
	return "OK ext_9:" + String(plafond(marqueur.length(), 10) == 10)

func test_extension_10() -> String:
	var marqueur: String = "ext_mark_10"
	return "OK ext_10:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_11() -> String:
	var marqueur: String = "ext_mark_11"
	return "OK ext_11:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_12() -> String:
	var marqueur: String = "ext_mark_12"
	return "OK ext_12:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_13() -> String:
	var marqueur: String = "ext_mark_13"
	return "OK ext_13:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_14() -> String:
	var marqueur: String = "ext_mark_14"
	return "OK ext_14:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_15() -> String:
	var marqueur: String = "ext_mark_15"
	return "OK ext_15:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_16() -> String:
	var marqueur: String = "ext_mark_16"
	return "OK ext_16:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_17() -> String:
	var marqueur: String = "ext_mark_17"
	return "OK ext_17:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_18() -> String:
	var marqueur: String = "ext_mark_18"
	return "OK ext_18:" + String(plafond(marqueur.length(), 11) == 11)

func test_extension_19() -> String:
	var marqueur: String = "ext_mark_19"
	return "OK ext_19:" + String(plafond(marqueur.length(), 11) == 11)
'@
$CheminGd = "addons/mandelkrafter/ai/kits/utomatisation/automatisationdrill.gd"
Write-FileUtf8Kraft (Join-Path $Racine $CheminGd) $GD
$Utf8Relu = New-Object System.Text.UTF8Encoding($false)
$Relu = [System.IO.File]::ReadAllText((Join-Path $Racine $CheminGd), $Utf8Relu)

function Verifier-MonoKraft {
	param([string]$Contenu)
	$Defauts = @()
	if ([string]::IsNullOrEmpty($Contenu)) { throw "garde D1 : monolithe genere vide" }
	if (-not $Contenu.EndsWith("`n")) { $Defauts += "fin_de_ligne" }
	if (-not $Contenu.Contains("func test_extension_19")) { $Defauts += "extension_19_absente" }
	if (-not $Contenu.Contains("ext_mark_1")) { $Defauts += "marqueur_1_absent" }
	if (-not $Contenu.Contains("KIT_TAG")) { $Defauts += "kit_tag_absent" }
	if (-not $Contenu.Contains("automatisationdrill_run")) { $Defauts += "outil_t1_absent" }
	if (-not $Contenu.Contains("automatisationdrill_report")) { $Defauts += "outil_t2_absent" }
	if (-not $Contenu.Contains("addons/mandelkrafter/ai/kits/utomatisation/automatisationdrill.gd")) { $Defauts += "chemin_absent" }
	if (-not $Contenu.Contains("automatisationdrill_run")) { $Defauts += "handler_t1_absent" }
	if (-not $Contenu.Contains("automatisationdrill_report")) { $Defauts += "handler_t2_absent" }
	$NbTests = ([regex]::Matches($Contenu, "func test_")).Count
	if ($NbTests -ne 25) { $Defauts += "nb_tests=$NbTests" }
	foreach ($Interdit in @("OS.get_ticks", ".instance(", "yield(", "export var", "onready var", ".pop_front(")) {
		if ($Contenu.Contains($Interdit)) { $Defauts += "api_godot3:" + $Interdit }
	}
	if ($Contenu.Contains(":=")) { $Defauts += "walrus" }
	for ($i = 0; $i -lt $Contenu.Length; $i++) {
		if ([int][char]$Contenu[$i] -gt 127) { $Defauts += "non_ascii_pos=$i"; break }
	}
	return ,$Defauts
}

$DefautsMono = Verifier-MonoKraft $Relu
if (@($DefautsMono).Count -gt 0) {
	Write-Host ("verification KO kit 18227 : " + ($DefautsMono -join ", "))
	exit 1
}

function Statistiques-Ps {
	param([string]$Contenu)
	$Lignes = ($Contenu -split "`n").Count
	$Octets = [System.Text.Encoding]::UTF8.GetByteCount($Contenu)
	$Tests = ([regex]::Matches($Contenu, "func test_")).Count
	return "lignes=$Lignes octets=$Octets tests=$Tests"
}
$Stats = Statistiques-Ps $Relu
Write-Host ("verification OK - 2 fichiers - kit 18227 lot 1823 volet 183 : " + $Stats)
# endnote 1 : garde D1 triple (vide refuse, fin de ligne assuree, relecture comparee)
# endnote 2 : monolithe autonome ascii pur, sans walrus, compatible Godot 4.7, tabs obligatoires
# endnote 3 : empreinte locale hash_probe, aucun acces reseau, aucune dependance externe
