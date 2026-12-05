extends Node
## TooltipDoc : infobulles localisees de l IDE (autoload, PAS de class_name ;
## acces par /root/TooltipDoc). chaque cle d interface recoit un texte
## explicite au survol : prise en main immediate.
##  - tooltip(cle) : texte localise, la cle elle-meme si inconnue ;
##  - apply(controle, cle) : pose tooltip_text sur un controle ;
##  - apply_tree(racine, cles) : applique par nom de noeud sur tout un
##    arbre (cles = dictionnaire nom de noeud -> cle de traduction).
## typage strict, ascii.

var lang: String = "fr"
var localizer: Object = null

func _ready() -> void:
	if localizer == null:
		var s: GDScript = load("res://addons/mandelkrafter/ai/core/local_text.gd")
		if s != null:
			localizer = s.new()

func set_langue(l: String) -> void:
	lang = l
	if localizer != null:
		localizer.call("set_langue", l)

func tooltip(cle: String) -> String:
	if localizer != null:
		return str(localizer.call("t", cle))
	return cle

func apply(control: Control, cle: String) -> void:
	if control == null:
		return
	control.tooltip_text = tooltip(cle)

func apply_tree(root: Node, cles: Dictionary) -> void:
	if root == null:
		return
	var nom: String = str(root.name)
	if cles.has(nom) and (root is Control):
		(root as Control).tooltip_text = tooltip(str(cles[nom]))
	for enfant in root.get_children():
		apply_tree(enfant, cles)
