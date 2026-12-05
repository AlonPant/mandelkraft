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
