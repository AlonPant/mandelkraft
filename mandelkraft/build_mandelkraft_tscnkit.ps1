# ============================================================
# build_mandelkraft_tscnkit.ps1 - v6.59 (version amelioree de v6-58)
# Monolithe tscnkit : TscnGen (generation de fichiers .tscn format=3)
# Ameliorations v6-59 : generation par specification (dictionnaire
# racine + enfants), sous-ressources whitelistees avec proprietes,
# validateur etendu (types de sub_resource, racine avec parent
# refusee), 10 tests.
# Genere :
#   addons/mandelkrafter/ai/tools/tscn_gen.gd
#   tests/tscn_gen_test.gd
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
        Write-Host "[TSCNKIT] fichier deja present, conserve : $Path"
        return
    }
    $dir = Split-Path -Parent $full
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[TSCNKIT] ecrit : $Path"
}

$TscnGen = @'
class_name TscnGen
extends RefCounted

# Generation de fichiers .tscn format=3. Types de noeuds et de
# sous-ressources whitelisted, generation par specification
# (dictionnaire racine + enfants), script attache en ext_resource avec
# load_steps coherent, sous-ressources avec proprietes, validateur
# structurel complet, ecriture atomique tmp+rename, ecrasement refuse.

const TYPES: Array = ["Node", "Node2D", "Node3D", "Control", "Label", "Button", "Sprite2D", "CharacterBody2D", "RigidBody3D", "Timer"]
const SUB_TYPES: Array = ["RectangleShape2D", "CircleShape2D", "StyleBoxFlat", "LabelSettings", "Curve", "Gradient"]

func _type_valide(t: String) -> bool:
	return TYPES.has(t)

func gen_scene(type_racine: String, nom_scene: String, script_path: String) -> String:
	if not _type_valide(type_racine):
		return ""
	if nom_scene.is_empty() or not nom_scene.is_valid_identifier():
		return ""
	var nb_ext: int = 0
	if script_path != "":
		nb_ext = 1
	var lignes: Array = []
	lignes.append("[gd_scene load_steps=" + str(nb_ext + 1) + " format=3]")
	if script_path != "":
		lignes.append("")
		lignes.append("[ext_resource type=\"Script\" path=\"" + script_path + "\" id=\"1_script\"]")
	lignes.append("")
	lignes.append("[node name=\"" + nom_scene + "\" type=\"" + type_racine + "\"]")
	if script_path != "":
		lignes.append("script = ExtResource(\"1_script\")")
	lignes.append("")
	var texte: String = ""
	for i: int in range(lignes.size()):
		texte = texte + lignes[i] + "\n"
	return texte

func gen_avec_enfant(type_racine: String, nom_scene: String, type_enfant: String, nom_enfant: String) -> String:
	var texte: String = gen_scene(type_racine, nom_scene, "")
	if texte == "":
		return ""
	if not _type_valide(type_enfant):
		return ""
	if nom_enfant.is_empty() or not nom_enfant.is_valid_identifier():
		return ""
	texte = texte.trim_suffix("\n")
	texte = texte + "[node name=\"" + nom_enfant + "\" type=\"" + type_enfant + "\" parent=\".\"]\n\n"
	return texte

func gen_spec(spec: Dictionary) -> String:
	var type_racine: String = String(spec.get("type", ""))
	var nom_scene: String = String(spec.get("nom", ""))
	var script_path: String = String(spec.get("script", ""))
	var texte: String = gen_scene(type_racine, nom_scene, script_path)
	if texte == "":
		return ""
	var enfants: Array = spec.get("enfants", [])
	for i: int in range(enfants.size()):
		var e: Dictionary = enfants[i]
		var te: String = String(e.get("type", ""))
		var ne: String = String(e.get("nom", ""))
		var parent: String = String(e.get("parent", "."))
		if not _type_valide(te):
			return ""
		if ne.is_empty() or not ne.is_valid_identifier():
			return ""
		texte = texte.trim_suffix("\n")
		texte = texte + "[node name=\"" + ne + "\" type=\"" + te + "\" parent=\"" + parent + "\"]\n\n"
	return texte

func gen_avec_sub(type_racine: String, nom_scene: String, prop: String, type_sub: String, props_sub: Dictionary) -> String:
	if not _type_valide(type_racine):
		return ""
	if not SUB_TYPES.has(type_sub):
		return ""
	if prop.is_empty() or not prop.is_valid_identifier():
		return ""
	if nom_scene.is_empty() or not nom_scene.is_valid_identifier():
		return ""
	var lignes: Array = []
	lignes.append("[gd_scene load_steps=2 format=3]")
	lignes.append("")
	lignes.append("[sub_resource type=\"" + type_sub + "\" id=\"1_sub\"]")
	var cles: Array = props_sub.keys()
	cles.sort()
	for i: int in range(cles.size()):
		var cle: String = String(cles[i])
		lignes.append(cle + " = " + String(props_sub[cle]))
	lignes.append("")
	lignes.append("[node name=\"" + nom_scene + "\" type=\"" + type_racine + "\"]")
	lignes.append(prop + " = SubResource(\"1_sub\")")
	lignes.append("")
	return "\n".join(PackedStringArray(lignes))

func _extraire_type(l: String) -> String:
	var marqueur: String = "type=\""
	var idx: int = l.find(marqueur)
	if idx == -1:
		return ""
	var debut: int = idx + marqueur.length()
	var fin: int = l.find("\"", debut)
	if fin == -1:
		return ""
	return l.substr(debut, fin - debut)

func validate(texte: String) -> Dictionary:
	var erreurs: Array = []
	if texte.is_empty():
		return {"ok": false, "erreurs": ["texte vide"]}
	var lignes: Array = texte.split("\n")
	var prem: String = String(lignes[0])
	if not prem.begins_with("[gd_scene"):
		erreurs.append("entete gd_scene manquant")
	var ob: int = texte.count("[")
	var fb: int = texte.count("]")
	if ob != fb:
		erreurs.append("crochets desequilibres")
	var nb_ext: int = 0
	var nb_sub: int = 0
	var nb_node: int = 0
	var premier_node: bool = true
	for i: int in range(lignes.size()):
		var l: String = String(lignes[i])
		if l.begins_with("[ext_resource"):
			nb_ext += 1
		elif l.begins_with("[sub_resource"):
			nb_sub += 1
			var t_sub: String = _extraire_type(l)
			if t_sub != "" and not SUB_TYPES.has(t_sub):
				erreurs.append("type de sub_resource inconnu : " + t_sub)
		elif l.begins_with("[node"):
			nb_node += 1
			if premier_node:
				if l.contains("parent="):
					erreurs.append("le noeud racine ne devrait pas avoir de parent")
				premier_node = false
			elif not l.contains("parent="):
				erreurs.append("noeud sans parent : " + l)
	var idx_steps: int = prem.find("load_steps=")
	if idx_steps == -1:
		erreurs.append("load_steps absent")
	else:
		var fin: int = prem.find(" ", idx_steps)
		var val_txt: String = ""
		if fin == -1:
			val_txt = prem.substr(idx_steps + 11)
		else:
			val_txt = prem.substr(idx_steps + 11, fin - idx_steps - 11)
		var val: int = int(val_txt)
		if val != nb_ext + nb_sub + 1:
			erreurs.append("load_steps incoherent : " + str(val) + " attendu " + str(nb_ext + nb_sub + 1))
	return {"ok": erreurs.is_empty(), "erreurs": erreurs, "ext": nb_ext, "sub": nb_sub, "nodes": nb_node}

func write_scene(chemin: String, texte: String) -> Dictionary:
	if FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier existant, ecrasement refuse"}
	if not chemin.ends_with(".tscn"):
		return {"ok": false, "error": "extension .tscn obligatoire"}
	var v: Dictionary = validate(texte)
	if not bool(v.get("ok", false)):
		return {"ok": false, "error": "tscn invalide", "erreurs": v.get("erreurs", [])}
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture tmp impossible"}
	f.store_string(texte)
	f.close()
	var err: int = DirAccess.rename_absolute(tmp, chemin)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return {"ok": false, "error": "rename echoue"}
	return {"ok": true, "chemin": chemin}
'@

$TscnGenTest = @'
extends RefCounted

const DIR_ESSAI: String = "user://tmp_tscnkit_test/"

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR_ESSAI):
		var dir: DirAccess = DirAccess.open(DIR_ESSAI)
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir():
				DirAccess.remove_absolute(DIR_ESSAI + nom)
			nom = dir.get_next()
		dir.list_dir_end()
		DirAccess.remove_absolute(DIR_ESSAI)

func test_gen_scene_valide() -> String:
	_wipe()
	var g: TscnGen = TscnGen.new()
	var texte: String = g.gen_scene("Node2D", "MaScene", "")
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene simple devrait etre valide : " + str(v.get("erreurs", []))
	_wipe()
	return ""

func test_gen_avec_script() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = g.gen_scene("Control", "UiScene", "res://ui/main_ctrl.gd")
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene avec script devrait etre valide"
	if int(v["ext"]) != 1:
		return "un ext_resource attendu"
	return ""

func test_gen_avec_enfant() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = g.gen_avec_enfant("Node2D", "MaScene", "Sprite2D", "Poussin")
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene avec enfant devrait etre valide"
	if int(v["nodes"]) != 2:
		return "deux noeuds attendus"
	return ""

func test_gen_spec() -> String:
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Sprite2D", "nom": "Un"}, {"type": "Timer", "nom": "Horloge"}]}
	var texte: String = g.gen_spec(spec)
	if texte == "":
		return "spec simple devrait produire une scene"
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "spec devrait etre valide : " + str(v.get("erreurs", []))
	if int(v["nodes"]) != 3:
		return "trois noeuds attendus"
	return ""

func test_gen_spec_script() -> String:
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Control", "nom": "Ui", "script": "res://ui/ctrl.gd"}
	var texte: String = g.gen_spec(spec)
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "spec avec script devrait etre valide"
	if not texte.contains("ExtResource"):
		return "script non attache"
	return ""

func test_gen_spec_invalide() -> String:
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Truc", "nom": "Un"}]}
	if g.gen_spec(spec) != "":
		return "type enfant inconnu devrait etre refuse"
	var spec2: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Timer", "nom": "A B"}]}
	if g.gen_spec(spec2) != "":
		return "nom enfant avec espace devrait etre refuse"
	return ""

func test_gen_sub() -> String:
	var g: TscnGen = TscnGen.new()
	var props: Dictionary = {"size": "Vector2(10, 20)"}
	var texte: String = g.gen_avec_sub("RigidBody2D", "Boite", "shape", "RectangleShape2D", props)
	if texte == "":
		return "sub_resource valide devrait produire une scene"
	var v: Dictionary = g.validate(texte)
	if not bool(v.get("ok", false)):
		return "scene avec sub devrait etre valide : " + str(v.get("erreurs", []))
	if int(v["sub"]) != 1:
		return "une sub_resource attendue"
	if not texte.contains("SubResource(\"1_sub\")"):
		return "reference SubResource attendue"
	return ""

func test_gen_sub_invalide() -> String:
	var g: TscnGen = TscnGen.new()
	var props: Dictionary = {}
	if g.gen_avec_sub("Node2D", "S", "shape", "TrucShape", props) != "":
		return "type sub inconnu devrait etre refuse"
	if g.gen_avec_sub("Node2D", "S", "ma prop", "Curve", props) != "":
		return "propriete avec espace devrait etre refusee"
	return ""

func test_validate_sub_inconnu() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = "[gd_scene load_steps=2 format=3]\n\n[sub_resource type=\"Truc\" id=\"1\"]\n\n[node name=\"S\" type=\"Node2D\"]\n\n"
	var v: Dictionary = g.validate(texte)
	if bool(v.get("ok", true)):
		return "sub_resource de type inconnu devrait etre signalee"
	return ""

func test_validate_racine_avec_parent() -> String:
	var g: TscnGen = TscnGen.new()
	var texte: String = "[gd_scene load_steps=1 format=3]\n\n[node name=\"S\" type=\"Node2D\" parent=\".\"]\n\n"
	var v: Dictionary = g.validate(texte)
	if bool(v.get("ok", true)):
		return "racine avec parent devrait etre signalee"
	return ""

func test_write_roundtrip() -> String:
	_wipe()
	var g: TscnGen = TscnGen.new()
	var spec: Dictionary = {"type": "Node2D", "nom": "Racine", "enfants": [{"type": "Timer", "nom": "Horloge"}]}
	var texte: String = g.gen_spec(spec)
	var r: Dictionary = g.write_scene(DIR_ESSAI + "s.tscn", texte)
	if not bool(r.get("ok", false)):
		return "write_scene devrait reussir : " + String(r.get("error", ""))
	var f: FileAccess = FileAccess.open(DIR_ESSAI + "s.tscn", FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if lu != texte:
		return "contenu relu different"
	var r2: Dictionary = g.write_scene(DIR_ESSAI + "s.tscn", texte)
	if bool(r2.get("ok", true)):
		return "ecrasement devrait etre refuse"
	_wipe()
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tscn_gen.gd" $TscnGen
Write-FileUtf8 "tests/tscn_gen_test.gd" $TscnGenTest

# --- Verification standard v6.59 ---
$AllScripts = @($TscnGen, $TscnGenTest)
$problemes = 0
foreach ($s in $AllScripts) {
    $nonAscii = $false
    foreach ($c in $s.ToCharArray()) {
        if ([int]$c -gt 127) { $nonAscii = $true; break }
    }
    if ($nonAscii) { $problemes++; Write-Host "[TSCNKIT] non ascii detecte" }
    if ($s -match ':=') { $problemes++; Write-Host "[TSCNKIT] walrus detecte" }
    $ouvrantes = 0
    $fermantes = 0
    foreach ($c in $s.ToCharArray()) {
        if ($c -eq '{') { $ouvrantes++ }
        if ($c -eq '}') { $fermantes++ }
    }
    if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[TSCNKIT] accolades desequilibrees ($ouvrantes / $fermantes)" }
}
if ($problemes -gt 0) {
    Write-Host "[TSCNKIT] ECHEC verification : $problemes probleme(s)"
    exit 1
}
Write-Host "[TSCNKIT] v6.59 verification OK (ascii, walrus, accolades) - 10 tests"
