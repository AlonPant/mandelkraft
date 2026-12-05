# ============================================================================
#  build_mandelkraft_triekit-v6-51.ps1 - MONOLITHE TRIEKIT v6.51
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche utilitaires purs, lot 5) :
#   - addons/mandelkrafter/ai/core/trie_index.gd : TrieIndex (class_name,
#     RefCounted) : arbre de prefixes en dictionnaires imbriques, ajouter,
#     contient, prefixe, supprimer, liste triee, plus long prefixe commun ;
#   - tests/trie_index_test.gd : 9 tests headless.
#   - branchements : TOOL trie (agentcorekit), commande /trie (ui),
#     menu 155.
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
$TrieIndex = @'
class_name TrieIndex
extends RefCounted

## Arbre de prefixes (trie) en dictionnaires imbriques. Chaque noeud est
## un Dictionary : enfants (Dictionary lettre -> noeud) et fin (bool).
## Sert a l autocompletion et a la recherche par prefixe, sans RegEx
## et sans aucune dependance aux autres modules.

var _racine: Dictionary = {}
var _nb: int = 0

func _init() -> void:
	_racine = {"enfants": {}, "fin": false}

func ajouter(mot: String) -> bool:
	## enregistre un mot (true si nouveau, false si deja present ou vide).
	var t: String = mot.strip_edges()
	if t == "":
		return false
	var noeud: Dictionary = _racine
	for i: int in range(t.length()):
		var c: String = t[i]
		if not noeud["enfants"].has(c):
			noeud["enfants"][c] = {"enfants": {}, "fin": false}
		noeud = noeud["enfants"][c]
	if bool(noeud["fin"]):
		return false
	noeud["fin"] = true
	_nb += 1
	return true

func contient(mot: String) -> bool:
	## true si le mot exact est enregistre.
	var noeud: Dictionary = _noeud_de(mot)
	if noeud.is_empty():
		return false
	return bool(noeud["fin"])

func a_prefixe(prefixe: String) -> bool:
	## true si au moins un mot enregistre commence par ce prefixe.
	return not _noeud_de(prefixe).is_empty()

func supprimer(mot: String) -> bool:
	## retire un mot exact (false si absent ou vide).
	var t: String = mot.strip_edges()
	if t == "" or not contient(t):
		return false
	var noeud: Dictionary = _racine
	for i: int in range(t.length()):
		noeud = noeud["enfants"][t[i]]
	noeud["fin"] = false
	_nb -= 1
	return true

func compter() -> int:
	## nombre de mots enregistres.
	return _nb

func mots() -> Array:
	## tous les mots enregistres, tries par ordre alphabetique.
	var sortie: Array = []
	_collecter(_racine, "", sortie)
	sortie.sort()
	return sortie

func plus_long_prefixe(s: String) -> String:
	## le plus long prefixe de s present comme mot complet (chaine vide sinon).
	var meilleur: String = ""
	var courant: String = ""
	var noeud: Dictionary = _racine
	for i: int in range(s.length()):
		var c: String = s[i]
		if not noeud["enfants"].has(c):
			break
		noeud = noeud["enfants"][c]
		courant += c
		if bool(noeud["fin"]):
			meilleur = courant
	return meilleur

func _noeud_de(s: String) -> Dictionary:
	## noeud atteint en lisant s depuis la racine (dictionnaire vide si absent).
	var noeud: Dictionary = _racine
	for i: int in range(s.length()):
		var c: String = s[i]
		if not noeud["enfants"].has(c):
			return {}
		noeud = noeud["enfants"][c]
	return noeud

func _collecter(noeud: Dictionary, prefixe: String, sortie: Array) -> void:
	if bool(noeud["fin"]):
		sortie.append(prefixe)
	var enfants: Dictionary = noeud["enfants"]
	var cles: Array = enfants.keys()
	cles.sort()
	for i: int in range(cles.size()):
		_collecter(enfants[cles[i]], prefixe + String(cles[i]), sortie)

func rapport() -> String:
	return "trie pret : " + str(_nb) + " mot(s) enregistre(s)"
'@

$TrieIndexTest = @'
extends RefCounted

func _c() -> TrieIndex:
	var t: TrieIndex = TrieIndex.new()
	return t

func test_ajouter_et_doublon() -> String:
	var t: TrieIndex = _c()
	if not t.ajouter("chat"):
		return "chat devrait etre ajoute"
	if t.ajouter("chat"):
		return "chat ne devrait pas etre ajoute deux fois"
	if t.ajouter("chien"):
		return "chien devrait etre ajoute"
	if t.compter() != 2:
		return "le trie devrait contenir 2 mots"
	return ""

func test_mot_vide_refuse() -> String:
	var t: TrieIndex = _c()
	if t.ajouter(""):
		return "un mot vide devrait etre refuse"
	if t.ajouter("   "):
		return "un mot de blancs devrait etre refuse"
	return ""

func test_contient() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	if not t.contient("chat"):
		return "chat devrait etre trouve"
	if t.contient("cha"):
		return "cha ne devrait pas etre un mot complet"
	if t.contient("chats"):
		return "chats ne devrait pas etre trouve"
	return ""

func test_prefixe() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	if not t.a_prefixe("cha"):
		return "cha devrait etre un prefixe"
	if not t.a_prefixe("chat"):
		return "chat devrait etre son propre prefixe"
	if t.a_prefixe("chats"):
		return "chats ne devrait pas etre un prefixe"
	return ""

func test_supprimer() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	t.ajouter("chien")
	if not t.supprimer("chat"):
		return "chat devrait etre supprime"
	if t.contient("chat"):
		return "chat ne devrait plus etre trouve"
	if not t.contient("chien"):
		return "chien devrait rester"
	if t.supprimer("chat"):
		return "supprimer un mot absent devrait echouer"
	return ""

func test_mots_tries() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chien")
	t.ajouter("chat")
	t.ajouter("cheval")
	var m: Array = t.mots()
	if m.size() != 3:
		return "la liste devrait contenir 3 mots"
	if String(m[0]) != "chat" or String(m[1]) != "cheval" or String(m[2]) != "chien":
		return "la liste devrait etre triee : chat, cheval, chien"
	return ""

func test_plus_long_prefixe() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	t.ajouter("chaton")
	if t.plus_long_prefixe("chatons") != "chaton":
		return "le plus long prefixe de chatons devrait etre chaton"
	if t.plus_long_prefixe("chat") != "chat":
		return "le plus long prefixe de chat devrait etre chat"
	if t.plus_long_prefixe("chien") != "":
		return "chien ne partage aucun mot du trie"
	return ""

func test_vide() -> String:
	var t: TrieIndex = _c()
	if t.compter() != 0:
		return "un trie neuf devrait etre vide"
	if t.contient("chat"):
		return "un trie neuf ne devrait rien contenir"
	if t.mots().size() != 0:
		return "un trie neuf ne devrait rendre aucun mot"
	return ""

func test_rapport() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	if String(t.rapport()).find("1 mot") < 0:
		return "le rapport devrait annoncer 1 mot"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/trie_index.gd" $TrieIndex
Write-FileUtf8 "$TargetDir/tests/trie_index_test.gd" $TrieIndexTest

Write-Host "[TRIEKIT] Module pret v6.51 (trie_index.gd + 9 tests ; TOOL trie, commande /trie, menu 155)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($TrieIndex, $TrieIndexTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[TRIEKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[TRIEKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[TRIEKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[TRIEKIT] verification du monolithe OK" -ForegroundColor Green
