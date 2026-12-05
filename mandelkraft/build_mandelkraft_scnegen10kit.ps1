# ============================================================================
#  build_mandelkraft_scnegen10kit.ps1 - v18c-1000 - Lot -10
#
#  Monolithe -10/10 scnegen10kit : ScnGen10 (SCENES - generation de .tscn)
#
#  Role : contenir et utiliser TOUS les scripts .gd installes par les autres
#  monolithes du projet. Pour chaque script de sa plage, il genere une scene
#  res://scenes_generated/<chemin>/<nom>.tscn qui contient le script
#  (ext_resource) et l utilise :
#    - script dont la chaine extends aboutit a un type de noeud natif :
#      noeud racine de ce type avec le script attache ;
#    - script RefCounted / Object / Resource ou classe inconnue : noeud
#      racine hote addons/mandelkrafter/scnegen/host_refcounted.gd avec
#      meta cible = chemin res:// du script (instancie et utilise le
#      script au chargement de la scene, self_test inclus si present) ;
#    - script SceneTree / MainLoop / EditorPlugin : noeud racine sans
#      script, le script reste contenu en ext_resource (non instanciable
#      en noeud de scene).
#  Plage du lot -10 : scripts dont le nom commence par x, y, z ou non alphabetique (chiffre, underscore).
#  A executer EN DERNIER : l installateur v2.3 chainage les monolithes
#  scnegen en phase 2, apres tous les monolithes standard (phase 1).
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

# --- hote universel : noeud racine des scenes de scripts RefCounted ---------
$HostRefCounted = @'
extends Node
# addons/mandelkrafter/scnegen/host_refcounted.gd - hote universel scnegen - v18c-1000
# Instancie le script cible (meta cible) au chargement de la scene et appelle
# self_test si le script en propose un. Aucun reseau, aucune ecriture disque.
var _kit: RefCounted = null

func _ready() -> void:
	var cible: String = String(get_meta("cible", ""))
	if cible == "":
		return
	var s: GDScript = load(cible) as GDScript
	if s == null:
		push_warning("scnegen : script introuvable : " + cible)
		return
	var objet: Object = s.new()
	if objet is RefCounted:
		_kit = objet as RefCounted
	if _kit == null:
		return
	if _kit.has_method("self_test"):
		var r: String = String(_kit.call("self_test"))
		if r != "":
			push_warning("scnegen : self_test en echec : " + cible + " : " + r)
'@

# --- module : ScnGen10 ------------------------------------------------------
$ScnGen10 = @'
# addons/mandelkrafter/ai/tools/scnegen10kit.gd - classe ScnGen10 - scnegen10kit - SCENES - v18c-1000
# Lot -10 : gabarits de scenes .tscn pour les scripts du projet (plage x-z + non alphabetique).
# Recalcul pur : couverture de plage, resolution d heritage, gabarits de scene,
# aucun reseau, aucune ecriture disque.
class_name ScnGen10
extends RefCounted
const VERSION: String = "scnegen10kit v18c-1000"
const PLAGE: Array = []
const HOTE: String = "res://addons/mandelkrafter/scnegen/host_refcounted.gd"
const TYPES_NOEUDS: Array = ["Node", "Node2D", "Node3D", "Control", "CharacterBody2D", "CharacterBody3D", "RigidBody2D", "RigidBody3D", "Area2D", "Area3D", "StaticBody2D", "StaticBody3D", "AnimationPlayer", "AnimationTree", "Timer", "CanvasLayer", "Window", "Camera2D", "Camera3D", "SubViewport", "Viewport", "Label", "Button", "TextEdit", "LineEdit", "RichTextLabel", "Tree", "ItemList", "Panel", "PanelContainer", "VBoxContainer", "HBoxContainer", "GridContainer", "MarginContainer", "TabContainer", "SplitContainer", "ScrollContainer", "GraphEdit", "PopupPanel", "AcceptDialog", "ConfirmationDialog", "FileDialog", "MenuBar", "MenuButton", "OptionButton", "CheckBox", "CheckButton", "SpinBox", "ProgressBar", "HSlider", "TabBar", "CodeEdit", "Sprite2D"]
const FAMILLE_RESSOURCE: Array = ["RefCounted", "Object", "Resource"]
const FAMILLE_ARBITRE: Array = ["SceneTree", "MainLoop", "EditorPlugin", "EditorScript"]

func couvre(nom_script: String) -> bool:
	var nom: String = nom_script.strip_edges().to_lower()
	if nom.length() == 0: return false
	var code: int = nom.unicode_at(0)
	if code >= 97 and code <= 119: return false
	return true
	return false

func type_resolu(base: String, carte: Dictionary) -> String:
	var courant: String = base.strip_edges()
	if courant == "": return "RESSOURCE"
	for i: int in range(8):
		if TYPES_NOEUDS.has(courant): return courant
		if FAMILLE_RESSOURCE.has(courant): return "RESSOURCE"
		if FAMILLE_ARBITRE.has(courant): return "ARBITRE"
		if not carte.has(courant): return "RESSOURCE"
		courant = String(carte[courant])
		if courant == "": return "RESSOURCE"
	return "RESSOURCE"

func nom_de_scene(classe: String, nom_fichier: String) -> String:
	var brut: String = classe
	if brut == "": brut = nom_fichier
	var ok: String = ""
	for i: int in range(brut.length()):
		var c: String = brut.substr(i, 1)
		if (c >= "0" and c <= "9") or (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or c == "_":
			ok += c
		else:
			ok += "_"
	if ok == "": ok = "sans_nom"
	return ok

func gabarit_scene(chemin_res: String, nom_noeud: String, type_noeud: String) -> String:
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("[gd_scene load_steps=2 format=3]")
	lignes.append("")
	lignes.append('[ext_resource type="Script" path="' + chemin_res + '" id="1_cible"]')
	lignes.append("")
	lignes.append('[node name="' + nom_noeud + '" type="' + type_noeud + '"]')
	lignes.append('script = ExtResource("1_cible")')
	return "\n".join(lignes) + "\n"

func gabarit_hote(chemin_res: String, nom_noeud: String) -> String:
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("[gd_scene load_steps=3 format=3]")
	lignes.append("")
	lignes.append('[ext_resource type="Script" path="' + chemin_res + '" id="1_cible"]')
	lignes.append('[ext_resource type="Script" path="' + HOTE + '" id="2_hote"]')
	lignes.append("")
	lignes.append('[node name="' + nom_noeud + '" type="Node"]')
	lignes.append('script = ExtResource("2_hote")')
	lignes.append('meta/cible = "' + chemin_res + '"')
	return "\n".join(lignes) + "\n"

func gabarit_contenu(chemin_res: String, nom_noeud: String) -> String:
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("[gd_scene load_steps=2 format=3]")
	lignes.append("")
	lignes.append('[ext_resource type="Script" path="' + chemin_res + '" id="1_cible"]')
	lignes.append("")
	lignes.append('[node name="' + nom_noeud + '" type="Node"]')
	return "\n".join(lignes) + "\n"

func self_test() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if not k.couvre("1outil"): return "couvre inclus en echec"
	if k.couvre("alpha"): return "couvre exclus en echec"
	if k.type_resolu("Node", {}) != "Node": return "type noeud en echec"
	if k.type_resolu("RefCounted", {}) != "RESSOURCE": return "type ressource en echec"
	if k.gabarit_scene("res://x/y.gd", "Y", "Node") == "": return "gabarit scene vide"
	return ""
'@

# --- test : ScnGen10Test ----------------------------------------------------
$ScnGen10Test = @'
# tests/scnegen10kit_test.gd - tests ScnGen10 - scnegen10kit - v18c-1000
extends RefCounted

func test_couvre_inclus() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if not k.couvre("1outil"): return "1outil devrait etre couvert"
	return ""

func test_couvre_exclus() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.couvre("alpha"): return "alpha ne devrait pas etre couvert"
	return ""

func test_couvre_chiffre() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if bool(k.couvre("1outil")) != true: return "cas chiffre inattendu"
	return ""

func test_couvre_vide() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.couvre(""): return "nom vide devrait etre refuse"
	return ""

func test_type_resolu_noeud() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("Node2D", {}) != "Node2D": return "Node2D attendu"
	return ""

func test_type_resolu_ressource() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("RefCounted", {}) != "RESSOURCE": return "RESSOURCE attendu"
	return ""

func test_type_resolu_arbitre() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("SceneTree", {}) != "ARBITRE": return "ARBITRE attendu"
	return ""

func test_type_resolu_chaine() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("MaClasse", {"MaClasse": "Node"}) != "Node": return "chaine resolue attendue"
	return ""

func test_type_resolu_inconnu() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("JamaisVu", {}) != "RESSOURCE": return "inconnu = RESSOURCE attendu"
	return ""

func test_type_resolu_boucle() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.type_resolu("A", {"A": "B", "B": "A"}) != "RESSOURCE": return "boucle d heritage mal bornee"
	return ""

func test_gabarit_scene() -> String:
	var k: ScnGen10 = ScnGen10.new()
	var g: String = k.gabarit_scene("res://x/y.gd", "Y", "Node2D")
	if not g.contains("load_steps=2"): return "gabarit scene : entete inattendu"
	if not g.contains("res://x/y.gd"): return "gabarit scene : chemin absent"
	if not g.contains('type="Node2D"'): return "gabarit scene : type absent"
	return ""

func test_gabarit_hote() -> String:
	var k: ScnGen10 = ScnGen10.new()
	var g: String = k.gabarit_hote("res://x/y.gd", "Y")
	if not g.contains("load_steps=3"): return "gabarit hote : entete inattendu"
	if not g.contains("meta/cible"): return "gabarit hote : meta cible absente"
	return ""

func test_gabarit_contenu() -> String:
	var k: ScnGen10 = ScnGen10.new()
	var g: String = k.gabarit_contenu("res://x/y.gd", "Y")
	if g.contains("script = ExtResource"): return "gabarit contenu : script attache par erreur"
	if not g.contains("ext_resource"): return "gabarit contenu : ressource absente"
	return ""

func test_nom_de_scene() -> String:
	var k: ScnGen10 = ScnGen10.new()
	if k.nom_de_scene("", "a-b.c") != "a_b_c": return "assainissement inattendu"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/scnegen/host_refcounted.gd" $HostRefCounted
Write-FileUtf8 "addons/mandelkrafter/ai/tools/scnegen10kit.gd" $ScnGen10
Write-FileUtf8 "tests/scnegen10kit_test.gd" $ScnGen10Test

# ---------------------------------------------------------------------------
# generation des scenes : balayage recursif des .gd du projet, filtre de
# plage, resolution d heritage, ecriture des .tscn (jamais d ecrasement).
# ---------------------------------------------------------------------------
$Lettres = @()
$LettresNum = New-Object 'System.Collections.Generic.List[int]'
foreach ($l in $Lettres) { $LettresNum.Add([int][char]$l) }

function Test-Lettre([string]$Nom) {
	if ($Nom.Length -eq 0) { return $false }
	$code = [int][char]$Nom.Substring(0, 1).ToLower()[0]
	if ($code -ge 97 -and $code -le 119) { return $false }
	return $true
	return $false
}

$RacineProjet = (Get-Location).Path
$Scripts = @(Get-ChildItem -LiteralPath $RacineProjet -Recurse -File -Filter "*.gd" -ErrorAction SilentlyContinue | Sort-Object FullName)
Write-Host "[SCNEGEN10KIT] scripts .gd trouves dans le projet : $($Scripts.Count)"

# carte des classes : class_name -> extends, pour resoudre les chaines d heritage
$CarteClasses = @{}
foreach ($f in $Scripts) {
	$Texte = [System.IO.File]::ReadAllText($f.FullName)
	$NomClasse = ""
	if ($Texte -match "(?m)^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)") { $NomClasse = $Matches[1] }
	if ($NomClasse -ne "") {
		$BaseClasse = ""
		if ($Texte -match "(?m)^\s*extends\s+([A-Za-z_][A-Za-z0-9_]*)") { $BaseClasse = $Matches[1] }
		$CarteClasses[$NomClasse] = $BaseClasse
	}
}

$TypesNoeuds = @("Node", "Node2D", "Node3D", "Control", "CharacterBody2D", "CharacterBody3D", "RigidBody2D", "RigidBody3D", "Area2D", "Area3D", "StaticBody2D", "StaticBody3D", "AnimationPlayer", "AnimationTree", "Timer", "CanvasLayer", "Window", "Camera2D", "Camera3D", "SubViewport", "Viewport", "Label", "Button", "TextEdit", "LineEdit", "RichTextLabel", "Tree", "ItemList", "Panel", "PanelContainer", "VBoxContainer", "HBoxContainer", "GridContainer", "MarginContainer", "TabContainer", "SplitContainer", "ScrollContainer", "GraphEdit", "PopupPanel", "AcceptDialog", "ConfirmationDialog", "FileDialog", "MenuBar", "MenuButton", "OptionButton", "CheckBox", "CheckButton", "SpinBox", "ProgressBar", "HSlider", "TabBar", "CodeEdit", "Sprite2D")

function Resolve-Type([string]$Base) {
	$courant = $Base
	if ($courant -eq "") { return "RESSOURCE" }
	for ($i = 0; $i -lt 8; $i++) {
		if ($TypesNoeuds -contains $courant) { return $courant }
		if (@("RefCounted", "Object", "Resource") -contains $courant) { return "RESSOURCE" }
		if (@("SceneTree", "MainLoop", "EditorPlugin", "EditorScript") -contains $courant) { return "ARBITRE" }
		if (-not $CarteClasses.ContainsKey($courant)) { return "RESSOURCE" }
		$courant = [string]$CarteClasses[$courant]
		if ($courant -eq "") { return "RESSOURCE" }
	}
	return "RESSOURCE"
}

# --- gabarits de scenes -------------------------------------------------------
$GabaritNoeud = @'
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="@@CHEMIN@@" id="1_cible"]

[node name="@@NOM@@" type="@@TYPE@@"]
script = ExtResource("1_cible")
'@
$GabaritHote = @'
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="@@CHEMIN@@" id="1_cible"]
[ext_resource type="Script" path="@@HOTE@@" id="2_hote"]

[node name="@@NOM@@" type="Node"]
script = ExtResource("2_hote")
meta/cible = "@@CHEMIN@@"
'@
$GabaritContenu = @'
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="@@CHEMIN@@" id="1_cible"]

[node name="@@NOM@@" type="Node"]
'@
function Gabarit-Scene([string]$CheminRes, [string]$NomNoeud, [string]$TypeNoeud) {
	return $GabaritNoeud.Replace("@@CHEMIN@@", $CheminRes).Replace("@@NOM@@", $NomNoeud).Replace("@@TYPE@@", $TypeNoeud) + "`n"
}
function Gabarit-Hote([string]$CheminRes, [string]$NomNoeud, [string]$CheminHote) {
	return $GabaritHote.Replace("@@CHEMIN@@", $CheminRes).Replace("@@NOM@@", $NomNoeud).Replace("@@HOTE@@", $CheminHote) + "`n"
}
function Gabarit-Contenu([string]$CheminRes, [string]$NomNoeud) {
	return $GabaritContenu.Replace("@@CHEMIN@@", $CheminRes).Replace("@@NOM@@", $NomNoeud) + "`n"
}

$CheminHote = "addons/mandelkrafter/scnegen/host_refcounted.gd"
Write-FileUtf8 $CheminHote $HostRefCounted

$NbScenes = 0
$NbNoeud = 0
$NbRessource = 0
$NbArbitre = 0
$ScenesCreees = New-Object 'System.Collections.Generic.List[string]'
foreach ($f in $Scripts) {
	$NomSansExt = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
	$Force = (@("scnegen10kit", "host_refcounted", "scnegen10kit_test") -contains $NomSansExt)
	if (-not $Force -and -not (Test-Lettre $NomSansExt)) { continue }
	$Relatif = $f.FullName.Substring($RacineProjet.Length + 1) -replace "\\", "/"
	$DossierRel = ""
	$PosSlash = $Relatif.LastIndexOf("/")
	if ($PosSlash -gt 0) { $DossierRel = $Relatif.Substring(0, $PosSlash) }
	$ResPath = "res://" + $Relatif
	$Texte = [System.IO.File]::ReadAllText($f.FullName)
	$NomClasse = ""
	if ($Texte -match "(?m)^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)") { $NomClasse = $Matches[1] }
	$BaseClasse = ""
	if ($Texte -match "(?m)^\s*extends\s+([A-Za-z_][A-Za-z0-9_]*)") { $BaseClasse = $Matches[1] }
	if ($BaseClasse -eq "") { $BaseClasse = "RefCounted" }
	$TypeResolu = Resolve-Type $BaseClasse
	$NomNoeud = $NomSansExt
	if ($NomClasse -ne "") { $NomNoeud = $NomClasse }
	$NomNoeud = $NomNoeud -replace "[^A-Za-z0-9_]", "_"
	if ($DossierRel -eq "") { $DossierScene = "scenes_generated" } else { $DossierScene = "scenes_generated/" + $DossierRel }
	$CheminScene = $DossierScene + "/" + $NomSansExt + ".tscn"
	$Tscn = ""
	if ($TypeResolu -eq "ARBITRE") {
		$Tscn = Gabarit-Contenu $ResPath $NomNoeud
		$NbArbitre++
	} elseif ($TypeResolu -eq "RESSOURCE") {
		$Tscn = Gabarit-Hote $ResPath $NomNoeud ("res://" + $CheminHote)
		$NbRessource++
	} else {
		$Tscn = Gabarit-Scene $ResPath $NomNoeud $TypeResolu
		$NbNoeud++
	}
	Write-FileUtf8 $CheminScene $Tscn
	$ScenesCreees.Add($CheminScene)
	$NbScenes++
}

if ($NbScenes -eq 0) {
	Write-Host "[SCNEGEN10KIT] [ATTENTION] aucune scene generee (plage x-z + non alphabetique sans script correspondant ?)"
} else {
	Write-Host "[SCNEGEN10KIT] scenes generees : $NbScenes (noeud direct : $NbNoeud, hote refcounted : $NbRessource, contenu seul : $NbArbitre)"
}

# --- verification du monolithe ------------------------------------------------
$AllScripts = @($ScnGen10, $ScnGen10Test, $HostRefCounted); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SCNEGEN10KIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[SCNEGEN10KIT] err walrus" } }
$AccO = 0; $AccF = 0
foreach ($s in $AllScripts) { $AccO += ([regex]::Matches($s, "\{")).Count; $AccF += ([regex]::Matches($s, "\}")).Count }
if ($AccO -ne $AccF) { $problemes++; Write-Host "[SCNEGEN10KIT] err accolades ($AccO / $AccF)" }
if (-not $ScnGen10.Contains("class_name ScnGen10")) { $problemes++; Write-Host "[SCNEGEN10KIT] err class_name" }
if (-not $ScnGen10.Contains("extends RefCounted") -or -not $ScnGen10Test.Contains("extends RefCounted")) { $problemes++; Write-Host "[SCNEGEN10KIT] err heritage" }
if (-not $ScnGen10.Contains("func couvre(") -or -not $ScnGen10.Contains("func type_resolu(") -or -not $ScnGen10.Contains("func gabarit_scene(")) { $problemes++; Write-Host "[SCNEGEN10KIT] err squelette" }
if (-not $HostRefCounted.Contains("func _ready(")) { $problemes++; Write-Host "[SCNEGEN10KIT] err hote sans _ready" }
$ntests = ([regex]::Matches($ScnGen10Test, "func test_")).Count; if ($ntests -lt 12) { $problemes++; Write-Host "[SCNEGEN10KIT] err tests ($ntests < 12)" }
$EcartScene = 0
foreach ($p in $ScenesCreees) { if (-not (Test-Path -LiteralPath $p)) { $EcartScene++; Write-Host "[SCNEGEN10KIT] err scene absente : $p" } }
if ($EcartScene -gt 0) { $problemes++ }
if ($problemes -gt 0) { Write-Host "[SCNEGEN10KIT] v18c-1000 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SCNEGEN10KIT] v18c-1000 termine : hote + module + test + $NbScenes scene(s) OK - plage x-z + non alphabetique - noeud $NbNoeud / hote $NbRessource / contenu $NbArbitre"
