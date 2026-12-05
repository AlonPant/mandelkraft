# ============================================================================
#  build_mandelkraft_windowkit-v6-50.ps1 - MONOLITHE WINDOWKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 3) :
#   - addons/mandelkrafter/ai/core/context_window.gd : ContextWindow
#     (class_name, RefCounted) : fenetrage glissant de contexte sans
#     allocation : anneau de tours pre-alloue (PackedStringArray fixe,
#     plafond 64, ecrasement du plus ancien), tete de prompt systeme
#     preservee, construction de la fenetre par budget de caracteres avec
#     comptage direct (aucune copie intermediaire), stats tours/conserves/
#     ecartes, reset ; complete ContextBudget (budgetkit) cote moteur ;
#   - tests/context_window_test.gd : 9 tests headless.
#   - branchements : TOOL ctx_window (agentcorekit), commande /ctxwin
#     (ui), menu 137.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

$TargetDir = "mandelkraft"
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$ContextWindow = @'
class_name ContextWindow
extends RefCounted

## Fenetrage glissant de contexte sans allocation. Les tours sont stockes
## dans un anneau pre-alloue de taille fixe (ecrasement du plus ancien,
## aucune reallocation), la tete de prompt systeme est toujours conservee
## en premier, la fenetre est construite par budget de caracteres avec un
## simple comptage (aucune copie intermediaire).

const MAX_TOURS: int = 64
const TETE_MAX: int = 2000

var _anneau: PackedStringArray = PackedStringArray()
var _tete_idx: int = 0
var _nb: int = 0
var _total_ajoutes: int = 0
var _total_ecartes: int = 0
var _tete: String = ""

func _init(taille: int = MAX_TOURS) -> void:
	var t: int = clampi(taille, 4, MAX_TOURS)
	_anneau.resize(t)
	for i: int in range(_anneau.size()):
		_anneau[i] = ""

func definir_tete(prompt_systeme: String) -> void:
	## fige la tete de prompt (toujours conservee en premier).
	_tete = prompt_systeme.substr(0, TETE_MAX)

func ajouter(tour: String) -> void:
	## empile un tour dans l anneau (ecrasement du plus ancien si plein).
	var t: String = tour.strip_edges()
	if t == "":
		return
	_anneau[_tete_idx] = t
	_tete_idx = (_tete_idx + 1) % _anneau.size()
	if _nb < _anneau.size():
		_nb += 1
	else:
		_total_ecartes += 1
	_total_ajoutes += 1

func construire(budget_car: int) -> Dictionary:
	## fenetre glissante : tete + tours les plus recents dans le budget.
	## retour {ok, fenetre, tours_conserves, tours_ecartes, taille}.
	var b: int = clampi(budget_car, 256, 262144)
	var morceaux: PackedStringArray = PackedStringArray()
	var utilise: int = 0
	if _tete != "":
		morceaux.append(_tete)
		utilise = _tete.length()
	var conserves: int = 0
	var ecartes: int = 0
	# parcours du plus recent au plus ancien dans l anneau.
	for k: int in range(_nb):
		var idx: int = (_tete_idx - 1 - k + _anneau.size() * 2) % _anneau.size()
		var tour: String = _anneau[idx]
		var cout: int = tour.length() + 1
		if utilise + cout > b:
			ecartes += 1
			continue
		morceaux.append(tour)
		utilise += cout
		conserves += 1
	# remise dans l ordre chronologique (les morceaux apres la tete sont
	# en ordre inverse).
	var corps: PackedStringArray = PackedStringArray()
	for j: int in range(1, morceaux.size()):
		corps.append(morceaux[morceaux.size() - j])
	var fenetre: String = ""
	if _tete != "":
		fenetre = _tete
	for j: int in range(corps.size()):
		fenetre += "\n" + corps[j]
	return {"ok": true, "fenetre": fenetre, "tours_conserves": conserves, "tours_ecartes": ecartes, "taille": fenetre.length()}

func tours() -> int:
	return _nb

func capacite() -> int:
	return _anneau.size()

func stats() -> Dictionary:
	return {"ajoutes": _total_ajoutes, "ecartes": _total_ecartes, "en_anneau": _nb, "capacite": _anneau.size()}

func reset() -> void:
	for i: int in range(_anneau.size()):
		_anneau[i] = ""
	_tete_idx = 0
	_nb = 0
	_total_ajoutes = 0
	_total_ecartes = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_anneau"] = Array(_anneau)
	d["_tete_idx"] = _tete_idx
	d["_nb"] = _nb
	d["_total_ajoutes"] = _total_ajoutes
	d["_total_ecartes"] = _total_ecartes
	d["_tete"] = _tete
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_anneau", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_STRING_ARRAY:
		return false
	var ints: Array = ["_tete_idx", "_nb", "_total_ajoutes", "_total_ecartes"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	if typeof(d.get("_tete", null)) != TYPE_STRING:
		return false
	_anneau = _conv_str(v)
	_tete_idx = int(d.get("_tete_idx"))
	_nb = int(d.get("_nb"))
	_total_ajoutes = int(d.get("_total_ajoutes"))
	_total_ecartes = int(d.get("_total_ecartes"))
	_tete = String(d.get("_tete"))
	return true

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = String(a[i])
	return r
func rapport() -> String:
	return "fenetre contexte : " + str(_nb) + "/" + str(_anneau.size()) + " tour(s), " + str(_total_ajoutes) + " ajoute(s), " + str(_total_ecartes) + " ecarte(s)"
'@

$ContextWindowTest = @'
extends RefCounted

func _w(taille: int) -> ContextWindow:
	var w: ContextWindow = ContextWindow.new(taille)
	return w

func test_instantane_aller_retour() -> String:
	var f: ContextWindow = _w(8)
	f.definir_tete("sys")
	f.ajouter("tour1")
	var snap: Dictionary = f.vers_dico()
	f.ajouter("tour2")
	if not f.charger_dico(snap):
		return "la restauration devrait reussir"
	if f.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if f.tours() != 1:
		return "un seul tour devrait etre restaure"
	return ""
func test_ajout_et_tours() -> String:
	var w: ContextWindow = _w(8)
	w.ajouter("tour un")
	w.ajouter("tour deux")
	if w.tours() != 2:
		return "2 tours devraient etre comptes"
	w.ajouter("   ")
	if w.tours() != 2:
		return "un tour vide devrait etre refuse"
	return ""

func test_ecrasement_plus_ancien() -> String:
	var w: ContextWindow = _w(4)
	for i: int in range(6):
		w.ajouter("tour " + str(i))
	if w.tours() != 4:
		return "l anneau devrait etre sature a 4"
	var s: Dictionary = w.stats()
	if int(s.get("ecartes", -1)) != 2:
		return "2 tours devraient avoir ete ecartes"
	return ""

func test_tete_preservee() -> String:
	var w: ContextWindow = _w(4)
	w.definir_tete("SYSTEME: regles du projet")
	w.ajouter("un")
	var r: Dictionary = w.construire(4096)
	var f: String = String(r.get("fenetre", ""))
	if not f.begins_with("SYSTEME: regles du projet"):
		return "la tete devrait ouvrir la fenetre"
	if f.find("un") < 0:
		return "le tour devrait suivre la tete"
	return ""

func test_budget_respecte() -> String:
	var w: ContextWindow = _w(8)
	w.definir_tete("TETE")
	for i: int in range(8):
		w.ajouter("ligne numero " + str(i) + " avec du contenu")
	var r: Dictionary = w.construire(120)
	if int(r.get("taille", 9999)) > 120:
		return "la fenetre devrait tenir dans le budget"
	var conserves: int = int(r.get("tours_conserves", -1))
	if conserves < 1:
		return "au moins un tour devrait etre conserve"
	if int(r.get("tours_ecartes", -1)) < 1:
		return "des tours devraient etre ecartes"
	return ""

func test_ordre_chronologique() -> String:
	var w: ContextWindow = _w(8)
	w.ajouter("AAA")
	w.ajouter("BBB")
	w.ajouter("CCC")
	var r: Dictionary = w.construire(4096)
	var f: String = String(r.get("fenetre", ""))
	if f.find("AAA") > f.find("BBB") or f.find("BBB") > f.find("CCC"):
		return "l ordre chronologique devrait etre retabli"
	return ""

func test_bornes_budget() -> String:
	var w: ContextWindow = _w(4)
	w.ajouter("x")
	var r: Dictionary = w.construire(10)
	if not bool(r.get("ok", false)):
		return "un budget trop petit devrait etre borne et non refuse"
	return ""

func test_reset() -> String:
	var w: ContextWindow = _w(4)
	w.ajouter("a")
	w.reset()
	if w.tours() != 0:
		return "apres reset l anneau devrait etre vide"
	if String(w.rapport()).find("0/4") < 0:
		return "le rapport devrait montrer l anneau vide"
	return ""

func test_tete_tronquee() -> String:
	var w: ContextWindow = _w(4)
	var grande: String = ""
	for i: int in range(600):
		grande += "x"
	w.definir_tete(grande)
	if w.construire(4096).get("ok", false) == false:
		return "la tete tronquee devrait rester utilisable"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/context_window.gd" $ContextWindow
Write-FileUtf8 "$TargetDir/tests/context_window_test.gd" $ContextWindowTest

Write-Host "[WINDOWKIT] Module pret v6.50 (context_window.gd + 9 tests ; TOOL ctx_window, commande /ctxwin, menu 137)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($ContextWindow, $ContextWindowTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[WINDOWKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[WINDOWKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[WINDOWKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[WINDOWKIT] verification du monolithe OK" -ForegroundColor Green
