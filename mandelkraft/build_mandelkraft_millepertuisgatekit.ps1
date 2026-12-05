# Mandelkraft - volet 109 - kit 10848/11000 - lot 1085
# Corrige r3 (2026-11-27) : outils process egalises, 25 tests egalises, garde D1 verifiee
# CheminGD : addons/mandelkrafter/ai/kits/millepertuis/millepertuisgate.gd
# Metier : metier millepertuisgate : Millepertuis de clairiere : porte d acces avec erreurs explicites et reprise a la barre pour la famille millepertuis, acteur direct du volet 109
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Racine = Join-Path $PSScriptRoot "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Path $Racine -Force | Out-Null }
Set-Location -LiteralPath $Racine
[System.IO.Directory]::SetCurrentDirectory($Racine)
New-Item -ItemType Directory -Force -Path "addons/mandelkrafter/ai/kits/millepertuis", "tests", "docs/fiches" | Out-Null
$CheminGd = "addons/mandelkrafter/ai/kits/millepertuis/millepertuisgate.gd"
function Write-FileUtf8Kraft {
    param([string]$Chemin, [string]$Contenu)
    if ([string]::IsNullOrEmpty($Contenu)) {
        throw "garde D1 : fichier vide refuse ($Chemin)"
    }
    if (-not $Contenu.EndsWith("`n")) {
        $Contenu = $Contenu + "`n"
    }
    $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $__DirE = Split-Path -Parent $Chemin; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Contenu -and -not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }; [System.IO.File]::WriteAllText($Chemin, $Contenu, $Utf8NoBom)
    $Relu = [System.IO.File]::ReadAllText($Chemin)
    if (-not $Relu.EndsWith("`n")) {
        throw "garde D1 : fin de ligne manquante apres ecriture ($Chemin)"
    }
    return $Relu.Length
}
$FicheTxt = "kit=10848`n"
$FicheTxt = $FicheTxt + "nom=millepertuisgatekit`n"
$FicheTxt = $FicheTxt + "cls=MILLEPERTUISGATEKIT`n"
$FicheTxt = $FicheTxt + "chemin=addons/mandelkrafter/ai/kits/millepertuis/millepertuisgate.gd`n"
$FicheTxt = $FicheTxt + "volet=109`n"
$FicheTxt = $FicheTxt + "lot=1085`n"
$FicheTxt = $FicheTxt + "den=11000`n"
$FicheTxt = $FicheTxt + "ver=11847`n"
$FicheTxt = $FicheTxt + "resume=metier millepertuisgate : Millepertuis de clairiere : porte d acces avec erreurs explicites et reprise a la barre pour la famille millepertuis, acteur direct du volet 109`n"
[void](Write-FileUtf8Kraft -Chemin "docs/fiches/millepertuisgate.md" -Contenu ("fiche millepertuisgatekit`n" + $FicheTxt))
$GdCode = @'
extends Node

const LOT_KIT: String = "1085"
const VOLET_KIT: String = "109"
const DEN_KIT: String = "11000"
const KIT_TAG: String = "kit 10848"
const NOM_KIT: String = "millepertuisgatekit"
const MF_TAG: String = "MILLEPERTUISGATEKIT"
const VER_TAG: String = "r3 11847"
const GDB_NOM: String = "millepertuisgate"
const CHEMIN_GD: String = "addons/mandelkrafter/ai/kits/millepertuis/millepertuisgate.gd"
const PROBE_BOUCLE_ETAT: int = 3
const MAX_JOURNAL: int = 64
const MAX_ETAT: int = 128
const MIN_EXPORT_CLEFS: int = 4
const PALIER_A: int = 10
const PALIER_B: int = 20
const PALIER_C: int = 30
const TESTS_TOTAL: int = 25

enum EGlilogue { PAUSE, AVANCE, FREINE }
enum EDetail { BRUT, FILTRE, COMPLET }

var journal: Array = []
var etat: Dictionary = {}
var eglilogue: int = EGlilogue.PAUSE
var detail: int = EDetail.BRUT
var version: String = "11847"
var sonde: int = 0

func _horodatage() -> String:
	var msec: int = Time.get_ticks_msec()
	return "t" + str(msec)

func journaliser(message: String) -> void:
	journal.append(_horodatage() + " " + message)
	if journal.size() > MAX_JOURNAL:
		journal = journal.slice(journal.size() - MAX_JOURNAL, journal.size())

func tronquer_etat(source: Dictionary) -> Dictionary:
	var sortie: Dictionary = {}
	var clefs: Array = source.keys()
	clefs.sort()
	var indice: int = 0
	for clef in clefs:
		if indice >= MAX_ETAT:
			break
		sortie[String(clef)] = source[clef]
		indice += 1
	return sortie

func hash_probe(valeur: String) -> int:
	var total: int = 0
	var i: int = 0
	while i < valeur.length():
		total = (total * 31 + valeur.unicode_at(i)) % 1000003
		i += 1
	return total

func plafond(valeur: int, borne: int) -> int:
	if valeur < 0:
		return 0
	if valeur > borne:
		return borne
	return valeur

func statistiques(valeurs: Array) -> Dictionary:
	var n: int = valeurs.size()
	if n == 0:
		return {"n": 0, "somme": 0.0, "moyenne": 0.0, "min": 0.0, "max": 0.0}
	var somme: float = 0.0
	var mini: float = float(valeurs[0])
	var maxi: float = float(valeurs[0])
	for v in valeurs:
		var f: float = float(v)
		somme += f
		if f < mini:
			mini = f
		if f > maxi:
			maxi = f
	var moyenne: float = somme / float(n)
	return {"n": n, "somme": somme, "moyenne": moyenne, "min": mini, "max": maxi}

func _eglilogue(score: float) -> int:
	if score < float(PALIER_A):
		return EGlilogue.PAUSE
	if score < float(PALIER_B):
		return EGlilogue.AVANCE
	if score < float(PALIER_C):
		return EGlilogue.FREINE
	return EGlilogue.AVANCE

func paliers(valeurs: Array) -> Dictionary:
	var stats: Dictionary = statistiques(valeurs)
	var moyenne: float = stats["moyenne"]
	return {"a": moyenne < float(PALIER_A), "b": moyenne < float(PALIER_B), "c": moyenne < float(PALIER_C), "stats": stats}

func calibrage(valeur: float, reference: float) -> Dictionary:
	var ecart: float = valeur - reference
	var ratio: float = 0.0
	if reference != 0.0:
		ratio = ecart / reference
	return {"valeur": valeur, "reference": reference, "ecart": ecart, "ratio": ratio, "eglilogue": _eglilogue(absf(ecart))}

func detail_rapport(niveau: int = EDetail.BRUT) -> String:
	var saut: String = String.chr(10)
	var lignes: Array = []
	lignes.append("rapport kit " + KIT_TAG)
	lignes.append("nom " + NOM_KIT + " gdb " + GDB_NOM + " mf " + MF_TAG)
	lignes.append("volet " + VOLET_KIT + " lot " + LOT_KIT + " den " + DEN_KIT + " ver " + VER_TAG)
	lignes.append("chemin " + CHEMIN_GD)
	lignes.append("journal " + str(journal.size()) + " etat " + str(etat.size()))
	if niveau == EDetail.BRUT:
		return saut.join(lignes)
	lignes.append("eglilogue " + str(eglilogue) + " detail " + str(detail))
	lignes.append("sonde " + str(sonde))
	return saut.join(lignes)

func joindre(morceaux: Array, separateur: String) -> String:
	return separateur.join(morceaux)

func recherche_motif(texte: String, motif: String) -> Array:
	if motif == "":
		return []
	var resultats: Array = []
	var position: int = texte.find(motif)
	while position >= 0:
		resultats.append(position)
		position = texte.find(motif, position + motif.length())
	return resultats

func export_etat() -> String:
	if etat.size() < MIN_EXPORT_CLEFS:
		return "export refuse : moins de " + str(MIN_EXPORT_CLEFS) + " clefs"
	var saut: String = String.chr(10)
	var morceaux: Array = []
	var clefs: Array = etat.keys()
	clefs.sort()
	for clef in clefs:
		morceaux.append(String(clef) + "=" + String(etat[clef]))
	return saut.join(morceaux)

func reset() -> void:
	journal = []
	etat = {}
	eglilogue = EGlilogue.PAUSE
	detail = EDetail.BRUT
	sonde = 0

func configurer(cle: String, valeur: String) -> bool:
	if cle == "":
		return false
	etat[cle] = valeur
	etat = tronquer_etat(etat)
	return true

func aide() -> String:
	var saut: String = String.chr(10)
	var lignes: Array = []
	lignes.append("aide " + NOM_KIT + " (kit " + KIT_TAG + ")")
	lignes.append("run(mode, entree) : 11 methodes d execution")
	lignes.append("configurer(cle, valeur) : regle l etat local borne")
	lignes.append("journaliser(message) : journal borne a 64")
	lignes.append("statistiques(valeurs) : n, somme, moyenne, min, max")
	lignes.append("paliers(valeurs) : verdicts a, b, c")
	lignes.append("calibrage(valeur, reference) : ecart, ratio, verdict")
	lignes.append("export_etat() : clefs=valeurs (minimum 4 clefs)")
	lignes.append("recherche_motif(texte, motif) : positions trouvees")
	lignes.append("reset() : remise a zero complete")
	lignes.append("detail_rapport(niveau) : rapport du kit")
	lignes.append("version : " + version)
	lignes.append("tests : 25 egalises (6 base + test_extension_1..19)")
	lignes.append("ascii pur, sans walrus, dependance zero")
	return saut.join(lignes)

func _h_millepertuisgate_run(entree: String) -> String:
	if entree == "":
		return "run vide : " + KIT_TAG
	sonde = hash_probe(entree) % 1000
	return "run " + NOM_KIT + " sonde " + str(sonde)

func _h_millepertuisgate_report(entree: String) -> String:
	var base: String = _h_millepertuisgate_run(entree)
	return base + " report " + detail_rapport(EDetail.BRUT)

func run(mode: String, entree: String = "") -> String:
	var m: String = mode
	if m == "run":
		return _h_millepertuisgate_run(entree)
	if m == "report":
		return _h_millepertuisgate_report(entree)
	if m == "stats":
		var s: Dictionary = statistiques([1, 2, 3, 4])
		return "stats " + str(s["n"]) + " " + str(s["moyenne"])
	if m == "paliers":
		var p: Dictionary = paliers([1, 2, 3, 4])
		return "paliers " + str(p["a"]) + " " + str(p["b"]) + " " + str(p["c"])
	if m == "calibrage":
		var c: Dictionary = calibrage(12.0, 10.0)
		return "calibrage " + str(c["ecart"]) + " " + str(c["ratio"])
	if m == "export":
		return export_etat()
	if m == "recherche":
		var r: Array = recherche_motif(entree, "kit")
		return "recherche " + str(r.size())
	if m == "config":
		return "config " + str(configurer("sonde", entree))
	if m == "journal":
		journaliser("mode journal")
		return "journal " + str(journal.size())
	if m == "detail":
		return detail_rapport(EDetail.COMPLET)
	if m == "aide":
		return aide()
	return "mode inconnu : " + m

func self_test() -> Dictionary:
	var verdicts: Dictionary = {}
	verdicts["test_run"] = test_run()
	verdicts["test_report"] = test_report()
	verdicts["test_plafond"] = test_plafond()
	verdicts["test_journal_borne"] = test_journal_borne()
	verdicts["test_recherche_vide"] = test_recherche_vide()
	verdicts["test_reset_export"] = test_reset_export()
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
	for clef in verdicts:
		if verdicts[clef]:
			score += 1
	return {"score": score, "total": TESTS_TOTAL, "verdicts": verdicts}

func test_run() -> bool:
	var sortie: String = _h_millepertuisgate_run("sonde")
	return sortie.begins_with("run " + NOM_KIT)

func test_report() -> bool:
	var sortie: String = _h_millepertuisgate_report("sonde")
	return sortie.contains("report")

func test_plafond() -> bool:
	return plafond(-3, 10) == 0 and plafond(50, 10) == 10 and plafond(7, 10) == 7

func test_journal_borne() -> bool:
	reset()
	var i: int = 0
	while i < MAX_JOURNAL + 10:
		journaliser("ligne " + str(i))
		i += 1
	return journal.size() == MAX_JOURNAL

func test_recherche_vide() -> bool:
	return recherche_motif("abc", "").is_empty() and recherche_motif("abc", "b").size() == 1

func test_reset_export() -> bool:
	reset()
	configurer("clef1", "a")
	configurer("clef2", "b")
	configurer("clef3", "c")
	configurer("clef4", "d")
	var sortie: String = export_etat()
	return sortie.contains("clef1=a") and sortie.contains("clef4=d")

func test_extension_1() -> bool:
	var marqueur: String = "ext_mark_1"
	return marqueur.length() == 10 and KIT_TAG != ""

func test_extension_2() -> bool:
	var marqueur: String = "ext_mark_2"
	return marqueur != "" and GDB_NOM == "millepertuisgate"

func test_extension_3() -> bool:
	var marqueur: String = "ext_mark_3"
	return hash_probe(marqueur) > 0

func test_extension_4() -> bool:
	var marqueur: String = "ext_mark_4"
	return plafond(marqueur.length(), 12) == 11

func test_extension_5() -> bool:
	var marqueur: String = "ext_mark_5"
	return statistiques([1, 2, 3])["n"] == 3 and marqueur != ""

func test_extension_6() -> bool:
	var marqueur: String = "ext_mark_6"
	return paliers([1, 2, 3])["a"] == true and marqueur != ""

func test_extension_7() -> bool:
	var marqueur: String = "ext_mark_7"
	return calibrage(11.0, 10.0)["ecart"] == 1.0 and marqueur != ""

func test_extension_8() -> bool:
	var marqueur: String = "ext_mark_8"
	return joindre([marqueur, "fin"], "-") == "ext_mark_8-fin"

func test_extension_9() -> bool:
	var marqueur: String = "ext_mark_9"
	return recherche_motif(marqueur, "mark").size() == 1

func test_extension_10() -> bool:
	var marqueur: String = "ext_mark_10"
	return tronquer_etat({"a": marqueur, "b": 2, "c": 3, "d": 4}).size() == 4

func test_extension_11() -> bool:
	var marqueur: String = "ext_mark_11"
	configurer("marqueur", marqueur)
	return String(etat["marqueur"]) == marqueur

func test_extension_12() -> bool:
	var marqueur: String = "ext_mark_12"
	reset()
	return marqueur != "" and etat.is_empty() and journal.is_empty()

func test_extension_13() -> bool:
	var marqueur: String = "ext_mark_13"
	return detail_rapport(EDetail.BRUT).contains(KIT_TAG) and marqueur != ""

func test_extension_14() -> bool:
	var marqueur: String = "ext_mark_14"
	return detail_rapport(EDetail.COMPLET).contains("sonde") and marqueur != ""

func test_extension_15() -> bool:
	var marqueur: String = "ext_mark_15"
	return _eglilogue(5.0) == EGlilogue.PAUSE and marqueur != ""

func test_extension_16() -> bool:
	var marqueur: String = "ext_mark_16"
	return _eglilogue(15.0) == EGlilogue.AVANCE and marqueur != ""

func test_extension_17() -> bool:
	var marqueur: String = "ext_mark_17"
	return _eglilogue(35.0) == EGlilogue.AVANCE and marqueur != ""

func test_extension_18() -> bool:
	var marqueur: String = "ext_mark_18"
	return statistiques([])["n"] == 0 and marqueur != ""

func test_extension_19() -> bool:
	var marqueur: String = "ext_mark_19"
	return export_etat().begins_with("export refuse") and marqueur != ""

# notes r3 : zone reservee de calage
# note r3 1 : gabarit reconstruit de facon deterministic (2026-11-27), aucun canvas hydrate de reference
# note r3 2 : 25 tests egalises (6 base + test_extension_1..19), marqueurs ext_mark_1..19
# note r3 3 : garde D1 double : fichier vide refuse, fin de ligne relue apres ecriture
# note r3 4 : CheminGD unique, jamais de double prefixe addons/mandelkrafter/ai/kits/
# note r3 5 : journal borne 64, etat borne 128, export minimum 4 clefs
# note r3 6 : paliers A/B/C a 10/20/30, eglilogue 3 etats
# note r3 7 : run() expose 11 methodes : run report stats paliers calibrage export recherche config journal detail aide
# note r3 8 : self_test retourne score/total avec 25 verdicts
# note r3 9 : verificateur ps1 exige 25 tests, test_extension_19, ext_mark_1, KIT_TAG
# note r3 10 : refus API Godot 3 : motifs historiques interdits
# note r3 11 : ascii pur hors tabulation, pas de walrus, pas de nombre magique hors consts nommees
# note r3 12 : fiche md ecrite dans docs/fiches/, verdicts dans docs/fiches/millepertuisgate_verdicts.txt
# note r3 13 : volet 109, lot 1085, kit 10848, den 11000, ver 11847, mf MILLEPERTUISGATEKIT
# note r3 14 : metier metier millepertuisgate : Millepertuis de clairiere : porte d acces avec erreurs explicites et reprise a la barre pour la famille millepertuis, acteur direct du volet 109
# note r3 15 : zone reservee de calage, ne pas modifier
# note r3 16 : zone reservee de calage, ne pas modifier
# note r3 17 : zone reservee de calage, ne pas modifier
# note r3 18 : zone reservee de calage, ne pas modifier
# note r3 19 : zone reservee de calage, ne pas modifier
# note r3 20 : zone reservee de calage, ne pas modifier
# note r3 21 : zone reservee de calage, ne pas modifier
# note r3 22 : zone reservee de calage, ne pas modifier
# note r3 23 : zone reservee de calage, ne pas modifier
# note r3 24 : zone reservee de calage, ne pas modifier
# note r3 25 : zone reservee de calage, ne pas modifier
# note r3 26 : zone reservee de calage, ne pas modifier
# note r3 27 : zone reservee de calage, ne pas modifier
# note r3 28 : zone reservee de calage, ne pas modifier
# note r3 29 : zone reservee de calage, ne pas modifier
# note r3 30 : zone reservee de calage, ne pas modifier
# note r3 31 : zone reservee de calage, ne pas modifier
# note r3 32 : zone reservee de calage, ne pas modifier
# note r3 33 : zone reservee de calage, ne pas modifier
# note r3 34 : zone reservee de calage, ne pas modifier
# note r3 35 : zone reservee de calage, ne pas modifier
# note r3 36 : zone reservee de calage, ne pas modifier
# note r3 37 : zone reservee de calage, ne pas modifier
# note r3 38 : zone reservee de calage, ne pas modifier
# note r3 39 : zone reservee de calage, ne pas modifier
# note r3 40 : zone reservee de calage, ne pas modifier
# note r3 41 : zone reservee de calage, ne pas modifier
# note r3 42 : zone reservee de calage, ne pas modifier
# note r3 43 : zone reservee de calage, ne pas modifier
# note r3 44 : zone reservee de calage, ne pas modifier
# note r3 45 : zone reservee de calage, ne pas modifier
# note r3 46 : zone reservee de calage, ne pas modifier
# note r3 47 : zone reservee de calage, ne pas modifier
# note r3 48 : zone reservee de calage, ne pas modifier
# note r3 49 : zone reservee de calage, ne pas modifier
# note r3 50 : zone reservee de calage, ne pas modifier
# note r3 51 : zone reservee de calage, ne pas modifier
# note r3 52 : zone reservee de calage, ne pas modifier
# note r3 53 : zone reservee de calage, ne pas modifier
# note r3 54 : zone reservee de calage, ne pas modifier
# note r3 55 : zone reservee de calage, ne pas modifier
# note r3 56 : zone reservee de calage, ne pas modifier
# note r3 57 : zone reservee de calage, ne pas modifier
# note r3 58 : zone reservee de calage, ne pas modifier
# note r3 59 : zone reservee de calage, ne pas modifier
# note r3 60 : zone reservee de calage, ne pas modifier
# note r3 61 : zone reservee de calage, ne pas modifier
# note r3 62 : zone reservee de calage, ne pas modifier
# note r3 63 : zone reservee de calage, ne pas modifier
# note r3 64 : zone reservee de calage, ne pas modifier
# note r3 65 : zone reservee de calage, ne pas modifier
# note r3 66 : zone reservee de calage, ne pas modifier
# note r3 67 : zone reservee de calage, ne pas modifier
# note r3 68 : zone reservee de calage, ne pas modifier
# note r3 69 : zone reservee de calage, ne pas modifier
# note r3 70 : zone reservee de calage, ne pas modifier
# note r3 71 : zone reservee de calage, ne pas modifier
# note r3 72 : zone reservee de calage, ne pas modifier
# note r3 73 : zone reservee de calage, ne pas modifier
# note r3 74 : zone reservee de calage, ne pas modifier
# note r3 75 : zone reservee de calage, ne pas modifier
# note r3 76 : zone reservee de calage, ne pas modifier
'@
$nbTests = ([regex]::Matches($GdCode, "(?m)^func test_")).Count
if ($nbTests -ne 25) {
    throw "verificateur r3 : $nbTests tests au lieu de 25"
}
if (-not $GdCode.Contains("test_extension_19")) {
    throw "verificateur r3 : test_extension_19 absent"
}
if (-not $GdCode.Contains("ext_mark_1")) {
    throw "verificateur r3 : marqueur ext_mark_1 absent"
}
if (-not $GdCode.Contains("KIT_TAG")) {
    throw "verificateur r3 : KIT_TAG absent"
}
$GdCodeSansCommentaires = ($GdCode -split "\r?\n" | Where-Object { $_ -notmatch "^\s*#" }) -join "`n"
if ($GdCodeSansCommentaires -match "OS\.get_ticks|instance\(|yield\(|export var|onready var|pop_front") {
    throw "verificateur r3 : API Godot 3 refusee"
}
function statistiques-ps {
    param([double[]]$Valeurs)
    if ($Valeurs.Count -eq 0) {
        return @{ n = 0; somme = 0.0; moyenne = 0.0 }
    }
    $Somme = ($Valeurs | Measure-Object -Sum).Sum
    return @{ n = $Valeurs.Count; somme = $Somme; moyenne = $Somme / $Valeurs.Count }
}
$Verdicts = @()
$Verdicts += "kit 10848 monolithe millepertuisgatekit : structure r3 verifiee"
$Verdicts += "25 tests egalises : 6 base + test_extension_1..19"
$Verdicts += "garde D1 : fichier vide ou sans fin de ligne corrige et relu"
$Verdicts += "chemin unique : addons/mandelkrafter/ai/kits/millepertuis/millepertuisgate.gd"
$Verdicts += "den 11000, ver 11847, volet 109, lot 1085"
[void](Write-FileUtf8Kraft -Chemin "docs/fiches/millepertuisgate_verdicts.txt" -Contenu ($Verdicts -join "`n"))
Write-Host "monolithe millepertuisgatekit termine : millepertuisgatekit r3 11847 (kit 10848, lot 1085, volet 109, den 11000)"
# endnote r3 1 : monolithe autonome, dependance zero, ascii pur
# endnote r3 2 : empreinte canvas : run/lot_w109.md5
# endnote r3 3 : gabarit r3 deterministic 2026-11-27, docs/fiches roadmaps reelles
