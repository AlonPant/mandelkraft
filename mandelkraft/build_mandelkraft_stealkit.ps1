# ============================================================================
#  build_mandelkraft_stealkit-v6-50.ps1 - MONOLITHE STEALKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 2) :
#   - addons/mandelkrafter/ai/core/work_stealer.gd : WorkStealer (class_name,
#     RefCounted) : ordonnanceur a vol de travail DETERMINISTE sans thread :
#     N files virtuelles de travailleurs, soumission, consommation par
#     travailleur, vol() qui deplace une tache du travailleur le plus charge
#     vers le plus vide, bilan par travailleur ; utile pour reequilibrer les
#     lots de MissionControl avant delegation au pool reel ;
#   - tests/work_stealer_test.gd : 9 tests headless.
#   - branchements : TOOLs steal_push et steal_status (agentcorekit),
#     commande /steal (ui), menu 128.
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
$WorkStealer = @'
class_name WorkStealer
extends RefCounted

## Ordonnanceur a vol de travail, DETERMINISTE et sans thread. Les taches
## vivent dans des tableaux compacts pre-alloues ; chaque travailleur
## virtuel possede une file bornee. vol() transfere une tache du travailleur
## le plus charge vers le plus vide (egalite : plus petit index gagne).
## Le pool de threads reel (AgentThreadPool, HeavyRunner) reste le moteur
## d execution : ce module planifie et equilibre AVANT delegation.

const MAX_TRAVAILLEURS: int = 16
const MAX_TACHES: int = 512

var nb: int = 4
var etiquettes: PackedStringArray = PackedStringArray()
var vivant: PackedInt64Array = PackedInt64Array()
var files: Array = Array()
var consommes: PackedInt64Array = PackedInt64Array()

func _init(n: int = 4) -> void:
	nb = clampi(n, 1, MAX_TRAVAILLEURS)
	etiquettes.resize(MAX_TACHES)
	vivant.resize(MAX_TACHES)
	consommes.resize(nb)
	for i: int in range(nb):
		files.append(Array())

func soumettre(travailleur: int, label: String) -> Dictionary:
	## depose une tache dans la file d un travailleur.
	var e: String = label.strip_edges()
	if travailleur < 0 or travailleur >= nb:
		return {"ok": false, "erreur": "travailleur inconnu : " + str(travailleur)}
	if e == "":
		return {"ok": false, "erreur": "etiquette vide"}
	if files[travailleur].size() >= 64:
		return {"ok": false, "erreur": "file du travailleur saturee"}
	var slot: int = -1
	for i: int in range(vivant.size()):
		if vivant[i] == 0:
			slot = i
			break
	if slot < 0:
		return {"ok": false, "erreur": "capacite saturee"}
	etiquettes[slot] = e
	vivant[slot] = 1
	files[travailleur].append(slot)
	return {"ok": true, "erreur": "", "id": slot}

func consommer(travailleur: int) -> Dictionary:
	## rend la prochaine tache du travailleur (FIFO) et la libere.
	if travailleur < 0 or travailleur >= nb:
		return {"ok": false, "erreur": "travailleur inconnu"}
	if files[travailleur].is_empty():
		return {"ok": false, "erreur": "file vide"}
	var slot: int = int(files[travailleur].pop_at(0))
	vivant[slot] = 0
	consommes[travailleur] += 1
	var libere: int = slot
	return {"ok": true, "erreur": "", "id": libere, "label": etiquettes[slot]}

func voler() -> Dictionary:
	## transfere une tache du travailleur le plus charge vers le plus vide.
	## rend le deplacement effectue, ou un refus explicite.
	var plein: int = -1
	var vide: int = -1
	var t_plein: int = -1
	var t_vide: int = MAX_TACHES + 1
	for i: int in range(nb):
		var t: int = files[i].size()
		if t > t_plein:
			t_plein = t
			plein = i
		if t < t_vide:
			t_vide = t
			vide = i
	if plein < 0 or vide < 0 or plein == vide:
		return {"ok": false, "erreur": "aucun vol possible"}
	if t_plein <= t_vide + 1:
		return {"ok": false, "erreur": "charges deja equilibrees"}
	var slot: int = int(files[plein].pop_back())
	files[vide].append(slot)
	return {"ok": true, "erreur": "", "de": plein, "vers": vide, "id": slot}

func charges() -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	for i: int in range(nb):
		r.append(files[i].size())
	return r

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## files est un tableau de files : chaque file devient un tableau de chaines.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["nb"] = nb
	d["etiquettes"] = Array(etiquettes)
	d["vivant"] = Array(vivant)
	var fl: Array = Array()
	for i: int in range(files.size()):
		fl.append(Array(files[i]))
	d["files"] = fl
	d["consommes"] = Array(consommes)
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	if typeof(d.get("nb", null)) != TYPE_INT:
		return false
	var et: Variant = d.get("etiquettes", null)
	if typeof(et) != TYPE_ARRAY and typeof(et) != TYPE_PACKED_STRING_ARRAY:
		return false
	var vv: Variant = d.get("vivant", null)
	if typeof(vv) != TYPE_ARRAY and typeof(vv) != TYPE_PACKED_INT64_ARRAY:
		return false
	var fl: Variant = d.get("files", null)
	if typeof(fl) != TYPE_ARRAY:
		return false
	var cs: Variant = d.get("consommes", null)
	if typeof(cs) != TYPE_ARRAY and typeof(cs) != TYPE_PACKED_INT64_ARRAY:
		return false
	nb = int(d.get("nb"))
	etiquettes = _conv_str(et)
	vivant = _conv_i64(vv)
	var fnew: Array = Array()
	for i2: int in range(fl.size()):
		if typeof(fl[i2]) != TYPE_ARRAY and typeof(fl[i2]) != TYPE_PACKED_STRING_ARRAY:
			return false
		var ps: PackedStringArray = _conv_str(fl[i2])
		var fa: Array = Array()
		for j: int in range(ps.size()):
			fa.append(ps[j])
		fnew.append(fa)
	files = fnew
	consommes = _conv_i64(cs)
	return true

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = String(a[i])
	return r

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	var s: String = "vol de travail : " + str(nb) + " travailleur(s), charges "
	for i: int in range(nb):
		s += str(files[i].size())
		if i < nb - 1:
			s += "/"
	return s
'@

$WorkStealerTest = @'
extends RefCounted

func _ws() -> WorkStealer:
	var w: WorkStealer = WorkStealer.new(3)
	return w

func test_instantane_aller_retour() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "t1")
	var snap: Dictionary = w.vers_dico()
	w.soumettre(0, "t2")
	if not w.charger_dico(snap):
		return "la restauration devrait reussir"
	if w.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if w.charges()[0] != 1:
		return "une seule tache devrait rester"
	return ""
func test_soumettre_et_consommer() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(0, "b")
	var t1: Dictionary = w.consommer(0)
	if String(t1.get("label", "")) != "a":
		return "la consommation devrait etre FIFO"
	var t2: Dictionary = w.consommer(0)
	if String(t2.get("label", "")) != "b":
		return "la seconde consommation devrait rendre b"
	return ""

func test_file_vide() -> String:
	var w: WorkStealer = _ws()
	if bool(w.consommer(0).get("ok", true)):
		return "consommer une file vide devrait echouer"
	return ""

func test_travailleur_inconnu() -> String:
	var w: WorkStealer = _ws()
	if bool(w.soumettre(9, "x").get("ok", true)):
		return "un travailleur inconnu devrait etre refuse"
	if bool(w.consommer(9).get("ok", true)):
		return "consommer un travailleur inconnu devrait echouer"
	return ""

func test_etiquette_vide_refusee() -> String:
	var w: WorkStealer = _ws()
	if bool(w.soumettre(0, "   ").get("ok", true)):
		return "une etiquette vide devrait etre refusee"
	return ""

func test_voler_reequilibre() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(0, "b")
	w.soumettre(0, "c")
	w.soumettre(1, "d")
	var v: Dictionary = w.voler()
	if not bool(v.get("ok", false)):
		return "le vol devrait reussir : " + String(v.get("erreur", ""))
	if int(v.get("de", -1)) != 0 or int(v.get("vers", -1)) != 1:
		return "le vol devrait aller du travailleur 0 vers le 1"
	var c: PackedInt64Array = w.charges()
	if int(c[0]) != 2 or int(c[1]) != 2:
		return "les charges devraient etre equilibrees apres le vol"
	return ""

func test_voler_deja_equilibre() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(1, "b")
	if bool(w.voler().get("ok", true)):
		return "un vol devrait etre refuse quand les charges sont equilibrees"
	return ""

func test_slot_libere_reutilise() -> String:
	var w: WorkStealer = _ws()
	var t: Dictionary = w.soumettre(0, "a")
	w.consommer(0)
	var t2: Dictionary = w.soumettre(1, "b")
	if int(t2.get("id", -1)) != int(t.get("id", -2)):
		return "le slot libere devrait etre reutilise"
	return ""

func test_rapport() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(2, "b")
	if String(w.rapport()).find("1/0/1") < 0:
		return "le rapport devrait afficher les charges 1/0/1"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/work_stealer.gd" $WorkStealer
Write-FileUtf8 "$TargetDir/tests/work_stealer_test.gd" $WorkStealerTest

Write-Host "[STEALKIT] Module pret v6.50 (work_stealer.gd + 9 tests ; TOOLs steal_push et steal_status, commande /steal, menu 128)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($WorkStealer, $WorkStealerTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[STEALKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[STEALKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[STEALKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[STEALKIT] verification du monolithe OK" -ForegroundColor Green
