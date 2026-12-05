# ============================================================================
#  build_mandelkraft_ringkit-v6-50.ps1 - MONOLITHE RINGKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 2) :
#   - addons/mandelkrafter/ai/core/message_ring.gd : MessageRing (class_name,
#     RefCounted) : file circulaire d evenements pre-allouee (tableaux fixes
#     canal + charge utile), publication et consommation FIFO sur le fil
#     principal, ecrasement du plus ancien quand la file sature (compteur
#     d ecrasements), AUCUN Mutex ni thread : mono-fil par conception ;
#   - tests/message_ring_test.gd : 9 tests headless.
#   - branchements : TOOLs ring_post et ring_drain (agentcorekit), commande
#     /ring (ui), menu 127.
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
$MessageRing = @'
class_name MessageRing
extends RefCounted

## File circulaire d evenements sans allocation. Les emplacements sont
## pre-alloues une seule fois (canal entier + charge utile chaine). La
## publication ecrase le plus ancien quand la file sature. La consommation
## est FIFO. Mono-fil par conception : AUCUN Mutex, AUCUN thread. Complement
## d AgentEventBus pour les flux a tres haute frequence du fil principal.

const CAPACITE: int = 256

var canal: PackedInt64Array = PackedInt64Array()
var charge: PackedStringArray = PackedStringArray()
var tete: int = 0
var queue: int = 0
var taille: int = 0
var ecrasements: int = 0

func _init(capacite: int = CAPACITE) -> void:
	var nc: int = clampi(capacite, 4, 65536)
	canal.resize(nc)
	charge.resize(nc)

func publier(c: int, payload: String) -> bool:
	## publie un evenement. ecrase le plus ancien si la file sature.
	if c < 0:
		return false
	if taille == canal.size():
		queue = (queue + 1) % canal.size()
		taille -= 1
		ecrasements += 1
	canal[tete] = c
	charge[tete] = payload
	tete = (tete + 1) % canal.size()
	taille += 1
	return true

func consommer() -> Dictionary:
	## consomme l evenement le plus ancien. file vide = refus explicite.
	if taille == 0:
		return {"ok": false, "erreur": "file vide"}
	var c: int = int(canal[queue])
	var p: String = charge[queue]
	queue = (queue + 1) % canal.size()
	taille -= 1
	return {"ok": true, "erreur": "", "canal": c, "charge": p}

func vider() -> void:
	tete = 0
	queue = 0
	taille = 0

func nb_ecrasements() -> int:
	return ecrasements

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["canal"] = Array(canal)
	d["charge"] = Array(charge)
	d["tete"] = tete
	d["queue"] = queue
	d["taille"] = taille
	d["ecrasements"] = ecrasements
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var c: Variant = d.get("canal", null)
	if typeof(c) != TYPE_ARRAY and typeof(c) != TYPE_PACKED_INT64_ARRAY:
		return false
	var ch: Variant = d.get("charge", null)
	if typeof(ch) != TYPE_ARRAY and typeof(ch) != TYPE_PACKED_STRING_ARRAY:
		return false
	var ints: Array = ["tete", "queue", "taille", "ecrasements"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	canal = _conv_i64(c)
	charge = _conv_str(ch)
	tete = int(d.get("tete"))
	queue = int(d.get("queue"))
	taille = int(d.get("taille"))
	ecrasements = int(d.get("ecrasements"))
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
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
	return "file circulaire : " + str(taille) + " / " + str(canal.size()) + " evenement(s), " + str(ecrasements) + " ecrasement(s)"
'@

$MessageRingTest = @'
extends RefCounted

func _ring() -> MessageRing:
	var r: MessageRing = MessageRing.new(8)
	return r

func test_instantane_aller_retour() -> String:
	var r: MessageRing = _ring()
	r.publier(1, "a")
	var snap: Dictionary = r.vers_dico()
	r.publier(1, "b")
	if not r.charger_dico(snap):
		return "la restauration devrait reussir"
	if r.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	var c: Dictionary = r.consommer()
	if String(c.get("charge", "")) != "a":
		return "le premier message devrait etre restaure"
	return ""
func test_publier_consommer_fifo() -> String:
	var r: MessageRing = _ring()
	r.publier(1, "premier")
	r.publier(2, "second")
	var e1: Dictionary = r.consommer()
	var e2: Dictionary = r.consommer()
	if int(e1.get("canal", 0)) != 1:
		return "le premier evenement consomme devrait etre le canal 1"
	if int(e2.get("canal", 0)) != 2:
		return "le second evenement consomme devrait etre le canal 2"
	return ""

func test_charge_conservee() -> String:
	var r: MessageRing = _ring()
	r.publier(5, "bonjour")
	var e: Dictionary = r.consommer()
	if String(e.get("charge", "")) != "bonjour":
		return "la charge utile devrait etre conservee"
	return ""

func test_file_vide() -> String:
	var r: MessageRing = _ring()
	if bool(r.consommer().get("ok", true)):
		return "consommer une file vide devrait echouer"
	return ""

func test_ecrasement_plus_ancien() -> String:
	var r: MessageRing = _ring()
	for i: int in range(10):
		r.publier(i, "e" + str(i))
	if r.nb_ecrasements() != 2:
		return "2 ecrasements devraient etre comptes pour 10 publications dans une file de 8"
	var e: Dictionary = r.consommer()
	if int(e.get("canal", 0)) != 2:
		return "les deux plus anciens devraient avoir ete ecrases"
	return ""

func test_enchainement_circulaire() -> String:
	var r: MessageRing = _ring()
	for i: int in range(20):
		r.publier(i % 3, "p" + str(i))
	var vus: int = 0
	while bool(r.consommer().get("ok", false)):
		vus += 1
	if vus != 8:
		return "la file de 8 devrait rendre exactement 8 evenements"
	return ""

func test_canal_negatif_refuse() -> String:
	var r: MessageRing = _ring()
	if r.publier(-1, "x"):
		return "un canal negatif devrait etre refuse"
	return ""

func test_vider() -> String:
	var r: MessageRing = _ring()
	r.publier(1, "a")
	r.publier(2, "b")
	r.vider()
	if r.consommer().get("ok", false):
		return "la file videe devrait etre vide"
	if String(r.rapport()).find("0 / 8") < 0:
		return "le rapport devrait afficher une file vide"
	return ""

func test_rapport_ecrasements() -> String:
	var r: MessageRing = _ring()
	for i: int in range(12):
		r.publier(1, "x")
	if String(r.rapport()).find("4 ecrasement") < 0:
		return "le rapport devrait afficher 4 ecrasements"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/message_ring.gd" $MessageRing
Write-FileUtf8 "$TargetDir/tests/message_ring_test.gd" $MessageRingTest

Write-Host "[RINGKIT] Module pret v6.50 (message_ring.gd + 9 tests ; TOOLs ring_post et ring_drain, commande /ring, menu 127)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($MessageRing, $MessageRingTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[RINGKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[RINGKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[RINGKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[RINGKIT] verification du monolithe OK" -ForegroundColor Green
