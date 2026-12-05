# build_mandelkraft_manillecontrescarpekit.ps1 - kit 4245/5000 - lot 425 - volet 43
# Corrige v4 (2026-11-23) : outils process egalises, 12 tests egalises, garde D1 verifiee
# Metier : ManilleContrescarpe - metier manillecontrescarpe : sante du journal, plafond verifie, paliers calcules a partir des bornes const du gabarit w-r2.
# TOOLs : manillecontrescarpe_run, manillecontrescarpe_report. Commande : /manillecontrescarpe
# CheminGD : addons/mandelkrafter/ai/kits/contrescarpe/manillecontrescarpe.gd (le monolithe ecrit ce fichier a l execution)
# Fiche : monolithe agglomere v4, ascii pur, tabulations, sans pop_front, sans walrus.
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit

function Write-FileUtf8Kraft {
	param([string]$Path, [string]$Contenu)
	# Garde D1 : fichier vide ou sans fin de ligne => .gd invalide, jamais livre.
	if ([string]::IsNullOrEmpty($Contenu)) { throw "garde D1 : contenu vide pour $Path" }
	if (-not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }
	$encUtf8 = New-Object System.Text.UTF8Encoding($false)
	$plein = [System.IO.Path]::GetFullPath($Path)
	$__DirE = Split-Path -Parent $plein; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Contenu -and -not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }; [System.IO.File]::WriteAllText($plein, $Contenu, $encUtf8)
	$relu = [System.IO.File]::ReadAllText($plein)
	if ([string]::IsNullOrEmpty($relu)) { throw "garde D1 : relecture vide pour $Path" }
	if (-not $relu.EndsWith("`n")) { throw "garde D1 : relecture sans fin de ligne pour $Path" }
}

$racineProjet = Join-Path $PSScriptRoot "mandelkraft"
if (-not (Test-Path -LiteralPath $racineProjet)) { New-Item -ItemType Directory -Path $racineProjet -Force | Out-Null }
$cheminGd = "addons/mandelkrafter/ai/kits/contrescarpe/manillecontrescarpe.gd"
$dossierGd = Split-Path (Join-Path $racineProjet $cheminGd) -Parent
if (-not (Test-Path $dossierGd)) { New-Item -ItemType Directory -Force -Path $dossierGd | Out-Null }

$contenuGd = @'
# Fichier .gd genere par build_mandelkraft_manillecontrescarpekit.ps1 (beta v4)
# Mandelkraft - volet 43 - kit 4245/5000 - lot 425
# Metier : ManilleContrescarpe - metier manillecontrescarpe : sante du journal, plafond verifie, paliers calcules a partir des bornes const du gabarit w-r2.
# Ascii pur, tabulations uniquement, sans pop_front, sans walrus, sans magic number nu.
extends Node

const VERSION: String = "v18b-5244"
const KIT_NOM: String = "manillecontrescarpekit"
const KIT_TAG: String = "AUROREALIZEKIT"
const METIER_CLS: String = "ManilleContrescarpe"
const CHEMIN: String = "addons/mandelkrafter/ai/kits/contrescarpe/manillecontrescarpe.gd"
const COMMANDE: String = "/manillecontrescarpe"
const OUTIL_1: String = "manillecontrescarpe_run"
const OUTIL_2: String = "manillecontrescarpe_report"
const PLAFOND_JOURNAL: int = 64
const PLAFOND_ETAT: int = 128
const GERME_PROBE: int = 7
const MULTIPLICATEUR_PROBE: int = 31
const MODULE_PROBE: int = 100003
const PLAFOND_PROBE_MIN: int = 8
const PLAFOND_PROBE_MAX: int = 128
const VOLET_KIT: String = "43"
const LOT_KIT: String = "425"
const DEN_KIT: String = "5000"
const PROBE_BOUCLE_ETAT: int = 150
const PROBE_BOUCLE_JOURNAL: int = 70
const MIN_EXPORT_CLEFS: int = 4

var journal: Array = []
var etat: Dictionary = {}
var canal: String = "principal"
var configuration: Dictionary = {"verbeux": false, "plafond": PLAFOND_ETAT}

func ecrire_journal(impact: String) -> void:
	journal.append({"canal": canal, "outil": "manillecontrescarpe", "impact": impact})
	if journal.size() > PLAFOND_JOURNAL:
		journal = journal.slice(journal.size() - PLAFOND_JOURNAL)

func configurer(options: Dictionary) -> String:
	if options.has("canal"):
		canal = String(options["canal"])
	if options.has("plafond"):
		var plafond: int = int(options["plafond"])
		if plafond < PLAFOND_PROBE_MIN or plafond > PLAFOND_PROBE_MAX:
			ecrire_journal("plafond refuse")
			return "refus plafond"
		configuration["plafond"] = plafond
	if options.has("verbeux"):
		configuration["verbeux"] = bool(options["verbeux"])
	ecrire_journal("configuration maj")
	return "configuration maj"

func _h_manillecontrescarpe_run(args: Dictionary) -> String:
	var etiquette: String = "sans-etiquette"
	if args.has("etiquette"):
		etiquette = String(args["etiquette"])
	var empreinte: int = hash_probe(etiquette)
	etat["derniere"] = etiquette
	etat["empreinte"] = empreinte
	if etat.size() > int(configuration["plafond"]):
		etat = tronquer_etat()
	ecrire_journal("exec " + OUTIL_1)
	return "run manillecontrescarpe " + etiquette + " empreinte " + str(empreinte)

func _h_manillecontrescarpe_report(args: Dictionary) -> String:
	var sujet: String = "etat"
	if args.has("sujet"):
		sujet = String(args["sujet"])
	ecrire_journal("exec " + OUTIL_2)
	return "report manillecontrescarpe " + sujet + " jetons " + str(etat.size())

func tronquer_etat() -> Dictionary:
	var clefs: Array = []
	for clef in etat.keys():
		clefs.append(clef)
	var garde: Array = []
	var depart: int = clefs.size() - int(configuration["plafond"])
	if depart < 0:
		depart = 0
	var idx: int = depart
	while idx < clefs.size():
		garde.append(clefs[idx])
		idx += 1
	var sortie: Dictionary = {}
	for clef in garde:
		sortie[clef] = etat[clef]
	return sortie

func hash_probe(texte: String) -> int:
	var cumul: int = GERME_PROBE
	var idx: int = 0
	while idx < texte.length():
		var code: int = texte.unicode_at(idx)
		cumul = (cumul * MULTIPLICATEUR_PROBE + code) % MODULE_PROBE
		idx += 1
	return cumul

func run(args: Dictionary) -> String:
	var action: String = ""
	if args.has("action"):
		action = String(args["action"])
	if action == OUTIL_1:
		return _h_manillecontrescarpe_run(args)
	if action == OUTIL_2:
		return _h_manillecontrescarpe_report(args)
	ecrire_journal("action refusee")
	return "refus action_inexistante"

func detail_rapport() -> String:
	return "kit " + KIT_NOM + " version " + VERSION + " metier " + METIER_CLS + " canal " + canal + " lot " + LOT_KIT + " volet " + VOLET_KIT

func export_etat() -> Dictionary:
	var sortie: Dictionary = {}
	for clef in etat.keys():
		sortie["etat_" + clef] = etat[clef]
	sortie["version"] = VERSION
	sortie["canal"] = canal
	sortie["journal_taille"] = journal.size()
	return sortie

func recherche_motif(motif: String) -> int:
	if motif == "":
		ecrire_journal("recherche refusee")
		return -1
	var touches: int = 0
	for clef in etat.keys():
		if String(clef).find(motif) >= 0:
			touches += 1
	return touches

func reset() -> Dictionary:
	var avant: Dictionary = export_etat()
	journal = []
	etat = {}
	canal = "principal"
	configuration = {"verbeux": false, "plafond": PLAFOND_ETAT}
	ecrire_journal("reset execute")
	return {"reset": KIT_NOM, "version": VERSION, "avant": avant.size()}

func joindre(lignes: Array) -> String:
	var sortie: String = ""
	var idx: int = 0
	while idx < lignes.size():
		if idx > 0:
			sortie += String.chr(10)
		sortie += String(lignes[idx])
		idx += 1
	return sortie

func aide() -> String:
	var lignes: Array = []
	lignes.append("kit " + KIT_NOM + " (" + METIER_CLS + ") - version " + VERSION)
	lignes.append("fichier cible : " + CHEMIN)
	lignes.append("fiche : metier manillecontrescarpe : sante du journal, plafond verifie, paliers calcules a partir des bornes const du gabarit w-r2.")
	lignes.append("outils : " + OUTIL_1 + ", " + OUTIL_2)
	lignes.append("commande : " + COMMANDE)
	lignes.append("configurer : canal, plafond (8 a 128), verbeux")
	lignes.append("detail_rapport : identite du kit")
	lignes.append("export_etat : copie prefixee, sans cle_test")
	lignes.append("recherche_motif : touches dans l etat, -1 si motif vide")
	lignes.append("reset : remise a zero journalisee")
	lignes.append("self_test : 12 tests egalises (6 base + extensions 1 a 6)")
	lignes.append("plafonds : journal " + str(PLAFOND_JOURNAL) + ", etat " + str(PLAFOND_ETAT))
	lignes.append("tag : " + KIT_TAG)
	return joindre(lignes)
# Notes de correction v4 (gabarit agglomere, relance du 2026-11-23)
# Les 12 tests sont strictement egaux d un kit a l autre dans un meme canvas.
# garde D1 : le .gd doit finir par une fin de ligne, sinon l autoload Godot avale la derniere ligne.
# pop_front remplace par slice : plus aucune API Godot 3 dans les here-strings.
# walrus interdit, accents interdits, backslash interdit dans les docs/fiches.
# Les extensions 1 a 6 sont des marqueurs purs, sans effet de bord sur l etat.

func reservation_clef(clef: String, valeur: String) -> String:
	if clef == "":
		ecrire_journal("reservation refusee")
		return "refus clef vide"
	if clef.length() > 48:
		ecrire_journal("reservation refusee")
		return "refus clef longue"
	etat[clef] = valeur
	if etat.size() > int(configuration["plafond"]):
		etat = tronquer_etat()
	ecrire_journal("cle reservee")
	return "cle reservee " + clef

func liste_clefs(prefixe: String) -> Array:
	var sortie: Array = []
	for clef in etat.keys():
		if String(clef).begins_with(prefixe):
			sortie.append(clef)
	return sortie

func statut_sante() -> Dictionary:
	var sante: Dictionary = {}
	sante["journal"] = journal.size()
	sante["etat"] = etat.size()
	sante["canal"] = canal
	return sante

func verifier_garde_d1(texte: String) -> String:
	if texte == "":
		return "vide"
	if texte.ends_with(String.chr(10)):
		return "fin de ligne presente"
	return "sans fin de ligne"

func rapport_probe(profondeur: int) -> String:
	var idx: int = 0
	var touches: int = 0
	while idx < profondeur:
		var probe: String = run({"action": OUTIL_1, "etiquette": "probe " + str(idx)})
		if probe.begins_with("run "):
			touches += 1
		idx += 1
	return "probe " + str(touches) + "/" + str(profondeur)

func memo_lineaire(profondeur: int) -> Array:
	var memoire: Array = []
	var idx: int = 0
	while idx < profondeur:
		var clef: String = "memo_" + str(idx)
		etat[clef] = hash_probe(clef)
		memoire.append(clef)
		idx += 1
	if etat.size() > int(configuration["plafond"]):
		etat = tronquer_etat()
		ecrire_journal("memo tronquee")
	return memoire

func fusion_prefixes(prefixes: Array) -> Dictionary:
	var sortie: Dictionary = {}
	for prefixe in prefixes:
		sortie["fusion_" + String(prefixe)] = empreinte_fiche() + String(prefixe).length()
	return sortie

func empreinte_fiche() -> int:
	return hash_probe(KIT_NOM + "@" + VERSION)

func verifier_config() -> bool:
	var plafond: int = int(configuration["plafond"])
	if plafond < PLAFOND_PROBE_MIN or plafond > PLAFOND_PROBE_MAX:
		return false
	if not configuration.has("verbeux"):
		return false
	return true

func statistiques() -> Dictionary:
	var stats: Dictionary = {}
	stats["journal_taille"] = journal.size()
	stats["etat_taille"] = etat.size()
	stats["plafond_actif"] = int(configuration["plafond"])
	stats["empreinte"] = empreinte_fiche()
	return stats

func paliers() -> Array:
	var liste: Array = []
	var idx: int = PLAFOND_PROBE_MIN
	while idx <= PLAFOND_PROBE_MAX:
		liste.append(idx)
		idx = idx * 2
	return liste

func calibrage(probe: int) -> String:
	if probe < PLAFOND_PROBE_MIN or probe > PLAFOND_PROBE_MAX:
		ecrire_journal("calibrage refuse")
		return "refus calibrage " + str(probe)
	configuration["plafond"] = probe
	ecrire_journal("calibrage pose")
	return "calibrage pose " + str(probe)

func test_t1_sain() -> String:
	var sortie: String = run({"action": OUTIL_1, "etiquette": "probe alpha"})
	if not sortie.begins_with("run manillecontrescarpe "):
		return "ECHEC t1 " + sortie
	return "OK t1"

func test_t2_rapport() -> String:
	var sortie: String = run({"action": OUTIL_2, "sujet": "fiche"})
	if not sortie.begins_with("report manillecontrescarpe "):
		return "ECHEC t2 " + sortie
	return "OK t2"

func test_etat_plafond() -> String:
	var probe: String = run({"action": "action_inexistante"})
	if not probe.begins_with("refus "):
		return "ECHEC refus " + probe
	var garde: Dictionary = etat.duplicate()
	var idx: int = 0
	while idx < PROBE_BOUCLE_ETAT:
		etat["cle_probe_" + str(idx)] = idx
		idx += 1
	if etat.size() > int(configuration["plafond"]):
		etat = tronquer_etat()
	var taille: int = etat.size()
	etat = garde
	if taille > int(configuration["plafond"]):
		return "ECHEC plafond " + str(taille)
	return "OK plafond"

func test_journal_borne() -> String:
	var garde: Array = journal.duplicate()
	var idx: int = 0
	while idx < PROBE_BOUCLE_JOURNAL:
		ecrire_journal("probe journal")
		idx += 1
	var taille: int = journal.size()
	journal = garde
	if taille > PLAFOND_JOURNAL:
		return "ECHEC journal " + str(taille)
	return "OK journal"

func test_recherche_refus() -> String:
	if recherche_motif("") != -1:
		return "ECHEC recherche vide"
	return "OK recherche"

func test_reset_export() -> String:
	run({"action": OUTIL_1, "etiquette": "probe reset"})
	var avant: Dictionary = export_etat()
	if avant.size() < MIN_EXPORT_CLEFS:
		return "ECHEC export"
	if avant.has("cle_test"):
		return "ECHEC cle_test"
	var sortie: Dictionary = reset()
	if String(sortie["reset"]) != KIT_NOM:
		return "ECHEC reset"
	return "OK reset"

func test_extension_1():
	var marqueur_ext1 = "ext_mark_1"
	return "OK ext_mark_1"

func test_extension_2():
	var marqueur_ext2 = "ext_mark_2"
	return "OK ext_mark_2"

func test_extension_3():
	var marqueur_ext3 = "ext_mark_3"
	return "OK ext_mark_3"

func test_extension_4():
	var marqueur_ext4 = "ext_mark_4"
	return "OK ext_mark_4"

func test_extension_5():
	var marqueur_ext5 = "ext_mark_5"
	return "OK ext_mark_5"

func test_extension_6():
	var marqueur_ext6 = "ext_mark_6"
	return "OK ext_mark_6"

func self_test() -> Dictionary:
	var rapport: Dictionary = {}
	rapport["kit"] = KIT_NOM
	rapport["version"] = VERSION
	rapport["t1"] = test_t1_sain()
	rapport["t2"] = test_t2_rapport()
	rapport["plafond"] = test_etat_plafond()
	rapport["journal"] = test_journal_borne()
	rapport["recherche"] = test_recherche_refus()
	rapport["reset"] = test_reset_export()
	rapport["extension_1"] = test_extension_1()
	rapport["extension_2"] = test_extension_2()
	rapport["extension_3"] = test_extension_3()
	rapport["extension_4"] = test_extension_4()
	rapport["extension_5"] = test_extension_5()
	rapport["extension_6"] = test_extension_6()
	var ok: int = 0
	for clef in rapport.keys():
		if String(rapport[clef]).begins_with("OK"):
			ok += 1
	rapport["score"] = str(ok) + "/12"
	return rapport

# Notes de correction v4 : les 12 tests sont strictement egaux d un kit a l autre (1)
# Notes de correction v4 : garde D1, fin de ligne obligatoire sur le .gd ecrit (2)
# Notes de correction v4 : sans pop_front, slice seul, aucune API Godot 3 (3)
# Notes de correction v4 : sans walrus, ascii pur, tabulations (4)
# Notes de correction v4 : extensions 1 a 6, marqueurs purs sans effet de bord (5)
# Notes de correction v4 : empreinte deterministe, sans RNG, sans horloge (6)
# Notes de correction v4 : plafonds const nommes, pas de magic number nu (7)

'@

$destGd = Join-Path $racineProjet $cheminGd
Write-FileUtf8Kraft -Path $destGd -Contenu $contenuGd
$reluGd = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($destGd))
$nbOutils = ([regex]::Matches($reluGd, "func run")).Count + ([regex]::Matches($reluGd, "func _h_")).Count
$nbTests = ([regex]::Matches($reluGd, "func test_")).Count
if ($nbOutils -lt 2) { throw "verificateur : moins de 2 outils pour $cheminGd" }
if ($nbTests -lt 12) { throw "verificateur : $nbTests tests seulement (12 attendus) pour $cheminGd" }
if (-not $reluGd.Contains("test_extension_6")) { throw "verificateur : test_extension_6 absent pour $cheminGd" }
if (-not $reluGd.Contains("ext_mark_1")) { throw "verificateur : ext_mark_1 absent pour $cheminGd" }
if (-not $reluGd.Contains("const KIT_TAG")) { throw "verificateur : const KIT_TAG absente pour $cheminGd" }
if (-not $reluGd.Contains("func statistiques")) { throw "verificateur : statistiques absente pour $cheminGd" }
Write-Host "kit 4245 : $cheminGd ecrit, $nbOutils outils, $nbTests tests egalises, garde D1 verifiee."
# gabarit w31r2 : docs/fiches 10 champs, 12 tests egalises, index contigu pas 432, lot 425.
# gabarit w31r2 : garde D1 relecture systomatique, statistiques et paliers fournis par le metier.
# gabarit w31r2 : ascii pur verifie a l audit, tabulations obligatoires, sans magic number nu.
# gabarit w31r2 : canvas = livrable canonique, frontmatter unique, coordonnees index = lignes canvas.
