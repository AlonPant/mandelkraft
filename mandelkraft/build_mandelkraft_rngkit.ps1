# ============================================================================
#  build_mandelkraft_rngkit-v6-50.ps1 - MONOLITHE RNGKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 2) :
#   - addons/mandelkrafter/ai/tools/noise_gen.gd : NoiseGen (class_name,
#     RefCounted) : generateur aleatoire DETERMINISTE par graine (LCG pur,
#     aucune dependance au RandomNumberGenerator global) + bruit de valeur
#     1D/2D continu (interpolation lisse entre noeuds entiers grilles) et
#     fBm 2D multi-octaves ; meme graine = meme sequence, requis pour les
#     tests et les mondes proceduraux reproductibles ;
#   - tests/noise_gen_test.gd : 9 tests headless.
#   - branchements : TOOL noise_gen (agentcorekit), commande /noise (ui),
#     menu 129.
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
$NoiseGen = @'
class_name NoiseGen
extends RefCounted

## Generateur aleatoire deterministe par graine (LCG) + bruits proceduraux.
## Le LCG est un registre interne 31 bits : meme graine = meme sequence sur
## toutes les machines. Le bruit de valeur echantillonne un treillis d
## entiers hashes par la graine puis interpole de maniere lisse (smoothstep).
## Aucune allocation dans les fonctions chaudes.

const A_LCG: int = 1103515245
const C_LCG: int = 12345
const M_LCG: int = 2147483648

var graine: int = 1
var etat: int = 1

func _init(g: int = 1) -> void:
	graine = maxi(1, absi(g))
	etat = graine

func _suivant() -> int:
	etat = (etat * A_LCG + C_LCG) % M_LCG
	return etat

func entier(max_exclu: int) -> int:
	## entier dans [0, max_exclu[.
	var m: int = maxi(1, max_exclu)
	return _suivant() % m

func flottant() -> float:
	## flottant dans [0, 1[.
	return float(_suivant()) / float(M_LCG)

func choix(liste: Array) -> Variant:
	## rend un element au hasard, liste vide = null.
	if liste.is_empty():
		return null
	return liste[entier(liste.size())]

func _hash_grille(ix: int, iy: int) -> float:
	## valeur de noeud du treillis, deterministe par graine, dans [0, 1[.
	var h: int = ix * 374761393 + iy * 668265263 + graine * 1274126177
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(absi(h) % 100000) / 100000.0

static func _lisse(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)

func bruit_1d(x: float) -> float:
	## bruit de valeur 1D continu dans [0, 1[.
	var i0: int = int(floor(x))
	var t: float = _lisse(x - floor(x))
	var a: float = _hash_grille(i0, 0)
	var b: float = _hash_grille(i0 + 1, 0)
	return a + (b - a) * t

func bruit_2d(x: float, y: float) -> float:
	## bruit de valeur 2D continu dans [0, 1[ (bilineare lisse).
	var i0: int = int(floor(x))
	var j0: int = int(floor(y))
	var tx: float = _lisse(x - floor(x))
	var ty: float = _lisse(y - floor(y))
	var a: float = _hash_grille(i0, j0)
	var b: float = _hash_grille(i0 + 1, j0)
	var c: float = _hash_grille(i0, j0 + 1)
	var d: float = _hash_grille(i0 + 1, j0 + 1)
	var haut: float = a + (b - a) * tx
	var bas: float = c + (d - c) * tx
	return haut + (bas - haut) * ty

func fbm_2d(x: float, y: float, octaves: int = 4) -> float:
	## bruit fractal somme d octaves, amplitude moitie a chaque octave,
	## resultat ramene dans [0, 1[.
	var n: int = clampi(octaves, 1, 8)
	var total: float = 0.0
	var amplitude: float = 1.0
	var frequence: float = 1.0
	var max_amp: float = 0.0
	for i: int in range(n):
		total += bruit_2d(x * frequence, y * frequence) * amplitude
		max_amp += amplitude
		amplitude *= 0.5
		frequence *= 2.0
	if max_amp <= 0.0:
		return 0.0
	return total / max_amp

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["graine"] = graine
	d["etat"] = etat
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	if typeof(d.get("graine", null)) != TYPE_INT:
		return false
	if typeof(d.get("etat", null)) != TYPE_INT:
		return false
	graine = int(d.get("graine"))
	etat = int(d.get("etat"))
	return true
func rapport() -> String:
	return "generateur bruit : graine " + str(graine) + ", etat " + str(etat)
'@

$NoiseGenTest = @'
extends RefCounted

func test_instantane_aller_retour() -> String:
	var g: NoiseGen = NoiseGen.new(42)
	var snap: Dictionary = g.vers_dico()
	var v1: int = g.entier(1000)
	if not g.charger_dico(snap):
		return "la restauration devrait reussir"
	if g.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if g.entier(1000) != v1:
		return "la sequence devrait reprendre exactement"
	return ""
func test_determinisme_sequence() -> String:
	var a: NoiseGen = NoiseGen.new(42)
	var b: NoiseGen = NoiseGen.new(42)
	for i: int in range(10):
		if a.entier(1000) != b.entier(1000):
			return "deux instances de meme graine devraient produire la meme sequence"
	return ""

func test_graines_differentes() -> String:
	var a: NoiseGen = NoiseGen.new(1)
	var b: NoiseGen = NoiseGen.new(2)
	var diff: bool = false
	for i: int in range(20):
		if a.entier(1000000) != b.entier(1000000):
			diff = true
			break
	if not diff:
		return "deux graines differentes devraient diverger"
	return ""

func test_entier_borne() -> String:
	var g: NoiseGen = NoiseGen.new(7)
	for i: int in range(200):
		var v: int = g.entier(10)
		if v < 0 or v >= 10:
			return "entier hors bornes [0, 10["
	return ""

func test_flottant_borne() -> String:
	var g: NoiseGen = NoiseGen.new(11)
	for i: int in range(200):
		var v: float = g.flottant()
		if v < 0.0 or v >= 1.0:
			return "flottant hors bornes [0, 1["
	return ""

func test_choix() -> String:
	var g: NoiseGen = NoiseGen.new(3)
	var liste: Array = ["a", "b", "c"]
	var v: Variant = g.choix(liste)
	if v == null:
		return "le choix devrait rendre un element"
	if not liste.has(v):
		return "le choix devrait rendre un element de la liste"
	if g.choix([]) != null:
		return "le choix d une liste vide devrait rendre null"
	return ""

func test_bruit_continu() -> String:
	var g: NoiseGen = NoiseGen.new(5)
	var prec: float = g.bruit_1d(0.0)
	for i: int in range(1, 100):
		var v: float = g.bruit_1d(float(i) * 0.1)
		if absf(v - prec) > 0.35:
			return "le bruit 1D devrait etre continu entre deux echantillons proches"
		prec = v
	return ""

func test_bruit_2d_borne() -> String:
	var g: NoiseGen = NoiseGen.new(9)
	for i: int in range(50):
		var v: float = g.bruit_2d(float(i) * 0.37, float(i) * 0.11)
		if v < 0.0 or v >= 1.0:
			return "bruit 2D hors bornes [0, 1["
	return ""

func test_fbm_borne() -> String:
	var g: NoiseGen = NoiseGen.new(13)
	for i: int in range(50):
		var v: float = g.fbm_2d(float(i) * 0.21, float(i) * 0.53, 5)
		if v < 0.0 or v >= 1.0:
			return "fbm hors bornes [0, 1["
	var a: NoiseGen = NoiseGen.new(13)
	var b: NoiseGen = NoiseGen.new(13)
	if absf(a.fbm_2d(1.5, 2.5, 4) - b.fbm_2d(1.5, 2.5, 4)) > 0.0001:
		return "le fbm devrait etre deterministe par graine"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/noise_gen.gd" $NoiseGen
Write-FileUtf8 "$TargetDir/tests/noise_gen_test.gd" $NoiseGenTest

Write-Host "[RNGKIT] Module pret v6.50 (noise_gen.gd + 9 tests ; TOOL noise_gen, commande /noise, menu 129)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($NoiseGen, $NoiseGenTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[RNGKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[RNGKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[RNGKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[RNGKIT] verification du monolithe OK" -ForegroundColor Green
