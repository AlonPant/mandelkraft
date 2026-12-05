extends Control
## main.gd v6.24 : chargeur minimal. toute l interface vit desormais dans
## l addon addons/mandelkrafter (mandelkrafter.gd + mandelkrafter.tscn) ;
## ce fichier se contente de charger et instancier cette scene.

func _ready() -> void:
	var chemin: String = "res://addons/mandelkrafter/mandelkrafter.tscn"
	if not ResourceLoader.exists(chemin):
		push_error("addon mandelkrafter introuvable : executez build_mandelkraft_ui.ps1")
		return
	var scene: PackedScene = load(chemin) as PackedScene
	if scene == null:
		push_error("mandelkrafter.tscn illisible : executez build_mandelkraft_ui.ps1")
		return
	var vue: Control = scene.instantiate() as Control
	if vue != null:
		add_child(vue)
