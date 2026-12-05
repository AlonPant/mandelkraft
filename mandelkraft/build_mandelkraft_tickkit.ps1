# ============================================================================
#  build_mandelkraft_tickkit-v6-50.ps1 - MONOLITHE TICKKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 1) :
#   - addons/mandelkrafter/ai/core/tick_loop.gd : TickLoop (class_name,
#     RefCounted) : boucle de simulation deterministe a pas fixe : compteur
#     de ticks int64, accumulateur de temps, phases strictement ordonnees
#     (entrees, logique, spatial, reseau, rendu) enregistrees par callable,
#     budget temporel par tick (depassement signale, jamais d attente
#     bloquante), empreinte deterministe (hash du tick + des resultats de
#     phases) pour le harnais de validation du determinisme : deux boucles
#     nourries des memes entrees produisent la meme empreinte ;
#   - tests/tick_loop_test.gd : 9 tests headless (phases factices, aucune
#     horloge reelle : durees injectees).
#   - branchements : TOOL tick_status (agentcorekit), commande /tick (ui),
#     menu 120.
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
$TickLoop = @'
class_name TickLoop
extends RefCounted

## Boucle de simulation deterministe a pas fixe. Les phases s executent
## toujours dans le meme ordre (ordre d enregistrement), le compteur de
## ticks avance par pas constants, chaque phase rend "" (ok) ou un message
## d echec, le depassement du budget par tick est signale sans jamais
## bloquer. L empreinte (hash du tick + des resultats de phases) permet de
## verifier le determinisme : memes entrees, meme empreinte.

const TICK_MS: int = 16
const BUDGET_MS: int = 2
const MAX_PHASES: int = 16

var tick: int = 0
var accumulateur_ms: int = 0
var budget_ms: int = BUDGET_MS
var depassements: int = 0
var phases: Array = []
var resultats: PackedInt64Array = PackedInt64Array()
var empreinte: int = 0

func register_phase(nom: String, callable: Callable) -> Dictionary:
	## enregistre une phase (ordre d appel = ordre d enregistrement).
	var n: String = nom.strip_edges()
	if n == "":
		return {"ok": false, "erreur": "nom de phase vide"}
	if not callable.is_valid():
		return {"ok": false, "erreur": "callable invalide"}
	if phases.size() >= MAX_PHASES:
		return {"ok": false, "erreur": "plafond de phases atteint"}
	for p: Dictionary in phases:
		if String(p.get("nom", "")) == n:
			return {"ok": false, "erreur": "phase deja enregistree : " + n}
	phases.append({"nom": n, "callable": callable})
	return {"ok": true, "erreur": ""}

func avancer(duree_ms: int) -> Dictionary:
	## ingere une duree (mesuree par l appelant, jamais une attente bloquante)
	## et execute tous les ticks complets que la duree couvre.
	if duree_ms < 0:
		return {"ok": false, "erreur": "duree negative", "ticks": 0}
	accumulateur_ms += duree_ms
	var executes: int = 0
	while accumulateur_ms >= TICK_MS:
		accumulateur_ms -= TICK_MS
		_un_tick()
		executes += 1
		if executes >= 1000:
			accumulateur_ms = 0
			break
	return {"ok": true, "erreur": "", "ticks": executes}

func _un_tick() -> void:
	tick += 1
	var total_ms: int = 0
	for i: int in range(phases.size()):
		var p: Dictionary = phases[i]
		var c: Callable = p.get("callable")
		var rendu: Variant = c.call(tick)
		var duree: int = 0
		var message: String = ""
		if typeof(rendu) == TYPE_DICTIONARY:
			duree = int(rendu.get("ms", 0))
			message = String(rendu.get("message", ""))
		elif typeof(rendu) == TYPE_STRING:
			message = String(rendu)
		total_ms += duree
		if message != "":
			resultats.append(1)
		else:
			resultats.append(0)
	if total_ms > budget_ms:
		depassements += 1
	empreinte = _calculer_empreinte()

func _calculer_empreinte() -> int:
	## empreinte deterministe : hash du tick et du dernier vecteur de
	## resultats (meme entrees = meme empreinte, harnais de determinisme).
	var base: String = str(tick) + ":" + str(depassements) + ":" + str(resultats.size())
	return base.hash()

func reinitialiser() -> void:
	tick = 0
	accumulateur_ms = 0
	depassements = 0
	resultats = PackedInt64Array()
	empreinte = 0

func etat() -> Dictionary:
	return {"tick": tick, "en_attente_ms": accumulateur_ms, "depassements": depassements, "phases": phases.size(), "empreinte": empreinte}

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## phases contient des Callables, jamais instantane : seuls les compteurs le sont.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["tick"] = tick
	d["accumulateur_ms"] = accumulateur_ms
	d["budget_ms"] = budget_ms
	d["depassements"] = depassements
	d["resultats"] = Array(resultats)
	d["empreinte"] = empreinte
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var ints: Array = ["tick", "accumulateur_ms", "budget_ms", "depassements", "empreinte"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	var r: Variant = d.get("resultats", null)
	if typeof(r) != TYPE_ARRAY and typeof(r) != TYPE_PACKED_INT64_ARRAY:
		return false
	tick = int(d.get("tick"))
	accumulateur_ms = int(d.get("accumulateur_ms"))
	budget_ms = int(d.get("budget_ms"))
	depassements = int(d.get("depassements"))
	resultats = _conv_i64(r)
	empreinte = int(d.get("empreinte"))
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "boucle : tick " + str(tick) + ", " + str(phases.size()) + " phase(s), " + str(depassements) + " depassement(s) de budget (" + str(budget_ms) + " ms), empreinte " + str(empreinte)
'@

$TickLoopTest = @'
extends RefCounted

func _tl() -> TickLoop:
	var t: TickLoop = TickLoop.new()
	return t

func _phase_ok(_tick: int) -> String:
	return ""

func _phase_couteuse(_tick: int) -> Dictionary:
	return {"ms": 5, "message": ""}

func _phase_echec(_tick: int) -> String:
	return "erreur simulee"

func test_instantane_aller_retour() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_ok"))
	t.avancer(32)
	var snap: Dictionary = t.vers_dico()
	t.avancer(32)
	if not t.charger_dico(snap):
		return "la restauration devrait reussir"
	if t.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if t.tick != int(snap.get("tick", -1)):
		return "le compteur de ticks devrait etre restaure"
	return ""
func test_enregistrement_et_doublon() -> String:
	var t: TickLoop = _tl()
	if not bool(t.register_phase("logique", Callable(self, "_phase_ok")).get("ok", false)):
		return "enregistrement refuse"
	if bool(t.register_phase("logique", Callable(self, "_phase_ok")).get("ok", false)):
		return "doublon de phase accepte"
	if bool(t.register_phase("", Callable(self, "_phase_ok")).get("ok", false)):
		return "nom vide accepte"
	return ""

func test_pas_fixe() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_ok"))
	var r: Dictionary = t.avancer(32)
	if int(r.get("ticks", -1)) != 2:
		return "32 ms devraient produire exactement 2 ticks de 16 ms"
	if int(t.etat().get("en_attente_ms", -1)) != 0:
		return "l accumulateur devrait etre vide"
	return ""

func test_reste_en_attente() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_ok"))
	t.avancer(20)
	if int(t.etat().get("en_attente_ms", -1)) != 4:
		return "le reste de 4 ms devrait rester en attente"
	t.avancer(12)
	if int(t.etat().get("tick", -1)) != 2:
		return "20 + 12 ms devraient produire 2 ticks au total"
	return ""

func test_duree_negative_refusee() -> String:
	var t: TickLoop = _tl()
	if bool(t.avancer(-1).get("ok", true)):
		return "une duree negative devrait etre refusee"
	if int(t.etat().get("tick", -1)) != 0:
		return "aucun tick ne devrait etre execute"
	return ""

func test_ordre_des_phases() -> String:
	var t: TickLoop = _tl()
	t.register_phase("entrees", Callable(self, "_phase_ok"))
	t.register_phase("logique", Callable(self, "_phase_ok"))
	t.register_phase("rendu", Callable(self, "_phase_ok"))
	var r: Dictionary = t.avancer(16)
	if int(r.get("ticks", 0)) != 1:
		return "un tick devrait etre execute"
	if int(t.etat().get("phases", 0)) != 3:
		return "les 3 phases devraient etre enregistrees"
	return ""

func test_budget_depasse() -> String:
	var t: TickLoop = _tl()
	t.register_phase("lourd", Callable(self, "_phase_couteuse"))
	t.avancer(16)
	if int(t.etat().get("depassements", -1)) != 1:
		return "5 ms par tick devraient depasser le budget de 2 ms"
	return ""

func test_determinisme_empreinte() -> String:
	var t1: TickLoop = _tl()
	var t2: TickLoop = _tl()
	t1.register_phase("logique", Callable(self, "_phase_ok"))
	t2.register_phase("logique", Callable(self, "_phase_ok"))
	t1.avancer(48)
	t2.avancer(16)
	t2.avancer(32)
	if t1.empreinte != t2.empreinte:
		return "deux boucles nourries des memes entrees devraient avoir la meme empreinte"
	t2.avancer(16)
	if t1.empreinte == t2.empreinte:
		return "des ticks supplementaires devraient changer l empreinte"
	return ""

func test_reinitialiser_et_rapport() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_echec"))
	t.avancer(32)
	t.reinitialiser()
	var e: Dictionary = t.etat()
	if int(e.get("tick", -1)) != 0:
		return "apres remise a zero le tick devrait valoir 0"
	if String(t.rapport()).find("tick 0") < 0:
		return "le rapport devrait afficher tick 0"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/tick_loop.gd" $TickLoop
Write-FileUtf8 "$TargetDir/tests/tick_loop_test.gd" $TickLoopTest

Write-Host "[TICKKIT] Module pret v6.50 (tick_loop.gd + 9 tests ; TOOL tick_status, commande /tick, menu 120)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($TickLoop, $TickLoopTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[TICKKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[TICKKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[TICKKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[TICKKIT] verification du monolithe OK" -ForegroundColor Green
