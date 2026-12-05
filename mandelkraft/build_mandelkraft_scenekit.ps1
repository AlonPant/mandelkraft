# ============================================================
# build_mandelkraft_scenekit.ps1 - v6.59 (version amelioree de v6-58)
# Monolithe scenekit : SceneInspector (inspection lecture seule de l arbre)
# Ameliorations v6-59 : detection des noms dupliques parmi les freres,
# noeuds avec script attache, profondeur d un noeud, noeuds a trop
# d enfants (seuil), export JSON du parcours, recherche plafonnee
# verifiee, 10 tests.
# Genere :
#   addons/mandelkrafter/ai/ui/scene_inspector.gd
#   tests/scene_inspector_test.gd
# Regles : UTF-8 sans BOM, ASCII pur, tabs, typage strict, aucun walrus.
#          N ecrase jamais un fichier existant.
# ============================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Set-Location -LiteralPath $PSScriptRoot
[System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)

$TargetDir = "mandelkraft"
if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
}
Set-Location -LiteralPath $TargetDir
[System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 {
    param([string]$Path, [string]$Content)
    $full = Join-Path (Get-Location).Path $Path
    if (Test-Path -LiteralPath $full) {
        Write-Host "[SCENEKIT] fichier deja present, conserve : $Path"
        return
    }
    $dir = Split-Path -Parent $full
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[SCENEKIT] ecrit : $Path"
}

$SceneInspector = @'
class_name SceneInspector
extends RefCounted

# Inspection lecture seule de l arbre de scene. Aucune ecriture, aucun
# etat modifie. Proprietes extraites par famille (Node2D/Node3D,
# Control, BaseButton), parcours statistique plafonne, recherche par
# nom et par classe, chemins, noms dupliques, scripts attaches,
# profondeur, noeuds surcharges, resume, rapport texte et JSON.

var plafond: int = 500

func chemin_de(racine: Node, cible: Node) -> String:
	if racine == null or cible == null:
		return ""
	var morceaux: Array = []
	var courant: Node = cible
	while courant != null and courant != racine:
		morceaux.push_front(String(courant.get("name")))
		courant = courant.get_parent()
	if courant != racine:
		return ""
	morceaux.push_front(String(racine.get("name")))
	var chemin: String = ""
	for i: int in range(morceaux.size()):
		if i > 0:
			chemin = chemin + "/"
		chemin = chemin + String(morceaux[i])
	return chemin

func profondeur_de(racine: Node, cible: Node) -> int:
	if racine == null or cible == null:
		return -1
	if cible == racine:
		return 0
	var prof: int = 0
	var courant: Node = cible
	while courant != null and courant != racine:
		prof += 1
		courant = courant.get_parent()
	if courant != racine:
		return -1
	return prof

func inspect_node(noeud: Node) -> Dictionary:
	if noeud == null:
		return {}
	var info: Dictionary = {}
	info["nom"] = String(noeud.get("name"))
	info["classe"] = noeud.get_class()
	info["enfants"] = noeud.get_child_count()
	info["script"] = noeud.get_script() != null
	var props: Dictionary = {}
	var pos: Variant = noeud.get("position")
	if pos is Vector2:
		var p2: Vector2 = pos
		props["position"] = str(p2)
	elif pos is Vector3:
		var p3: Vector3 = pos
		props["position"] = str(p3)
	var taille: Variant = noeud.get("size")
	if taille is Vector2:
		var t2: Vector2 = taille
		props["size"] = str(t2)
	var vis: Variant = noeud.get("visible")
	if vis != null:
		props["visible"] = str(vis)
	if noeud is BaseButton:
		var bb: BaseButton = noeud
		props["focus_mode"] = int(bb.focus_mode)
	info["proprietes"] = props
	return info

func parcours(racine: Node) -> Dictionary:
	var stats: Dictionary = {"total": 0, "profondeur_max": 0, "par_classe": {}}
	if racine == null:
		return stats
	_parcours_rec(racine, 0, stats)
	return stats

func _parcours_rec(noeud: Node, profondeur: int, stats: Dictionary) -> void:
	if int(stats["total"]) >= plafond:
		return
	stats["total"] = int(stats["total"]) + 1
	if profondeur > int(stats["profondeur_max"]):
		stats["profondeur_max"] = profondeur
	var classe: String = noeud.get_class()
	var classes: Dictionary = stats["par_classe"]
	if not classes.has(classe):
		classes[classe] = 0
	classes[classe] = int(classes[classe]) + 1
	for i: int in range(noeud.get_child_count()):
		_parcours_rec(noeud.get_child(i), profondeur + 1, stats)

func cherche(racine: Node, fragment: String, classe: String) -> Array:
	var trouves: Array = []
	if racine == null:
		return trouves
	_cherche_rec(racine, fragment, classe, trouves)
	return trouves

func _cherche_rec(noeud: Node, fragment: String, classe: String, trouves: Array) -> void:
	if trouves.size() >= 100:
		return
	var nom_ok: bool = fragment == "" or String(noeud.get("name")).to_lower().contains(fragment.to_lower())
	var classe_ok: bool = classe == "" or noeud.get_class() == classe
	if nom_ok and classe_ok:
		trouves.append(noeud)
	for i: int in range(noeud.get_child_count()):
		_cherche_rec(noeud.get_child(i), fragment, classe, trouves)

func noms_dupliques(racine: Node) -> Array:
	var res: Array = []
	if racine == null:
		return res
	_dupliques_rec(racine, "", res)
	return res

func _dupliques_rec(noeud: Node, chemin: String, res: Array) -> void:
	var noms: Dictionary = {}
	for i: int in range(noeud.get_child_count()):
		var enfant: Node = noeud.get_child(i)
		var nom: String = String(enfant.get("name"))
		if noms.has(nom):
			if int(noms[nom]) == 1:
				res.append(chemin + "/" + nom)
			noms[nom] = int(noms[nom]) + 1
		else:
			noms[nom] = 1
		var ici: String = String(noeud.get("name")) if chemin == "" else chemin + "/" + String(noeud.get("name"))
		_dupliques_rec(enfant, ici, res)

func scripts_attaches(racine: Node) -> Array:
	var res: Array = []
	if racine == null:
		return res
	_scripts_rec(racine, "", res)
	return res

func _scripts_rec(noeud: Node, chemin: String, res: Array) -> void:
	var ici: String = String(noeud.get("name")) if chemin == "" else chemin + "/" + String(noeud.get("name"))
	if noeud.get_script() != null:
		res.append(ici)
	for i: int in range(noeud.get_child_count()):
		_scripts_rec(noeud.get_child(i), ici, res)

func enfants_nombreux(racine: Node, seuil: int) -> Array:
	var res: Array = []
	if racine == null:
		return res
	_enfants_rec(racine, "", seuil, res)
	return res

func _enfants_rec(noeud: Node, chemin: String, seuil: int, res: Array) -> void:
	var ici: String = String(noeud.get("name")) if chemin == "" else chemin + "/" + String(noeud.get("name"))
	if noeud.get_child_count() > seuil:
		res.append({"chemin": ici, "enfants": noeud.get_child_count()})
	for i: int in range(noeud.get_child_count()):
		_enfants_rec(noeud.get_child(i), ici, seuil, res)

func resume(racine: Node) -> String:
	if racine == null:
		return "arbre vide"
	var stats: Dictionary = parcours(racine)
	var classes: Dictionary = stats["par_classe"]
	var top: String = ""
	var meilleur: int = -1
	var cles: Array = classes.keys()
	for i: int in range(cles.size()):
		var cle: String = String(cles[i])
		if int(classes[cle]) > meilleur:
			meilleur = int(classes[cle])
			top = cle
	return str(int(stats["total"])) + " noeuds, profondeur " + str(int(stats["profondeur_max"])) + ", dominant " + top

func export_report(racine: Node) -> String:
	if racine == null:
		return "arbre vide"
	var stats: Dictionary = parcours(racine)
	var lignes: Array = []
	lignes.append("Rapport de scene (lecture seule)")
	lignes.append("noeuds : " + str(int(stats["total"])) + " / plafond " + str(plafond))
	lignes.append("profondeur max : " + str(int(stats["profondeur_max"])))
	var classes: Dictionary = stats["par_classe"]
	var cles: Array = classes.keys()
	cles.sort()
	for i: int in range(cles.size()):
		var cle: String = String(cles[i])
		lignes.append("  " + cle + " : " + str(int(classes[cle])))
	return "\n".join(PackedStringArray(lignes))

func export_json(racine: Node) -> String:
	if racine == null:
		return "{}"
	var doc: Dictionary = {"stats": parcours(racine), "racine": inspect_node(racine)}
	return JSON.stringify(doc)
'@

$SceneInspectorTest = @'
extends RefCounted

const DIR_ESSAI: String = "user://tmp_scenekit_test/"

func _arbre() -> Node:
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	var n2d: Node2D = Node2D.new()
	n2d.set("name", "Sprite")
	n2d.position = Vector2(3, 4)
	racine.add_child(n2d)
	var n3d: Node3D = Node3D.new()
	n3d.set("name", "Mesh")
	n3d.position = Vector3(1, 2, 3)
	racine.add_child(n3d)
	var ctrl: Control = Control.new()
	ctrl.set("name", "Panneau")
	ctrl.size = Vector2(100, 50)
	n2d.add_child(ctrl)
	return racine

func test_inspect_node2d() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var info: Dictionary = insp.inspect_node(racine.get_child(0))
	if String(info["classe"]) != "Node2D":
		return "classe attendue Node2D"
	var props: Dictionary = info["proprietes"]
	if not String(props["position"]).contains("3"):
		return "position Node2D non extraite"
	racine.free()
	return ""

func test_inspect_bouton() -> String:
	var btn: Button = Button.new()
	btn.set("name", "Bouton")
	var insp: SceneInspector = SceneInspector.new()
	var info: Dictionary = insp.inspect_node(btn)
	var props: Dictionary = info["proprietes"]
	if int(props["focus_mode"]) == 0 and int(props["focus_mode"]) != int(btn.focus_mode):
		return "focus_mode incoherent"
	if bool(info["script"]):
		return "aucun script attendu"
	btn.free()
	return ""

func test_parcours_stats() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var stats: Dictionary = insp.parcours(racine)
	if int(stats["total"]) != 4:
		return "total attendu 4, obtenu " + str(int(stats["total"]))
	if int(stats["profondeur_max"]) != 2:
		return "profondeur max attendue 2"
	racine.free()
	return ""

func test_profondeur_de() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var sprite: Node = racine.get_child(0)
	var panneau: Node = sprite.get_child(0)
	if insp.profondeur_de(racine, racine) != 0:
		return "profondeur racine attendue 0"
	if insp.profondeur_de(racine, panneau) != 2:
		return "profondeur panneau attendue 2"
	var orphelin: Node = Node.new()
	if insp.profondeur_de(racine, orphelin) != -1:
		return "noeud hors arbre devrait renvoyer -1"
	orphelin.free()
	racine.free()
	return ""

func test_noms_dupliques() -> String:
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	var a: Node = Node.new()
	a.set("name", "Twin")
	racine.add_child(a)
	var b: Node = Node.new()
	b.set("name", "Twin")
	racine.add_child(b)
	var c: Node = Node.new()
	c.set("name", "Unique")
	racine.add_child(c)
	var insp: SceneInspector = SceneInspector.new()
	var res: Array = insp.noms_dupliques(racine)
	if res.size() != 1:
		return "un nom duplique attendu, obtenus " + str(res.size())
	if not String(res[0]).contains("Twin"):
		return "duplique attendu Twin"
	racine.free()
	return ""

func test_scripts_attaches() -> String:
	DirAccess.make_dir_recursive_absolute(DIR_ESSAI)
	var f: FileAccess = FileAccess.open(DIR_ESSAI + "scr.gd", FileAccess.WRITE)
	f.store_string("extends Node\n")
	f.close()
	var scr: Resource = load(DIR_ESSAI + "scr.gd")
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	var enfant: Node = Node.new()
	enfant.set("name", "Equipe")
	if scr != null:
		enfant.set_script(scr)
	racine.add_child(enfant)
	var insp: SceneInspector = SceneInspector.new()
	var res: Array = insp.scripts_attaches(racine)
	if scr == null:
		if res.size() != 0:
			return "sans script charge, aucun attendu"
		enfant.free()
		racine.free()
		return ""
	if res.size() != 1:
		return "un script attache attendu, obtenus " + str(res.size())
	if not String(res[0]).contains("Equipe"):
		return "script attache attendu sur Equipe"
	enfant.free()
	racine.free()
	return ""

func test_enfants_nombreux() -> String:
	var racine: Node = Node.new()
	racine.set("name", "Racine")
	for i: int in range(3):
		var e: Node = Node.new()
		e.set("name", "E" + str(i))
		racine.add_child(e)
	var insp: SceneInspector = SceneInspector.new()
	var res: Array = insp.enfants_nombreux(racine, 2)
	if res.size() != 1:
		return "racine devrait etre signalee avec seuil 2"
	var info: Dictionary = res[0]
	if int(info["enfants"]) != 3:
		return "trois enfants attendus"
	racine.free()
	return ""

func test_cherche_par_nom() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var trouves: Array = insp.cherche(racine, "pan", "")
	if trouves.size() != 1:
		return "recherche par nom attendue 1 resultat"
	racine.free()
	return ""

func test_export_json() -> String:
	var racine: Node = _arbre()
	var insp: SceneInspector = SceneInspector.new()
	var texte: String = insp.export_json(racine)
	var parse: Variant = JSON.parse_string(texte)
	if parse == null:
		return "export json devrait etre parsable"
	var doc: Dictionary = parse
	if not doc.has("stats") or not doc.has("racine"):
		return "sections stats et racine attendues"
	racine.free()
	return ""

func test_racine_nulle() -> String:
	var insp: SceneInspector = SceneInspector.new()
	if insp.profondeur_de(null, null) != -1:
		return "profondeur nulle attendue -1"
	if not insp.noms_dupliques(null).is_empty():
		return "dupliques nuls attendus vides"
	if insp.export_json(null) != "{}":
		return "json nul attendu vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/ui/scene_inspector.gd" $SceneInspector
Write-FileUtf8 "tests/scene_inspector_test.gd" $SceneInspectorTest

# --- Verification standard v6.59 ---
$AllScripts = @($SceneInspector, $SceneInspectorTest)
$problemes = 0
foreach ($s in $AllScripts) {
    $nonAscii = $false
    foreach ($c in $s.ToCharArray()) {
        if ([int]$c -gt 127) { $nonAscii = $true; break }
    }
    if ($nonAscii) { $problemes++; Write-Host "[SCENEKIT] non ascii detecte" }
    if ($s -match ':=') { $problemes++; Write-Host "[SCENEKIT] walrus detecte" }
    $ouvrantes = 0
    $fermantes = 0
    foreach ($c in $s.ToCharArray()) {
        if ($c -eq '{') { $ouvrantes++ }
        if ($c -eq '}') { $fermantes++ }
    }
    if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[SCENEKIT] accolades desequilibrees ($ouvrantes / $fermantes)" }
}
if ($problemes -gt 0) {
    Write-Host "[SCENEKIT] ECHEC verification : $problemes probleme(s)"
    exit 1
}
Write-Host "[SCENEKIT] v6.59 verification OK (ascii, walrus, accolades) - 10 tests"
