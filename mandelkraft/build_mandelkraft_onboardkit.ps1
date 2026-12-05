# ============================================================================
#  build_mandelkraft_onboardkit.ps1 - MONOLITHE ONBOARDKIT v6.44
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/onboarding.gd : Onboarding (class_name,
#     RefCounted) : parcours de premier demarrage : liste d etapes cochrables
#     persistee user://ia/onboarding.json, progression en pourcentage,
#     remise a zero, conseils par etape ; pur calcul + fichier ;
#   - tests/onboarding_test.gd : 8 tests headless.
#   - branchements : TOOL onboarding (agentcorekit), commande /onboard (ui).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$Onboarding = @'
class_name Onboarding
extends RefCounted

## Parcours de premier demarrage : etapes cochrables, progression,
## conseils. Persistance user://ia/onboarding.json.

const ETAPES: Array = [
	"lancer ollama",
	"choisir un modele",
	"envoyer une premiere tache",
	"lancer le banc de tests",
	"creer une sauvegarde",
	"personnaliser les raccourcis"
]

var faites: Dictionary = {}
var chemin: String = "user://ia/onboarding.json"

func _init() -> void:
	charger()

func charger() -> void:
	faites = {}
	if not FileAccess.file_exists(chemin):
		return
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		return
	for cle: String in d.keys():
		if ETAPES.has(cle) and bool(d[cle]):
			faites[cle] = true

func _sauver() -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(faites))

func cocher(etape: String, etat: bool) -> Dictionary:
	if not ETAPES.has(etape):
		return {"ok": false, "erreur": "etape inconnue : " + etape}
	if etat:
		faites[etape] = true
	else:
		faites.erase(etape)
	_sauver()
	return {"ok": true, "erreur": ""}

func progression() -> int:
	return int(faites.size() * 100 / ETAPES.size())

func prochaine() -> String:
	for etape: String in ETAPES:
		if not faites.has(etape):
			return etape
	return ""

func conseil(etape: String) -> String:
	if etape == "lancer ollama":
		return "verifiez ollama.exe puis /ollama"
	if etape == "choisir un modele":
		return "/model qwen2.5-coder:1.5b pour 8 Go de RAM"
	if etape == "envoyer une premiere tache":
		return "tapez un objectif court dans la console"
	if etape == "lancer le banc de tests":
		return "/tests puis verifiez le verdict"
	if etape == "creer une sauvegarde":
		return "/backup avant toute auto-modification"
	if etape == "personnaliser les raccourcis":
		return "/binds definir <action> <touches>"
	return ""

func reinitialiser() -> void:
	faites = {}
	_sauver()

func rapport() -> String:
	var p: String = str(progression())
	var ligne: String = "onboarding : " + p + " % (" + str(faites.size()) + "/" + str(ETAPES.size()) + ")"
	var suiv: String = prochaine()
	if suiv != "":
		ligne += ", prochaine etape : " + suiv
	return ligne
'@

$OnboardingTest = @'
extends RefCounted

func _ob() -> Onboarding:
	var o: Onboarding = Onboarding.new()
	o.chemin = "user://tmp_onboard_test.json"
	o.faites = {}
	return o

func test_etape_inconnue() -> String:
	var o: Onboarding = _ob()
	if o.cocher("voler", true).get("ok", false):
		return "etape inconnue cochable"
	return ""

func test_cocher() -> String:
	var o: Onboarding = _ob()
	if not o.cocher("lancer ollama", true).get("ok", false):
		return "cochage refuse"
	if o.progression() != int(100 / Onboarding.ETAPES.size()):
		return "progression erronee"
	return ""

func test_decocher() -> String:
	var o: Onboarding = _ob()
	o.cocher("lancer ollama", true)
	o.cocher("lancer ollama", false)
	if o.progression() != 0:
		return "decochage sans effet"
	return ""

func test_prochaine() -> String:
	var o: Onboarding = _ob()
	if o.prochaine() != "lancer ollama":
		return "premiere etape erronee"
	o.cocher("lancer ollama", true)
	if o.prochaine() != "choisir un modele":
		return "deuxieme etape erronee"
	return ""

func test_prochaine_vide() -> String:
	var o: Onboarding = _ob()
	for etape: String in Onboarding.ETAPES:
		o.cocher(etape, true)
	if o.prochaine() != "":
		return "parcours jamais termine"
	return ""

func test_conseil() -> String:
	var o: Onboarding = _ob()
	if o.conseil("lancer ollama").find("ollama") < 0:
		return "conseil absent"
	if o.conseil("inconnue") != "":
		return "conseil inconnu non vide"
	return ""

func test_reinitialiser() -> String:
	var o: Onboarding = _ob()
	o.cocher("lancer ollama", true)
	o.reinitialiser()
	if o.progression() != 0:
		return "remise a zero incomplete"
	return ""

func test_rapport() -> String:
	var o: Onboarding = _ob()
	if o.rapport().find("0 %") < 0:
		return "rapport errone"
	return ""
'@

Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\tools\onboarding.gd" $Onboarding
Write-FileUtf8 "$TargetDir\tests\onboarding_test.gd" $OnboardingTest

Write-Host "[ONBOARDKIT] Module pret v6.44 (onboarding.gd + 8 tests ; TOOL onboarding, commande /onboard, menu 117)." -ForegroundColor Green

# 8. verification du monolithe
$AllScripts = @($Onboarding, $OnboardingTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[ONBOARDKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[ONBOARDKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[ONBOARDKIT] verification du monolithe OK" -ForegroundColor Green
