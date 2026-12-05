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
