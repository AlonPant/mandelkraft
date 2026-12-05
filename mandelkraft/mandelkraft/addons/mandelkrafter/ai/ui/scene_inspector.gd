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
