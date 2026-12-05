# main.gd - point d entree du projet Mandelkraft (correctif v2.0)
extends Node
func _ready() -> void:
	var chemin_base: String = "res://addons/mandelkrafter/ai/core/base.gd"
	if not ResourceLoader.exists(chemin_base):
		print("Mandelkraft : socle addons/mandelkrafter/ai/core/base.gd introuvable")
		return
	var script: GDScript = load(chemin_base) as GDScript
	if script == null:
		print("Mandelkraft : socle non parsable")
		return
	var base: Object = script.new()
	if not base.has_method("run"):
		print("Mandelkraft : socle sans methode run")
		return
	var r: Dictionary = base.call("run", {"action": "base_run"}) as Dictionary
	if bool(r.get("ok", false)):
		print("Mandelkraft : " + String(r.get("resultat", "")))
	else:
		print("Mandelkraft : erreur socle : " + String(r.get("error", "")))
