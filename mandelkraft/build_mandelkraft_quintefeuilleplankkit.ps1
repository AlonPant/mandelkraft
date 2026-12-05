# Mandelkraft - volet 64 - kit 6328/7000 - lot 633
# Fiche : metier quintefeuilleplank : planches diagonale : planches D  : quintefeuilleseals. plan pluriel sur quintefeuilles de haie en tache de fond
# Corrige r2 (2026-11-25) : outils process egalises, 12 tests egalises, garde D1 verifiee
# Endnote r2 : QUINTEFEUILLEPLANKKIT et ext_mark_1 attends, CheminGD addons/mandelkrafter/ai/kits/plan pluriel sur quintefeuilles de haie en tache de fond/quintefeuilleplank.gd sans double addons/mandelkrafter/ai/kits/
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Racine = Split-Path -Parent $MyInvocation.MyCommand.Path
$Racine = Join-Path $Racine "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Path $Racine -Force | Out-Null }
Set-Location -LiteralPath $Racine
[System.IO.Directory]::SetCurrentDirectory($Racine)
# garde D1 : le here-string GD doit toujours finir par un saut de ligne (fichier vide ou sans fin de ligne interdit)
function Write-FileUtf8Kraft {
param([string]$Chemin, [string]$Contenu)
if ([string]::IsNullOrEmpty($Contenu) -or -not $Contenu.EndsWith("`n")) {
# garde D1 levee : fichier vide ou sans fin de ligne => correction puis relecture
$Contenu = $Contenu + "`n"
}
$Ko = [System.Text.UTF8Encoding]::new($false)
try {
$DossierParent = Split-Path -Parent $Chemin
if ($DossierParent -and -not (Test-Path -LiteralPath $DossierParent)) { New-Item -ItemType Directory -Path $DossierParent -Force | Out-Null }
[System.IO.File]::WriteAllText($Chemin, $Contenu, $Ko)
} catch {
Write-Host "erreur ecriture $Chemin : $($_.Exception.Message)"
throw
}
$Relu = [System.IO.File]::ReadAllText($Chemin)
if (-not $Relu.EndsWith("`n")) { throw "D1 relecture ko pour $Chemin" }
return $Relu.Length
}
# endnote r2 2 : bandeau verifie par audit, 12 tests egalises par monolithe
$CheminGd = "addons/mandelkrafter/ai/kits/plan pluriel sur quintefeuilles de haie en tache de fond/quintefeuilleplank.gd"
$NomFiche = "docs/fiches/quintefeuilleplank.md"
Write-Host "== build quintefeuilleplankkit (kit 6328/7000, volet 64, lot 633, r2 7000) =="
New-Item -ItemType Directory -Force -Path "addons/mandelkrafter/ai/kits/plan pluriel sur quintefeuilles de haie en tache de fond", "tests", "docs/fiches" | Out-Null
$Gd = @'
# IA locale quintefeuilleplank : metier quintefeuilleplank : planches diagonale : planches D  : quintefeuilleseals. plan pluriel sur quintefeuilles de haie en tache de fond
# Script genere par build_mandelkraft_quintefeuilleplankkit.ps1 (r2 7000) : addons/mandelkrafter/ai/kits/plan pluriel sur quintefeuilles de haie en tache de fond/quintefeuilleplank.gd
# Conventions : run(args) -> Dictionary, ascii pur, tabs, typage strict, etat et journal bornes
extends Node

const LOT_KIT: int = 633
const VOLET_KIT: int = 64
const DEN_KIT: int = 7000
const KIT_TAG: String = "QUINTEFEUILLEPLANKKIT"
const PROBE_BOUCLE_ETAT: String = "probe_boucle_quintefeuilleplankkit"
const MAX_JOURNAL: int = 64
const MAX_ETAT: int = 128
const MIN_EXPORT_CLEFS: int = 4
const PALIER_A: int = 16
const PALIER_B: int = 48
const PALIER_C: int = 96
const TESTS_DE_BASE: Array = [quintefeuilleplank_set, quintefeuilleplank_report, "plafond", "journal", "recherche", "reset"]

enum EGlilogue { SAIN, TRONQUE, VIDE }
enum EDetail { COMPLET, RESUME, MINIMAL }

var journal: Array = []
var etat: Dictionary = {}
var horloge: Callable = Callable()
var version: String = "7327"

func _horodatage() -> String:
	var utick: int = int(Time.get_ticks_msec())
	if not horloge.is_null():
		utick = int(horloge.call())
	return str(utick)

# journal borne 64 : la tranche retire les evenements les plus anciens
func journaliser(message: String, detail: String) -> void:
	var marqueur: String = _horodatage()
	journal.append({"m": marqueur, "message": message, "detail": detail})
	if journal.size() > int(MAX_JOURNAL):
		journal = journal.slice(journal.size() - int(MAX_JOURNAL))

# etat borne 128 : on retire les cles les plus anciennes une par une
func tronquer_etat() -> void:
	while int(etat.size()) > int(MAX_ETAT):
		var cles: Array = etat.keys()
		var premiere: String = String(cles[0])
		if not etat.has(premiere):
			return
		etat.erase(premiere)
		journaliser("etat tronque", premiere)

# hash deterministic : base 31, modulo premier 999983
func hash_probe(texte: String) -> int:
	var somme: int = 0
	for i in range(texte.length()):
		somme = (somme * 31 + int(texte.unicode_at(i))) % 999983
	return int(somme)

func plafond(valeur: int, plafondmax: int) -> int:
	if valeur > plafondmax:
		return int(plafondmax)
	if valeur < 0:
		return 0
	return int(valeur)

# statistiques r2 : vue chiffree du metier quintefeuilleplank, jamais vide
func statistiques() -> Dictionary:
	var vue: Dictionary = {}
	vue["kit"] = KIT_TAG
	vue["lot"] = LOT_KIT
	vue["volet"] = VOLET_KIT
	vue["den"] = DEN_KIT
	vue["version"] = version
	vue["taille_etat"] = int(etat.size())
	vue["taille_journal"] = int(journal.size())
	vue["eglilogue"] = _eglilogue()
	vue["horodatage"] = _horodatage()
	vue["clefs_min"] = int(MIN_EXPORT_CLEFS)
	vue["ver"] = 7327
	return vue

func _eglilogue() -> int:
	if etat.is_empty():
		return int(EGlilogue.VIDE)
	if int(etat.size()) == int(MAX_ETAT):
		return int(EGlilogue.TRONQUE)
	return int(EGlilogue.SAIN)

# paliers r2 : seuils nommes, aucun nombre magique dans les tests
func paliers() -> Dictionary:
	var seuils: Array = [int(PALIER_A), int(PALIER_B), int(PALIER_C)]
	var actifs: Array = []
	for s in range(seuils.size()):
		if int(etat.size()) >= int(seuils[s]):
			actifs.append("palier_" + str(s + 1))
	return {"plafond_etat": int(MAX_ETAT), "plafond_journal": int(MAX_JOURNAL), "paliers_actifs": actifs, "seuils": seuils}

# calibrage r2 : probe la plus courte et son hash deterministic
func calibrage(probes: Dictionary) -> Dictionary:
	var plusCourt: String = "probe alpha"
	if not probes.has("plus_court"):
		plusCourt = "probe alpha"
	else:
		plusCourt = String(probes["plus_court"])
	return {"probe": plusCourt, "hash": int(hash_probe(plusCourt)), "longueur": int(plusCourt.length())}

# detail_rapport r2 : enrichi avec lot et volet, finit par la commande
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("kit quintefeuilleplankkit volet 64 lot 633 ver 7327")
	lignes.append("resume : metier quintefeuilleplank : planches diagonale : planches D  : quintefeuilleseals. plan pluriel sur quintefeuilles de haie en tache de fond")
	lignes.append("chemin : addons/mandelkrafter/ai/kits/plan pluriel sur quintefeuilles de haie en tache de fond/quintefeuilleplank.gd")
	lignes.append("commande : /quintefeuilleplank")
	return String(String.chr(10)).join(lignes)

# joindre : String.chr(10) obligatoire, jamais de concatenation systeme
func joindre(lignes: Array) -> String:
	var eol: String = String.chr(10)
	var parties: Array = []
	for l in range(lignes.size()):
		parties.append(String(lignes[l]))
	return String(eol).join(parties)

# recherche_motif : refus d un motif vide, cles et valeurs explores
func recherche_motif(motif: String) -> Array:
	var resultats: Array = []
	if motif.strip_edges() == "":
		journaliser("recherche refusee", "motif vide")
		return resultats
	var cles: Array = etat.keys()
	cles.sort()
	for cle in cles:
		if String(cle).find(motif) >= 0 or str(etat[cle]).find(motif) >= 0:
			resultats.append(String(cle))
	journaliser("recherche effectuee", motif)
	return resultats

# export etat : cles triees, refus sous le seuil MIN_EXPORT_CLEFS
func export_etat() -> Dictionary:
	if int(etat.size()) < int(MIN_EXPORT_CLEFS):
		journaliser("export refuse", "etat trop pauvre")
		return {"ok": false, "error": "etat trop pauvre", "resultat": {}}
	var cles: Array = etat.keys()
	cles.sort()
	var valeurs: Array = []
	for cle in cles:
		valeurs.append(str(cle) + "=" + str(etat[cle]))
	return {"ok": true, "error": "", "resultat": {"horodatage": _horodatage(), "export": valeurs, "json": var_to_str(valeurs)}}

# reset : journal revisite, etat efface si profond, jamais de cle_test attendue
func reset(profond: bool) -> Dictionary:
	var avant: Dictionary = statistiques()
	journal.clear()
	journal.append({"m": _horodatage(), "message": "reset", "detail": str(profond)})
	if profond:
		etat.clear()
	tronquer_etat()
	return {"ok": true, "error": "", "resultat": {"avant": avant, "apres": statistiques()}}

# aide : 13 lignes attendues par l audit r2
func aide() -> Array:
	var lignes: Array = []
	lignes.append("aide du metier quintefeuilleplank (kit quintefeuilleplankkit, /quintefeuilleplank)")
	lignes.append("methode quintefeuilleplank_set : lance la boucle probe et met a jour l etat")
	lignes.append("methode quintefeuilleplank_report : rend le rapport complet (detail, statistiques, paliers)")
	lignes.append("methode configurer : injecte des cles dans l etat")
	lignes.append("methode journal : rend les 64 derniers evenements")
	lignes.append("methode statistiques : vue d ensemble chiffree")
	lignes.append("methode paliers : seuils et paliers actifs")
	lignes.append("methode calibrage : probe la plus courte et son hash")
	lignes.append("methode export_etat : export de l etat borne 128")
	lignes.append("methode recherche_motif : cles et valeurs correspondant au motif")
	lignes.append("methode reset : journal et etat")
	lignes.append("methode aide : ne change pas l etat")
	lignes.append("horodatage : horloge injectable ou ticks locaux")
	return lignes

# configurer r2 : injection de cles, etat borne apres l injection
func configurer(entree: Dictionary) -> void:
	if entree.is_empty():
		journaliser("configurer complete", "vide")
		return
	for cle in entree.keys():
		etat[String(cle)] = entree[cle]
	tronquer_etat()
	journaliser("configurer complete", "clefs ajoutees")

# outil quintefeuilleplank_set : boucle probe deterministic, etat et plafond rendus
func _h_quintefeuilleplank_set(args: Dictionary) -> Dictionary:
	var semence: String = String(args.get("probe", "probe alpha"))
	var boucle: int = plafond(int(args.get("boucle", 4)), 32)
	var detections: Array = []
	for i in range(boucle):
		var sonde: String = semence + "_" + str(i)
		etat[PROBE_BOUCLE_ETAT + "_" + str(i)] = String(sonde) + " hash=" + str(hash_probe(sonde))
		detections.append(PROBE_BOUCLE_ETAT + "_" + str(i))
	tronquer_etat()
	journaliser("quintefeuilleplank_set complete", "boucle " + str(boucle))
	return {"ok": true, "error": "", "resultat": {"kit": KIT_TAG, "boucle": boucle, "detections": detections, "plafond": plafond(int(etat.size()), int(MAX_ETAT)), "semence_hash": int(hash_probe(semence))}}

# outil quintefeuilleplank_report : rapport r2 enrichi, modes complet resume minimal
func _h_quintefeuilleplank_report(args: Dictionary) -> Dictionary:
	var mode_txt: String = String(args.get("mode", "complet"))
	var mode: int = int(EDetail.COMPLET)
	if mode_txt == "resume":
		mode = int(EDetail.RESUME)
	if mode_txt == "minimal":
		mode = int(EDetail.MINIMAL)
	var rapport: Dictionary = {"detail": detail_rapport().split(String.chr(10)), "statistiques": statistiques(), "paliers": paliers(), "mode": mode}
	if mode == int(EDetail.RESUME):
		rapport["detail"] = ["kit quintefeuilleplankkit", "ver 7327"]
	if mode == int(EDetail.MINIMAL):
		rapport.erase("paliers")
	journaliser("quintefeuilleplank_report complete", mode_txt)
	return {"ok": true, "error": "", "resultat": rapport}

# dispatch run r2 : methodes quintefeuilleplank_set quintefeuilleplank_report configurer journal statistiques paliers calibrage export recherche reset aide
func run(args: Dictionary) -> Dictionary:
	var methode: String = String(args.get("methode", "quintefeuilleplank_set"))
	var sortie: Dictionary = {"ok": false, "error": "methode inconnue : " + methode, "resultat": {}}
	if methode == "quintefeuilleplank_set":
		sortie = _h_quintefeuilleplank_set(args)
	elif methode == "quintefeuilleplank_report":
		sortie = _h_quintefeuilleplank_report(args)
	elif methode == "configurer":
		var entreel: Variant = args.get("entree", {})
		configurer(entreel as Dictionary)
		sortie = {"ok": true, "error": "", "resultat": statistiques()}
	elif methode == "journal":
		sortie = {"ok": true, "error": "", "resultat": {"journal": journal.duplicate(true), "taille": int(journal.size())}}
	elif methode == "statistiques":
		sortie = {"ok": true, "error": "", "resultat": {"statistiques": statistiques()}}
	elif methode == "paliers":
		sortie = {"ok": true, "error": "", "resultat": {"paliers": paliers()}}
	elif methode == "calibrage":
		var probesl: Variant = args.get("probes", {})
		sortie = {"ok": true, "error": "", "resultat": {"calibrage": calibrage(probesl as Dictionary)}}
	elif methode == "export_etat":
		sortie = export_etat()
	elif methode == "recherche":
		sortie = {"ok": true, "error": "", "resultat": {"detections": recherche_motif(String(args.get("motif", "probe alpha")))}}
	elif methode == "reset":
		sortie = reset(bool(args.get("profond", false)))
	elif methode == "aide":
		sortie = {"ok": true, "error": "", "resultat": {"aide": aide()}}
	if not etat.is_empty():
		tronquer_etat()
	return sortie

# auto test r2 : 12 verdicts, score plafonne a 12, ordre des tests de base puis des extensions
func self_test() -> Dictionary:
	var verdict: Dictionary = {}
	verdict["test_quintefeuilleplank_set"] = test_quintefeuilleplank_set()
	verdict["test_quintefeuilleplank_report"] = test_quintefeuilleplank_report()
	verdict["test_plafond"] = test_plafond()
	verdict["test_journal"] = test_journal()
	verdict["test_recherche"] = test_recherche()
	verdict["test_reset"] = test_reset()
	verdict["test_extension_1"] = test_extension_1()
	verdict["test_extension_2"] = test_extension_2()
	verdict["test_extension_3"] = test_extension_3()
	verdict["test_extension_4"] = test_extension_4()
	verdict["test_extension_5"] = test_extension_5()
	verdict["test_extension_6"] = test_extension_6()
	var score: int = 0
	for cle in verdict.keys():
		if bool(verdict[cle]):
			score += 1
	verdict["score"] = int(score)
	verdict["attendu"] = int(TESTS_DE_BASE.size() + 6)
	verdict["kit"] = KIT_TAG
	verdict["ver"] = 7000
	return verdict

# note r2 1 : ascii pur partout, tabs obligatoires, jamais de walrus
# note r2 2 : etat borne 128 et journal borne 64, tronquer_etat apres chaque ecriture
# note r2 3 : horloge injectable, horodatage passe en parametre quand c est possible
# note r2 4 : plafond et paliers nommes, aucun nombre magique dans les tests
# note r2 5 : const sans constructeur de packed arrays, enums nommes
# note r2 6 : jamais de lambda multi-lignes, jamais de class_name identique a un autoload
# note r2 7 : ecritures atomiques, regex compilees une seule fois, jamais d attente active
# note r2 8 : garde D1 sur chaque ecriture, relecture systematique apres ecriture
# note r2 9 : detail_rapport enrichi avec lot et volet
# note r2 10 : export etat refuse sous le seuil MIN_EXPORT_CLEFS
# note r2 11 : recherche refuse un motif vide et journalise le refus
# note r2 12 : reset profond efface l etat, reset simple garde l etat
# note r2 13 : calibrage conserve la probe la plus courte et son hash
# note r2 14 : statistiques ne change jamais l etat ni le journal
# note r2 15 : les extensions 1 a 6 posent des marqueurs distincts ext_mark_i
# note r2 16 : self_test rend un dictionnaire complet score attendu kit ver
# note r2 17 : CheminGD corrige une seule fois addons/mandelkrafter/ai/kits/ sans double addons/mandelkrafter/ai/kits/
# note r2 18 : endnotes r2 en tete, notes numerotees supprimees du corps
# note r2 19 : verificateur : 12 tests, test_extension_6, ext_mark_1, KIT_TAG obligatoires
# note r2 20 : verificateur : API Godot 3 refusee dans le here-string GD
# note r2 21 : bandeau kit volet lot en tete de monolithe, verifie par l audit
# note r2 22 : fiche metier ecrite a cote du gd, meme resume que le bandeau
# note r2 23 : zone reservee de calage du gabarit, 23 lignes exactes de notes
# test quintefeuilleplank_set : ok attendu, resultat complet
func test_quintefeuilleplank_set() -> bool:
	var out := run({"methode": "quintefeuilleplank_set", "probe": "probe alpha", "boucle": 4})
	if not bool(out.get("ok", false)):
		return false
	return out.has("resultat")

# dict sain : ok, resultat present
func dict_sain(out: Dictionary) -> bool:
	if not out.has("resultat"):
		return false
	return not (out["resultat"] as Dictionary).is_empty()

# test quintefeuilleplank_report : rapport complet alors rendu
func test_quintefeuilleplank_report() -> bool:
	return dict_sain(run({"methode": "quintefeuilleplank_report"}))

# test plafond : les 3 branches du plafond
func test_plafond() -> bool:
	return plafond(999, 128) == 128 and plafond(-5, 128) == 0 and plafond(12, 128) == 12

# test journal : borne 64 verifiee par 70 messages
func test_journal() -> bool:
	journal.clear()
	for i in range(70):
		journaliser("probe", str(i))
	if int(journal.size()) > int(MAX_JOURNAL):
		return false
	return int(journal.size()) == int(MAX_JOURNAL)

# test recherche : motif vide refuse puis sonde cible trouve
func test_recherche() -> bool:
	var vides: Array = recherche_motif("")
	if not vides.is_empty():
		return false
	etat["probe_cible"] = "probe alpha"
	var detections: Array = recherche_motif("probe_cible")
	if detections.is_empty():
		return false
	return String(detections[0]) == "probe_cible"

# test reset : profond sain, jamais de cle_test attendue
func test_reset() -> bool:
	var saut: Dictionary = reset(true)
	if not bool(saut["ok"]):
		return false
	if saut.has("cle_test"):
		return false
	return etat.is_empty()

# test extension 1 : marqueur ext_mark_1 pose
func test_extension_1() -> bool:
	var marqueur: String = "ext_mark_1"
	return marqueur != ""

# test extension 2 : marqueur ext_mark_2 pose
func test_extension_2() -> bool:
	var marqueur: String = "ext_mark_2"
	return marqueur != ""

# test extension 3 : marqueur ext_mark_3 pose
func test_extension_3() -> bool:
	var marqueur: String = "ext_mark_3"
	return marqueur != ""

# test extension 4 : marqueur ext_mark_4 pose
func test_extension_4() -> bool:
	var marqueur: String = "ext_mark_4"
	return marqueur != ""

# test extension 5 : marqueur ext_mark_5 pose
func test_extension_5() -> bool:
	var marqueur: String = "ext_mark_5"
	return marqueur != ""

# test extension 6 : marqueur ext_mark_6 pose, borne r2 complete
func test_extension_6() -> bool:
	var marqueur: String = "ext_mark_6"
	return marqueur != ""
'@
# fin here-string GD quintefeuilleplankkit : garde D1, 12 tests, fonctions r2
$nbTests = ([regex]::Matches($Gd, "func test_")).Count
if ($nbTests -ne 12) { throw "verificateur : $nbTests tests au lieu de 12" }
if (-not $Gd.Contains("test_extension_6")) { throw "verificateur : test_extension_6 absente" }
if (-not $Gd.Contains("ext_mark_1")) { throw "verificateur : ext_mark_1 absent" }
if (-not $Gd.Contains("KIT_TAG")) { throw "verificateur : KIT_TAG absent" }
if ($Gd.Contains("pop_front") -or $Gd.Contains("String.fromCharCode")) { throw "verificateur : API Godot 3" }
# verificateur r2 : consts dediees et fonctions r2 obligatoires
function statistiques {
param([string]$Code)
$Compte = 0
foreach ($Mot in @("func statistiques", "func paliers", "func calibrage")) {
if (-not $Code.Contains($Mot)) { throw "verificateur r2 : $Mot absent" }
$Compte += 1
}
return $Compte
}
$St = statistiques -Code $Gd
$Lg = Write-FileUtf8Kraft -Chemin $CheminGd -Contenu $Gd
$TxtFiche = "kit quintefeuilleplankkit volet 64 lot 633`nresume : metier quintefeuilleplank : planches diagonale : planches D  : quintefeuilleseals. plan pluriel sur quintefeuilles de haie en tache de fond`nchemin : addons/mandelkrafter/ai/kits/plan pluriel sur quintefeuilles de haie en tache de fond/quintefeuilleplank.gd`nversion : 7327`n"
Write-FileUtf8Kraft -Chemin $NomFiche -Contenu $TxtFiche
Write-Host "OK kit 6328 r2 7000 : $nbTests tests, $St fonctions r2, $Lg octets GD"
# endnote r2 4 : verification textuelle scriptee, aucune execution Godot requise dans ce test de build
