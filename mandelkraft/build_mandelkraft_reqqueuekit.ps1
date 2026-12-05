# ============================================================================
#  build_mandelkraft_reqqueuekit-v6-50.ps1 - MONOLITHE REQQUEUEKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 1) :
#   - addons/mandelkrafter/ai/core/ollama_queue.gd : OllamaQueue (class_name,
#     RefCounted) : file de requetes du modele local a capacite fixe :
#     anneaux pre-alloues UNE SEULE FOIS (PackedStringArray des prompts,
#     PackedInt64Array des etats et priorites), producteur unique /
#     consommateur unique : pousser (priorite 0-2, refus si pleine),
#     suivant (la plus ancienne priorite la plus haute, passe en cours),
#     terminer / echec (liberation du slot, compteur), AUCUNE allocation
#     de structure dans la boucle (les chaines de prompt sont ecrites dans
#     les slots pre-alloues) ;
#   - tests/ollama_queue_test.gd : 9 tests headless (aucun reseau).
#   - branchements : TOOLs queue_push et reqqueue_status (agentcorekit),
#     commande /reqqueue (ui), menu 123.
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
$OllamaQueue = @'
class_name OllamaQueue
extends RefCounted

## File de requetes du modele local a capacite fixe. Les slots (prompt,
## modele, etat, priorite) sont pre-alloues une seule fois : pousser ecrit
## dans un slot libre, suivant consomme la plus ancienne requete de la
## priorite la plus haute et la passe en cours, terminer/echec liberent le
## slot. Producteur unique / consommateur unique, aucun verrou : la classe
## est appelee sur le fil principal, aucun acces concurrent.

const CAPACITE: int = 64
const ETAT_LIBRE: int = 0
const ETAT_FILE: int = 1
const ETAT_COURS: int = 2

var prompts: PackedStringArray = PackedStringArray()
var modeles: PackedStringArray = PackedStringArray()
var etats: PackedInt64Array = PackedInt64Array()
var priorites: PackedInt64Array = PackedInt64Array()
var traites: int = 0
var echecs: int = 0

func _init(capacite: int = CAPACITE) -> void:
	var n: int = capacite
	if n < 4:
		n = 4
	if n > 1024:
		n = 1024
	prompts.resize(n)
	modeles.resize(n)
	etats.resize(n)
	priorites.resize(n)
	for i: int in range(n):
		etats[i] = ETAT_LIBRE
		priorites[i] = 1

func pousser(prompt: String, modele: String, priorite: int) -> Dictionary:
	## inscrit une requete dans le premier slot libre. priorite 0 = haute,
	## 1 = normale, 2 = basse. refus si la file est saturee.
	var p: String = prompt.strip_edges()
	if p == "":
		return {"ok": false, "erreur": "prompt vide", "id": -1}
	var pr: int = clampi(priorite, 0, 2)
	var n: int = etats.size()
	for i: int in range(n):
		if etats[i] == ETAT_LIBRE:
			prompts[i] = p
			modeles[i] = modele.strip_edges()
			etats[i] = ETAT_FILE
			priorites[i] = pr
			return {"ok": true, "erreur": "", "id": i}
	return {"ok": false, "erreur": "file saturee", "id": -1}

func suivant() -> Dictionary:
	## consomme la plus ancienne requete de la plus haute priorite et la
	## passe en cours. {ok, id, prompt, modele} ou {ok: false}.
	var meilleur: int = -1
	var n: int = etats.size()
	for i: int in range(n):
		if etats[i] != ETAT_FILE:
			continue
		if meilleur < 0:
			meilleur = i
			continue
		if priorites[i] < priorites[meilleur]:
			meilleur = i
	if meilleur < 0:
		return {"ok": false, "erreur": "file vide", "id": -1, "prompt": "", "modele": ""}
	etats[meilleur] = ETAT_COURS
	return {"ok": true, "erreur": "", "id": meilleur, "prompt": prompts[meilleur], "modele": modeles[meilleur]}

func terminer(id: int) -> bool:
	## libere le slot apres succes.
	if id < 0 or id >= etats.size():
		return false
	if etats[id] != ETAT_COURS:
		return false
	etats[id] = ETAT_LIBRE
	prompts[id] = ""
	traites += 1
	return true

func echec(id: int) -> bool:
	## libere le slot apres echec (compteur d echecs).
	if id < 0 or id >= etats.size():
		return false
	if etats[id] != ETAT_COURS:
		return false
	etats[id] = ETAT_LIBRE
	prompts[id] = ""
	echecs += 1
	return true

func en_file() -> int:
	var n: int = 0
	for i: int in range(etats.size()):
		if etats[i] == ETAT_FILE:
			n += 1
	return n

func en_cours() -> int:
	var n: int = 0
	for i: int in range(etats.size()):
		if etats[i] == ETAT_COURS:
			n += 1
	return n

func vider() -> void:
	for i: int in range(etats.size()):
		etats[i] = ETAT_LIBRE
		prompts[i] = ""
	traites = 0
	echecs = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["prompts"] = Array(prompts)
	d["modeles"] = Array(modeles)
	d["etats"] = Array(etats)
	d["priorites"] = Array(priorites)
	d["traites"] = traites
	d["echecs"] = echecs
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var p: Variant = d.get("prompts", null)
	var m: Variant = d.get("modeles", null)
	if typeof(p) != TYPE_ARRAY and typeof(p) != TYPE_PACKED_STRING_ARRAY:
		return false
	if typeof(m) != TYPE_ARRAY and typeof(m) != TYPE_PACKED_STRING_ARRAY:
		return false
	var ints: Array = ["etats", "priorites"]
	for k: String in ints:
		var v: Variant = d.get(k, null)
		if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
			return false
	if typeof(d.get("traites", null)) != TYPE_INT:
		return false
	if typeof(d.get("echecs", null)) != TYPE_INT:
		return false
	prompts = _conv_str(p)
	modeles = _conv_str(m)
	etats = _conv_i64(d.get("etats"))
	priorites = _conv_i64(d.get("priorites"))
	traites = int(d.get("traites"))
	echecs = int(d.get("echecs"))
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
	return "file locale : " + str(en_file()) + " en attente, " + str(en_cours()) + " en cours, " + str(traites) + " traite(s), " + str(echecs) + " echec(s)"
'@

$OllamaQueueTest = @'
extends RefCounted

func _q(capacite: int) -> OllamaQueue:
	var q: OllamaQueue = OllamaQueue.new(capacite)
	return q

func test_instantane_aller_retour() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("p1", "m1", 1)
	var snap: Dictionary = q.vers_dico()
	q.suivant()
	if not q.charger_dico(snap):
		return "la restauration devrait reussir"
	if q.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if q.en_file() != 1 or q.en_cours() != 0:
		return "la requete devrait etre restoree en file"
	return ""
func test_pousser_et_suivant() -> String:
	var q: OllamaQueue = _q(8)
	var r: Dictionary = q.pousser("bonjour", "m1", 1)
	if not bool(r.get("ok", false)):
		return "l inscription devrait reussir"
	var s: Dictionary = q.suivant()
	if not bool(s.get("ok", false)):
		return "la consommation devrait reussir"
	if String(s.get("prompt", "")) != "bonjour":
		return "le prompt consomme devrait etre bonjour"
	if String(s.get("modele", "")) != "m1":
		return "le modele consomme devrait etre m1"
	return ""

func test_priorite_puis_anciennete() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("a", "m", 1)
	q.pousser("b", "m", 0)
	q.pousser("c", "m", 2)
	q.pousser("d", "m", 0)
	var s: Dictionary = q.suivant()
	if String(s.get("prompt", "")) != "b":
		return "la priorite 0 la plus ancienne devrait sortir d abord"
	q.terminer(int(s.get("id", -1)))
	var s2: Dictionary = q.suivant()
	if String(s2.get("prompt", "")) != "d":
		return "la seconde priorite 0 devrait sortir ensuite"
	return ""

func test_prompt_vide_refuse() -> String:
	var q: OllamaQueue = _q(8)
	if bool(q.pousser("   ", "m", 1).get("ok", true)):
		return "un prompt vide devrait etre refuse"
	return ""

func test_saturation() -> String:
	var q: OllamaQueue = _q(4)
	for i: int in range(4):
		if not bool(q.pousser("p" + str(i), "m", 1).get("ok", false)):
			return "l inscription " + str(i) + " devrait reussir"
	if bool(q.pousser("px", "m", 1).get("ok", true)):
		return "la file saturee devrait refuser"
	if q.en_file() != 4:
		return "la file devrait compter 4 requetes en attente"
	return ""

func test_terminer_et_echec() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("a", "m", 1)
	var s: Dictionary = q.suivant()
	var id: int = int(s.get("id", -1))
	if not q.terminer(id):
		return "terminer devrait reussir sur une requete en cours"
	if q.terminer(id):
		return "terminer deux fois devrait echouer"
	q.pousser("b", "m", 1)
	var s2: Dictionary = q.suivant()
	if not q.echec(int(s2.get("id", -1))):
		return "echec devrait reussir sur une requete en cours"
	if int(q.traites) != 1 or int(q.echecs) != 1:
		return "les compteurs devraient valoir 1 et 1"
	return ""

func test_suivant_file_vide() -> String:
	var q: OllamaQueue = _q(8)
	if bool(q.suivant().get("ok", true)):
		return "consommer une file vide devrait echouer"
	q.pousser("a", "m", 1)
	var s: Dictionary = q.suivant()
	q.terminer(int(s.get("id", -1)))
	if bool(q.suivant().get("ok", true)):
		return "consommer une file videe devrait echouer"
	return ""

func test_slot_libere_reutilise() -> String:
	var q: OllamaQueue = _q(4)
	q.pousser("a", "m", 1)
	var s: Dictionary = q.suivant()
	var id: int = int(s.get("id", -1))
	q.terminer(id)
	var r: Dictionary = q.pousser("b", "m", 1)
	if int(r.get("id", -1)) != id:
		return "le slot libere devrait etre reutilise en premier"
	return ""

func test_vider_et_rapport() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("a", "m", 1)
	q.pousser("b", "m", 1)
	q.vider()
	if q.en_file() != 0:
		return "apres purge la file devrait etre vide"
	var r: String = q.rapport()
	if r.find("0 en attente") < 0:
		return "le rapport devrait afficher 0 en attente"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/ollama_queue.gd" $OllamaQueue
Write-FileUtf8 "$TargetDir/tests/ollama_queue_test.gd" $OllamaQueueTest

Write-Host "[REQQUEUEKIT] Module pret v6.50 (ollama_queue.gd + 9 tests ; TOOLs queue_push et reqqueue_status, commande /reqqueue, menu 123)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($OllamaQueue, $OllamaQueueTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[REQQUEUEKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[REQQUEUEKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[REQQUEUEKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[REQQUEUEKIT] verification du monolithe OK" -ForegroundColor Green
