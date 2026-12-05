# addons/mandelkrafter/ai/tools/scnegen9kit.gd - classe ScnGen9 - scnegen9kit - SCENES - v18c-1000
# Lot -9 : gabarits de scenes .tscn pour les scripts du projet (plage t-w).
# Recalcul pur : couverture de plage, resolution d heritage, gabarits de scene,
# aucun reseau, aucune ecriture disque.
class_name ScnGen9
extends RefCounted
const VERSION: String = "scnegen9kit v18c-1000"
const PLAGE: Array = ["t", "u", "v", "w"]
const HOTE: String = "res://addons/mandelkrafter/scnegen/host_refcounted.gd"
const TYPES_NOEUDS: Array = ["Node", "Node2D", "Node3D", "Control", "CharacterBody2D", "CharacterBody3D", "RigidBody2D", "RigidBody3D", "Area2D", "Area3D", "StaticBody2D", "StaticBody3D", "AnimationPlayer", "AnimationTree", "Timer", "CanvasLayer", "Window", "Camera2D", "Camera3D", "SubViewport", "Viewport", "Label", "Button", "TextEdit", "LineEdit", "RichTextLabel", "Tree", "ItemList", "Panel", "PanelContainer", "VBoxContainer", "HBoxContainer", "GridContainer", "MarginContainer", "TabContainer", "SplitContainer", "ScrollContainer", "GraphEdit", "PopupPanel", "AcceptDialog", "ConfirmationDialog", "FileDialog", "MenuBar", "MenuButton", "OptionButton", "CheckBox", "CheckButton", "SpinBox", "ProgressBar", "HSlider", "TabBar", "CodeEdit", "Sprite2D"]
const FAMILLE_RESSOURCE: Array = ["RefCounted", "Object", "Resource"]
const FAMILLE_ARBITRE: Array = ["SceneTree", "MainLoop", "EditorPlugin", "EditorScript"]

func couvre(nom_script: String) -> bool:
	var nom: String = nom_script.strip_edges().to_lower()
	if nom.length() == 0: return false
	var code: int = nom.unicode_at(0)
	if code < 97 or code > 122: return false
	return PLAGE.has(nom.substr(0, 1))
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
	var k: ScnGen9 = ScnGen9.new()
	if not k.couvre("alpha"): return "couvre inclus en echec"
	if k.couvre("zeta"): return "couvre exclus en echec"
	if k.type_resolu("Node", {}) != "Node": return "type noeud en echec"
	if k.type_resolu("RefCounted", {}) != "RESSOURCE": return "type ressource en echec"
	if k.gabarit_scene("res://x/y.gd", "Y", "Node") == "": return "gabarit scene vide"
	return ""
