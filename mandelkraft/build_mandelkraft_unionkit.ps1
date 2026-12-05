# ============================================================================
#  build_mandelkraft_unionkit-v6-51.ps1 - MONOLITHE UNIONKIT v6.51
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche utilitaires purs, lot 5) :
#   - addons/mandelkrafter/ai/core/union_find.gd : UnionFind (class_name,
#     RefCounted) : ensembles disjoints par tableaux plats PackedInt64Array,
#     union par taille, compression de chemin, comptage de groupes ;
#   - tests/union_find_test.gd : 9 tests headless.
#   - branchements : TOOL union (agentcorekit), commande /union (ui),
#     menu 156.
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
$UnionFind = @'
class_name UnionFind
extends RefCounted

## Ensemble disjoints (union-find) par tableaux plats, union par taille
## et compression de chemin. Elements : entiers de 0 a n-1. Aucune
## allocation apres redemarrer, utilisable depuis un thread du pool.

const MAX_ELEMENTS: int = 100000

var _parent: PackedInt64Array = PackedInt64Array()
var _taille: PackedInt64Array = PackedInt64Array()
var _groupes: int = 0

func _init(n: int = 0) -> void:
	redemarrer(n)

func redemarrer(n: int) -> void:
	## n elements isoles (n borne 0 a 100000).
	var k: int = clampi(n, 0, MAX_ELEMENTS)
	_parent.resize(k)
	_taille.resize(k)
	for i: int in range(k):
		_parent[i] = i
		_taille[i] = 1
	_groupes = k

func trouver(x: int) -> int:
	## representant du groupe de x (-1 hors bornes), chemin compresse.
	if x < 0 or x >= _parent.size():
		return -1
	var racine: int = x
	while int(_parent[racine]) != racine:
		racine = int(_parent[racine])
	var courant: int = x
	while int(_parent[courant]) != racine:
		var suivant: int = int(_parent[courant])
		_parent[courant] = racine
		courant = suivant
	return racine

func union(a: int, b: int) -> bool:
	## fusionne les groupes de a et b (true si deux groupes differents fusionnes).
	var ra: int = trouver(a)
	var rb: int = trouver(b)
	if ra < 0 or rb < 0:
		return false
	if ra == rb:
		return false
	if int(_taille[ra]) < int(_taille[rb]):
		var tmp: int = ra
		ra = rb
		rb = tmp
	_parent[rb] = ra
	_taille[ra] = int(_taille[ra]) + int(_taille[rb])
	_groupes -= 1
	return true

func connectes(a: int, b: int) -> bool:
	## true si a et b appartiennent au meme groupe.
	var ra: int = trouver(a)
	var rb: int = trouver(b)
	if ra < 0 or rb < 0:
		return false
	return ra == rb

func taille_groupe(x: int) -> int:
	## nombre d elements du groupe de x (0 hors bornes).
	var r: int = trouver(x)
	if r < 0:
		return 0
	return int(_taille[r])

func groupes() -> int:
	## nombre de groupes distincts.
	return _groupes

func elements() -> int:
	## nombre total d elements.
	return _parent.size()

func rapport() -> String:
	return "union-find pret : " + str(_groupes) + " groupe(s) sur " + str(_parent.size()) + " element(s)"
'@

$UnionFindTest = @'
extends RefCounted

func _c(n: int) -> UnionFind:
	var u: UnionFind = UnionFind.new(n)
	return u

func test_isoles() -> String:
	var u: UnionFind = _c(5)
	if u.groupes() != 5:
		return "5 elements isoles devraient faire 5 groupes"
	if u.connectes(0, 1):
		return "des elements isoles ne devraient pas etre connectes"
	return ""

func test_union_fusionne() -> String:
	var u: UnionFind = _c(5)
	if not u.union(0, 1):
		return "la premiere union devrait reussir"
	if u.union(0, 1):
		return "refusionner les memes groupes devrait echouer"
	if not u.connectes(0, 1):
		return "0 et 1 devraient etre connectes"
	if u.groupes() != 4:
		return "il devrait rester 4 groupes"
	return ""

func test_hors_bornes() -> String:
	var u: UnionFind = _c(3)
	if u.trouver(-1) != -1:
		return "trouver -1 devrait rendre -1"
	if u.trouver(3) != -1:
		return "trouver 3 sur 3 elements devrait rendre -1"
	if u.union(0, 9):
		return "union avec un element hors bornes devrait echouer"
	if u.connectes(0, 9):
		return "des elements hors bornes ne devraient pas etre connectes"
	return ""

func test_taille_groupe() -> String:
	var u: UnionFind = _c(6)
	u.union(0, 1)
	u.union(1, 2)
	if u.taille_groupe(0) != 3:
		return "le groupe de 0 devrait contenir 3 elements"
	if u.taille_groupe(2) != 3:
		return "le groupe de 2 devrait contenir 3 elements"
	if u.taille_groupe(5) != 1:
		return "un element isole devrait faire un groupe de 1"
	if u.taille_groupe(99) != 0:
		return "un element hors bornes devrait rendre 0"
	return ""

func test_chaine() -> String:
	var u: UnionFind = _c(10)
	for i: int in range(9):
		u.union(i, i + 1)
	if u.groupes() != 1:
		return "une chaine complete devrait faire 1 groupe"
	if u.taille_groupe(0) != 10:
		return "le groupe devrait contenir les 10 elements"
	if not u.connectes(0, 9):
		return "les deux bouts de la chaine devraient etre connectes"
	return ""

func test_redemarrer() -> String:
	var u: UnionFind = _c(4)
	u.union(0, 1)
	u.redemarrer(4)
	if u.groupes() != 4:
		return "apres redemarrage les 4 groupes devraient revenir"
	if u.connectes(0, 1):
		return "apres redemarrage 0 et 1 ne devraient plus etre connectes"
	return ""

func test_zero_element() -> String:
	var u: UnionFind = _c(0)
	if u.groupes() != 0:
		return "aucun element devrait faire 0 groupe"
	if u.trouver(0) != -1:
		return "trouver sur un ensemble vide devrait rendre -1"
	return ""

func test_plafond() -> String:
	var u: UnionFind = _c(500000)
	if u.elements() != 100000:
		return "le plafond de 100000 elements devrait etre applique"
	return ""

func test_rapport() -> String:
	var u: UnionFind = _c(3)
	u.union(0, 1)
	if String(u.rapport()).find("2 groupe") < 0:
		return "le rapport devrait annoncer 2 groupes"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/union_find.gd" $UnionFind
Write-FileUtf8 "$TargetDir/tests/union_find_test.gd" $UnionFindTest

Write-Host "[UNIONKIT] Module pret v6.51 (union_find.gd + 9 tests ; TOOL union, commande /union, menu 156)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($UnionFind, $UnionFindTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[UNIONKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[UNIONKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[UNIONKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[UNIONKIT] verification du monolithe OK" -ForegroundColor Green
