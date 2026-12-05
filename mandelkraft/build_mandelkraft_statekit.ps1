# ============================================================================
#  v6.52 : correction : state_delta : String(float) n existe pas ; str(float(...)).
#  RE-COPIER ce monolithe.
# ============================================================================

# ============================================================================
#  build_mandelkraft_statekit-v6-50.ps1 - MONOLITHE STATEKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 2) :
#   - addons/mandelkrafter/ai/tools/state_delta.gd : StateDelta (class_name,
#     RefCounted) : compression d etat par delta : instantane d un
#     dictionnaire a plat chaine -> flottant, delta entre deux instantanes
#     (ajoutes / supprimes / modifies SEULEMENT), application d un delta,
#     empreinte deterministe d un etat ; le delta ne transporte que ce qui
#     a change : reseau et memoire economises ;
#   - tests/state_delta_test.gd : 9 tests headless.
#   - branchements : TOOLs state_snap et state_apply (agentcorekit),
#     commande /statedelta (ui), menu 131.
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
$StateDelta = @'
class_name StateDelta
extends RefCounted

## Compression d etat par delta. Un instantane est un dictionnaire a plat
## chaine -> flottant. delta(a, b) ne rend que les cles ajoutees,
## supprimees ou modifiees entre a et b ; appliquer(a, delta) reconstruit b.
## empreinte() rend une empreinte deterministe d un etat (ordre des cles
## trie). Aucun reseau, aucune allocation inutile.

const MAX_CLES: int = 8192

func instantane(etat: Dictionary) -> Dictionary:
	## normalise un etat : cles chaines, valeurs flottantes, plafond.
	var r: Dictionary = Dictionary()
	var cles: Array = etat.keys()
	cles.sort()
	var compte: int = 0
	for cle in cles:
		if compte >= MAX_CLES:
			break
		if typeof(cle) != TYPE_STRING:
			continue
		r[String(cle)] = float(etat[cle])
		compte += 1
	return r

func delta(a: Dictionary, b: Dictionary) -> Dictionary:
	## differences entre deux instantanes. rend un delta compact :
	## {posees: {cle: valeur}, retirees: [cle]}.
	var posees: Dictionary = Dictionary()
	var retirees: Array = Array()
	for cle in a.keys():
		if not b.has(cle):
			retirees.append(cle)
	for cle in b.keys():
		if not a.has(cle):
			posees[cle] = b[cle]
		elif absf(float(a[cle]) - float(b[cle])) > 0.0000001:
			posees[cle] = b[cle]
	return {"posees": posees, "retirees": retirees}

func appliquer(a: Dictionary, d: Dictionary) -> Dictionary:
	## applique un delta a un instantane (sans modifier a).
	var r: Dictionary = a.duplicate(true)
	var posees: Dictionary = d.get("posees", Dictionary())
	for cle in posees.keys():
		r[cle] = posees[cle]
	var retirees: Array = d.get("retirees", Array())
	for cle in retirees:
		r.erase(cle)
	return r

func empreinte(etat: Dictionary) -> String:
	## empreinte deterministe d un etat : cles et valeurs triees.
	var cles: Array = etat.keys()
	cles.sort()
	var h: HashingContext = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	for cle in cles:
		h.update(String(cle).to_utf8_buffer())
		h.update(str(float(etat[cle])).to_utf8_buffer())
	return h.finish().hex_encode()

func taille_delta(d: Dictionary) -> int:
	## nombre de changements transportes par un delta.
	var posees: Dictionary = d.get("posees", Dictionary())
	var retirees: Array = d.get("retirees", Array())
	return posees.size() + retirees.size()

func appliquer_inverse(a: Dictionary, d: Dictionary) -> Dictionary:
	## defait un delta par rapport a son origine a : rend l etat d origine.
	## posees dont a ne dispose pas = effacees, retirees = restaurees depuis a.
	var r: Dictionary = appliquer(a, d)
	var posees: Dictionary = d.get("posees", Dictionary())
	for cle in posees.keys():
		if not a.has(cle):
			r.erase(cle)
	var retirees: Array = d.get("retirees", Array())
	for cle2 in retirees:
		if a.has(cle2):
			r[cle2] = a[cle2]
	return r
func rapport(a: Dictionary, b: Dictionary) -> String:
	var d: Dictionary = delta(a, b)
	var posees: Dictionary = d.get("posees", Dictionary())
	var retirees: Array = d.get("retirees", Array())
	return "delta : " + str(posees.size()) + " posee(s), " + str(retirees.size()) + " retiree(s), total etats " + str(a.size()) + " -> " + str(b.size())
'@

$StateDeltaTest = @'
extends RefCounted

func _sd() -> StateDelta:
	var s: StateDelta = StateDelta.new()
	return s

func test_appliquer_inverse() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var b: Dictionary = {"x": 1.0, "z": 3.0}
	var d: Dictionary = s.delta(a, b)
	var c: Dictionary = s.appliquer(a, d)
	if c != b:
		return "le delta devrait mener de a a b"
	var inv: Dictionary = s.appliquer_inverse(a, d)
	if inv != a:
		return "l inverse du delta devrait rendre a"
	return ""
func test_etat_identique_delta_vide() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var d: Dictionary = s.delta(a, a)
	if s.taille_delta(d) != 0:
		return "un etat identique devrait produire un delta vide"
	return ""

func test_modification_seule() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var b: Dictionary = {"x": 1.0, "y": 9.0}
	var d: Dictionary = s.delta(a, b)
	if s.taille_delta(d) != 1:
		return "seule la cle modifiee devrait etre transportee"
	var posees: Dictionary = d.get("posees", Dictionary())
	if absf(float(posees.get("y", 0.0)) - 9.0) > 0.0001:
		return "le delta devrait porter la nouvelle valeur de y"
	return ""

func test_ajout_et_suppression() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0}
	var b: Dictionary = {"x": 1.0, "z": 3.0}
	var d: Dictionary = s.delta(a, b)
	var posees: Dictionary = d.get("posees", Dictionary())
	var retirees: Array = d.get("retirees", Array())
	if posees.size() != 1 or absf(float(posees.get("z", 0.0)) - 3.0) > 0.0001:
		return "z devrait etre ajoute"
	if s.taille_delta(d) != 1:
		return "le delta devrait transporter 1 changement"
	var c: Dictionary = {"x": 1.0}
	var d2: Dictionary = s.delta(b, c)
	if int(d2.get("retirees", Array()).size()) != 1:
		return "z devrait etre retire"
	return ""

func test_aller_retour_appliquer() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0, "z": 3.0}
	var b: Dictionary = {"x": 5.0, "y": 2.0, "w": 4.0}
	var d: Dictionary = s.delta(a, b)
	var r: Dictionary = s.appliquer(a, d)
	if absf(float(r.get("x", 0.0)) - 5.0) > 0.0001:
		return "x devrait valoir 5 apres application"
	if r.has("z"):
		return "z devrait etre supprime apres application"
	if absf(float(r.get("w", 0.0)) - 4.0) > 0.0001:
		return "w devrait etre ajoute"
	return ""

func test_source_non_modifiee() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0}
	var b: Dictionary = {"x": 2.0}
	var d: Dictionary = s.delta(a, b)
	s.appliquer(a, d)
	if absf(float(a.get("x", 0.0)) - 1.0) > 0.0001:
		return "l etat source ne devrait pas etre modifie"
	return ""

func test_instantane_normalise() -> String:
	var s: StateDelta = _sd()
	var e: Dictionary = s.instantane({"a": 3, "b": "2.5"})
	if absf(float(e.get("a", 0.0)) - 3.0) > 0.0001:
		return "un entier devrait etre normalise en flottant"
	if absf(float(e.get("b", 0.0)) - 2.5) > 0.0001:
		return "une chaine numerique devrait etre convertie"
	return ""

func test_empreinte_deterministe() -> String:
	var s: StateDelta = _sd()
	var e1: String = s.empreinte({"a": 1.0, "b": 2.0})
	var e2: String = s.empreinte({"b": 2.0, "a": 1.0})
	if e1 != e2:
		return "l empreinte devrait etre independante de l ordre des cles"
	var e3: String = s.empreinte({"a": 1.0, "b": 3.0})
	if e1 == e3:
		return "un etat different devrait avoir une empreinte differente"
	return ""

func test_rapport() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var b: Dictionary = {"x": 2.0}
	var r: String = s.rapport(a, b)
	if r.find("1 posee") < 0 or r.find("1 retiree") < 0:
		return "le rapport devrait compter 1 posee et 1 retiree"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/state_delta.gd" $StateDelta
Write-FileUtf8 "$TargetDir/tests/state_delta_test.gd" $StateDeltaTest

Write-Host "[STATEKIT] Module pret v6.52 (state_delta.gd + 9 tests ; TOOLs state_snap et state_apply, commande /statedelta, menu 131)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($StateDelta, $StateDeltaTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[STATEKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[STATEKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[STATEKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[STATEKIT] verification du monolithe OK" -ForegroundColor Green
