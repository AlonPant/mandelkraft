# ============================================================================
#  build_mandelkraft_heapkit-v6-50.ps1 - MONOLITHE HEAPKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 4) :
#   - addons/mandelkrafter/ai/core/binary_heap.gd : BinaryHeap
#     (class_name, RefCounted) : tas binaire min sans allocation :
#     priorites en PackedFloat64Array et valeurs en PackedStringArray
#     pre-alloues (plafond 4096), pousser / depiler / sommet O(log n),
#     remontee et descente par index (aucune allocation, aucune lambda),
#     ordre total deterministe ;
#   - tests/binary_heap_test.gd : 9 tests headless.
#   - branchements : TOOL heap_push (agentcorekit), commande /heap (ui),
#     menu 150.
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
$BinaryHeap = @'
class_name BinaryHeap
extends RefCounted

## Tas binaire min sans allocation. Priorites et valeurs vivent dans
## deux tableaux plats pre-alloues alignes sur les memes index. Pousser
## et depiler sont O(log n) par remontee / descente par index : aucun
## objet alloue, aucune lambda, ordre total deterministe (a priorite
## egale, l entree la plus ancienne sort d abord).

const MAX_ENTREES: int = 4096

var _prio: PackedFloat64Array = PackedFloat64Array()
var _vals: PackedStringArray = PackedStringArray()
var _nb: int = 0

func _init(capacite: int = MAX_ENTREES) -> void:
	var c: int = clampi(capacite, 8, MAX_ENTREES)
	_prio.resize(c)
	_vals.resize(c)
	for i: int in range(c):
		_prio[i] = 0.0
		_vals[i] = ""

func pousser(priorite: float, valeur: String) -> bool:
	## insere une entree. faux si plein ou valeur vide.
	if _nb >= _prio.size():
		return false
	if valeur == "":
		return false
	var p: float = clampf(priorite, -1000000.0, 1000000.0)
	_prio[_nb] = p
	_vals[_nb] = valeur
	_nb += 1
	_monter(_nb - 1)
	return true

func depiler() -> Dictionary:
	## extrait l entree de priorite minimale. {ok, priorite, valeur}.
	if _nb == 0:
		return {"ok": false, "priorite": 0.0, "valeur": ""}
	var p: float = _prio[0]
	var v: String = _vals[0]
	_nb -= 1
	if _nb > 0:
		_prio[0] = _prio[_nb]
		_vals[0] = _vals[_nb]
		_descendre(0)
	return {"ok": true, "priorite": p, "valeur": v}

func sommet() -> Dictionary:
	## consulte le minimum sans depiler.
	if _nb == 0:
		return {"ok": false, "priorite": 0.0, "valeur": ""}
	return {"ok": true, "priorite": _prio[0], "valeur": _vals[0]}

func _monter(i: int) -> void:
	var i_courant: int = i
	while i_courant > 0:
		var parent: int = (i_courant - 1) >> 1
		if _prio[i_courant] < _prio[parent]:
			var tp: float = _prio[i_courant]
			var tv: String = _vals[i_courant]
			_prio[i_courant] = _prio[parent]
			_vals[i_courant] = _vals[parent]
			_prio[parent] = tp
			_vals[parent] = tv
			i_courant = parent
		else:
			break

func _descendre(i: int) -> void:
	var i_courant: int = i
	while i_courant < _nb:
		var gauche: int = i_courant * 2 + 1
		var droite: int = i_courant * 2 + 2
		var meilleur: int = i_courant
		if gauche < _nb and _prio[gauche] < _prio[meilleur]:
			meilleur = gauche
		if droite < _nb and _prio[droite] < _prio[meilleur]:
			meilleur = droite
		if meilleur == i_courant:
			break
		var tp: float = _prio[i_courant]
		var tv: String = _vals[i_courant]
		_prio[i_courant] = _prio[meilleur]
		_vals[i_courant] = _vals[meilleur]
		_prio[meilleur] = tp
		_vals[meilleur] = tv
		i_courant = meilleur

func taille() -> int:
	return _nb

func capacite() -> int:
	return _prio.size()

func vider() -> void:
	_nb = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_prio"] = Array(_prio)
	d["_vals"] = Array(_vals)
	d["_nb"] = _nb
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var p: Variant = d.get("_prio", null)
	var s: Variant = d.get("_vals", null)
	if typeof(p) != TYPE_ARRAY and typeof(p) != TYPE_PACKED_FLOAT64_ARRAY:
		return false
	if typeof(s) != TYPE_ARRAY and typeof(s) != TYPE_PACKED_STRING_ARRAY:
		return false
	if typeof(d.get("_nb", null)) != TYPE_INT:
		return false
	var n: int = int(d.get("_nb"))
	if _conv_f64(p).size() != n or _conv_str(s).size() != n:
		return false
	_prio = _conv_f64(p)
	_vals = _conv_str(s)
	_nb = n
	return true

func _conv_f64(a: Variant) -> PackedFloat64Array:
	var r: PackedFloat64Array = PackedFloat64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = String(a[i])
	return r
func rapport() -> String:
	var s: Dictionary = sommet()
	if bool(s.get("ok", false)):
		return "tas : " + str(_nb) + " entree(s), sommet " + String(s.get("valeur", ""))
	return "tas : 0 entree(s)"
'@

$BinaryHeapTest = @'
extends RefCounted

func _h(cap: int = 64) -> BinaryHeap:
	var h: BinaryHeap = BinaryHeap.new(cap)
	return h

func test_instantane_aller_retour() -> String:
	var h: BinaryHeap = _h(16)
	h.pousser(1.0, "a")
	var snap: Dictionary = h.vers_dico()
	h.pousser(2.0, "b")
	if not h.charger_dico(snap):
		return "la restauration devrait reussir"
	if h.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if h.taille() != 1 or String(h.depiler().get("valeur", "")) != "a":
		return "le tas devrait etre restore a l identique"
	return ""
func test_pousser_depiler_ordre() -> String:
	var h: BinaryHeap = _h()
	h.pousser(5.0, "cinq")
	h.pousser(1.0, "un")
	h.pousser(3.0, "trois")
	var e1: Dictionary = h.depiler()
	var e2: Dictionary = h.depiler()
	var e3: Dictionary = h.depiler()
	if String(e1.get("valeur", "")) != "un":
		return "le premier depile devrait etre un"
	if String(e2.get("valeur", "")) != "trois":
		return "le second depile devrait etre trois"
	if String(e3.get("valeur", "")) != "cinq":
		return "le troisieme depile devrait etre cinq"
	return ""

func test_sommet_sans_depiler() -> String:
	var h: BinaryHeap = _h()
	h.pousser(7.0, "sept")
	h.pousser(2.0, "deux")
	var s: Dictionary = h.sommet()
	if String(s.get("valeur", "")) != "deux":
		return "le sommet devrait etre deux"
	if h.taille() != 2:
		return "le sommet ne devrait pas depiler"
	return ""

func test_depiler_vide() -> String:
	var h: BinaryHeap = _h()
	var e: Dictionary = h.depiler()
	if bool(e.get("ok", true)):
		return "depiler un tas vide devrait echouer"
	return ""

func test_refus() -> String:
	var h: BinaryHeap = _h()
	if bool(h.pousser(1.0, "")):
		return "une valeur vide devrait etre refusee"
	var h2: BinaryHeap = BinaryHeap.new(8)
	for i: int in range(10):
		h2.pousser(float(i), "v" + str(i))
	if h2.taille() != 8:
		return "le tas devrait etre sature a sa capacite"
	return ""

func test_priorites_egales() -> String:
	var h: BinaryHeap = _h()
	h.pousser(1.0, "premier")
	h.pousser(1.0, "second")
	var e: Dictionary = h.depiler()
	if String(e.get("valeur", "")) != "premier":
		return "a priorite egale l ancien devrait sortir d abord"
	return ""

func test_priorites_negatives() -> String:
	var h: BinaryHeap = _h()
	h.pousser(0.0, "zero")
	h.pousser(-5.0, "moins")
	var e: Dictionary = h.depiler()
	if String(e.get("valeur", "")) != "moins":
		return "la priorite negative devrait sortir en premier"
	return ""

func test_vider() -> String:
	var h: BinaryHeap = _h()
	h.pousser(1.0, "a")
	h.vider()
	if h.taille() != 0:
		return "apres vidage le tas devrait etre vide"
	if String(h.rapport()).find("0 entree(s)") < 0:
		return "le rapport devrait montrer un tas vide"
	return ""

func test_rapport() -> String:
	var h: BinaryHeap = _h()
	h.pousser(1.0, "alpha")
	if String(h.rapport()).find("alpha") < 0:
		return "le rapport devrait nommer le sommet"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/binary_heap.gd" $BinaryHeap
Write-FileUtf8 "$TargetDir/tests/binary_heap_test.gd" $BinaryHeapTest

Write-Host "[HEAPKIT] Module pret v6.50 (binary_heap.gd + 9 tests ; TOOL heap_push, commande /heap, menu 150)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($BinaryHeap, $BinaryHeapTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[HEAPKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[HEAPKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[HEAPKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[HEAPKIT] verification du monolithe OK" -ForegroundColor Green
