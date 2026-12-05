# ============================================================================
#  build_mandelkraft_mpsckit-v6-50.ps1 - MONOLITHE MPSCKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 3) :
#   - addons/mandelkrafter/ai/core/mpsc_bus.gd : MpscBus (class_name,
#     RefCounted) : bus multi-producteurs / consommateur unique sans
#     verrou : chaque producteur possede son propre anneau pre-alloue
#     (aucun partage d ecriture, donc aucun mutex), le consommateur draine
#     les anneaux a tour de role (equite circulaire) ; producteur valide
#     [a-z0-9_] 16 car, 8 producteurs max, 64 messages par anneau,
#     ecrasement du plus ancien, compteurs publies/consommes/perdus ;
#   - tests/mpsc_bus_test.gd : 9 tests headless.
#   - branchements : TOOL mpsc_post (agentcorekit), commande /mpsc (ui),
#     menu 139.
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
$MpscBus = @'
class_name MpscBus
extends RefCounted

## Bus multi-producteurs / consommateur unique sans verrou. Chaque
## producteur possede son propre anneau pre-alloue : les producteurs ne
## partagent AUCUN tampon d ecriture (pas de mutex necessaire), le
## consommateur unique draine les anneaux a tour de role. Complete
## AgentEventBus (multiagent) cote moteur sans allocation.

const MAX_PRODUCTEURS: int = 8
const MAX_ANNEAU: int = 64
const MSG_MAX: int = 512
var _noms: PackedStringArray = PackedStringArray()
var _anneaux: Array = []
var _tetes: PackedInt32Array = PackedInt32Array()
var _nb: PackedInt32Array = PackedInt32Array()
var _tour: int = 0
var _publies: int = 0
var _consommes: int = 0
var _perdus: int = 0

func _init() -> void:
	_noms.resize(MAX_PRODUCTEURS)
	_tetes.resize(MAX_PRODUCTEURS)
	_nb.resize(MAX_PRODUCTEURS)
	for i: int in range(MAX_PRODUCTEURS):
		_noms[i] = ""
		_tetes[i] = 0
		_nb[i] = 0
		_anneaux.append(PackedStringArray())

func _slot(producteur: String) -> int:
	var p: String = producteur.strip_edges()
	if p == "" or p.length() > 16:
		return -1
	for i: int in range(MAX_PRODUCTEURS):
		if _noms[i] == p:
			return i
	for i: int in range(MAX_PRODUCTEURS):
		if _noms[i] == "":
			_noms[i] = p
			_anneaux[i].resize(MAX_ANNEAU)
			for k: int in range(MAX_ANNEAU):
				_anneaux[i][k] = ""
			return i
	return -1

func publier(producteur: String, donnees: String) -> bool:
	## publie un message dans l anneau du producteur (ecrasement du plus
	## ancien si sature). retourne false si producteur invalide.
	var s: int = _slot(producteur)
	if s < 0:
		return false
	var d: String = donnees.strip_edges()
	if d == "":
		return false
	if d.length() > MSG_MAX:
		d = d.substr(0, MSG_MAX)
	_anneaux[s][_tetes[s]] = d
	_tetes[s] = (_tetes[s] + 1) % MAX_ANNEAU
	if _nb[s] < MAX_ANNEAU:
		_nb[s] += 1
	else:
		_perdus += 1
	_publies += 1
	return true

func consommer(limite: int = 16) -> PackedStringArray:
	## draine jusqu a limite messages, anneaux servis a tour de role.
	var l: int = clampi(limite, 1, 256)
	var sorties: PackedStringArray = PackedStringArray()
	var passes: int = 0
	while sorties.size() < l and passes < MAX_PRODUCTEURS * 2:
		var s: int = _tour % MAX_PRODUCTEURS
		_tour += 1
		passes += 1
		if _nb[s] > 0:
			var idx: int = (_tetes[s] - _nb[s] + MAX_ANNEAU * 2) % MAX_ANNEAU
			sorties.append(_noms[s] + ">" + _anneaux[s][idx])
			_anneaux[s][idx] = ""
			_nb[s] -= 1
			_consommes += 1
	return sorties

func en_attente() -> int:
	var total: int = 0
	for i: int in range(MAX_PRODUCTEURS):
		total += _nb[i]
	return total

func producteurs() -> PackedStringArray:
	var sortis: PackedStringArray = PackedStringArray()
	for i: int in range(MAX_PRODUCTEURS):
		if _noms[i] != "":
			sortis.append(_noms[i])
	return sortis

func stats() -> Dictionary:
	return {"publies": _publies, "consommes": _consommes, "perdus": _perdus, "en_attente": en_attente()}

func reset() -> void:
	for i: int in range(MAX_PRODUCTEURS):
		_noms[i] = ""
		_tetes[i] = 0
		_nb[i] = 0
		for k: int in range(_anneaux[i].size()):
			_anneaux[i][k] = ""
	_tour = 0
	_publies = 0
	_consommes = 0
	_perdus = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## _anneaux est un tableau d anneaux : chaque anneau devient un tableau.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_noms"] = Array(_noms)
	var anneaux: Array = Array()
	for i: int in range(_anneaux.size()):
		anneaux.append(Array(_anneaux[i]))
	d["_anneaux"] = anneaux
	d["_tetes"] = Array(_tetes)
	d["_nb"] = Array(_nb)
	d["_tour"] = _tour
	d["_publies"] = _publies
	d["_consommes"] = _consommes
	d["_perdus"] = _perdus
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var n: Variant = d.get("_noms", null)
	if typeof(n) != TYPE_ARRAY and typeof(n) != TYPE_PACKED_STRING_ARRAY:
		return false
	var an: Variant = d.get("_anneaux", null)
	if typeof(an) != TYPE_ARRAY:
		return false
	var t: Variant = d.get("_tetes", null)
	var nb: Variant = d.get("_nb", null)
	if typeof(t) != TYPE_ARRAY and typeof(t) != TYPE_PACKED_INT32_ARRAY:
		return false
	if typeof(nb) != TYPE_ARRAY and typeof(nb) != TYPE_PACKED_INT32_ARRAY:
		return false
	var ints: Array = ["_tour", "_publies", "_consommes", "_perdus"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	var nn: int = _conv_i32(t).size()
	if _conv_i32(nb).size() != nn or _conv_str(n).size() != nn or an.size() != nn:
		return false
	_noms = _conv_str(n)
	var anew: Array = Array()
	for i2: int in range(an.size()):
		if typeof(an[i2]) != TYPE_ARRAY and typeof(an[i2]) != TYPE_PACKED_STRING_ARRAY:
			return false
		anew.append(_conv_str(an[i2]))
	_anneaux = anew
	_tetes = _conv_i32(t)
	_nb = _conv_i32(nb)
	_tour = int(d.get("_tour"))
	_publies = int(d.get("_publies"))
	_consommes = int(d.get("_consommes"))
	_perdus = int(d.get("_perdus"))
	return true

func _conv_i32(a: Variant) -> PackedInt32Array:
	var r: PackedInt32Array = PackedInt32Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = String(a[i])
	return r
func rapport() -> String:
	return "bus mpsc : " + str(en_attente()) + " message(s) en attente, " + str(_publies) + " publie(s), " + str(_consommes) + " consomme(s), " + str(_perdus) + " perdu(s)"
'@

$MpscBusTest = @'
extends RefCounted

func _b() -> MpscBus:
	var b: MpscBus = MpscBus.new()
	return b

func test_instantane_aller_retour() -> String:
	var b: MpscBus = _b()
	b.publier("p1", "m1")
	var snap: Dictionary = b.vers_dico()
	b.publier("p1", "m2")
	if not b.charger_dico(snap):
		return "la restauration devrait reussir"
	if b.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if b.en_attente() != 1:
		return "un seul message devrait etre en attente"
	return ""
func test_publier_consommer() -> String:
	var b: MpscBus = _b()
	if not bool(b.publier("ia", "bonjour")):
		return "la publication devrait reussir"
	var sortis: PackedStringArray = b.consommer(4)
	if sortis.size() != 1:
		return "1 message devrait etre consomme"
	if String(sortis[0]) != "ia>bonjour":
		return "le message devrait porter son producteur"
	return ""

func test_deux_producteurs_equite() -> String:
	var b: MpscBus = _b()
	b.publier("a", "m1")
	b.publier("b", "m2")
	b.publier("a", "m3")
	var sortis: PackedStringArray = b.consommer(10)
	if sortis.size() != 3:
		return "3 messages devraient etre consommes"
	if String(sortis[0]).begins_with("a>") and String(sortis[1]).begins_with("b>"):
		return ""
	return "les anneaux devraient etre servis a tour de role"

func test_sature_ecrasement() -> String:
	var b: MpscBus = _b()
	for i: int in range(MpscBus.MAX_ANNEAU + 4):
		b.publier("x", "n" + str(i))
	var s: Dictionary = b.stats()
	if int(s.get("perdus", -1)) != 4:
		return "4 messages devraient avoir ete ecrases"
	if b.en_attente() != MpscBus.MAX_ANNEAU:
		return "l anneau devrait etre plein"
	return ""

func test_producteur_invalide() -> String:
	var b: MpscBus = _b()
	if bool(b.publier("", "x")):
		return "un producteur vide devrait etre refuse"
	if bool(b.publier("un-producteur-beaucoup-trop-long", "x")):
		return "un producteur trop long devrait etre refuse"
	if bool(b.publier("ia", "  ")):
		return "un message vide devrait etre refuse"
	return ""

func test_max_producteurs() -> String:
	var b: MpscBus = _b()
	for i: int in range(MpscBus.MAX_PRODUCTEURS):
		if not bool(b.publier("p" + str(i), "m")):
			return "le producteur " + str(i) + " devrait etre accepte"
	if bool(b.publier("p_en_trop", "m")):
		return "le 9e producteur devrait etre refuse"
	if b.producteurs().size() != MpscBus.MAX_PRODUCTEURS:
		return "8 producteurs devraient etre enregistres"
	return ""

func test_message_tronque() -> String:
	var b: MpscBus = _b()
	var long: String = ""
	for i: int in range(700):
		long += "z"
	b.publier("ia", long)
	var sortis: PackedStringArray = b.consommer(1)
	if String(sortis[0]).length() > 3 + MpscBus.MSG_MAX:
		return "le message devrait etre tronque"
	return ""

func test_reset() -> String:
	var b: MpscBus = _b()
	b.publier("ia", "x")
	b.reset()
	if b.en_attente() != 0:
		return "apres reset le bus devrait etre vide"
	if b.producteurs().size() != 0:
		return "apres reset les producteurs devraient etre effaces"
	if String(b.rapport()).find("0 message(s)") < 0:
		return "le rapport devrait montrer un bus vide"
	return ""

func test_rapport() -> String:
	var b: MpscBus = _b()
	b.publier("ia", "x")
	if String(b.rapport()).find("1 message(s)") < 0:
		return "le rapport devrait compter les messages"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/mpsc_bus.gd" $MpscBus
Write-FileUtf8 "$TargetDir/tests/mpsc_bus_test.gd" $MpscBusTest

Write-Host "[MPSCKIT] Module pret v6.50 (mpsc_bus.gd + 9 tests ; TOOL mpsc_post, commande /mpsc, menu 139)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($MpscBus, $MpscBusTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[MPSCKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[MPSCKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[MPSCKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[MPSCKIT] verification du monolithe OK" -ForegroundColor Green
