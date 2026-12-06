class_name TableTool
extends RefCounted
## TableTool : rendu de tableaux texte pour fenetres et logs de l agent.
## render(entetes, lignes, largeur_max_cellule 32, plafond 200 lignes) :
## colonnes dimensionnees au contenu, bordures + - |, troncature avec
## "...". table_from_dicos(dicos) : entetes = cles communes triees.
## pur calcul : aucun fichier, aucun reseau. typage strict, ascii, tabs,
## aucun walrus.

const MAX_CELLULE: int = 32
const MAX_LIGNES: int = 200

func _cellule(v: Variant, largeur: int) -> String:
	var s: String = str(v).replace("\n", " ").replace("\t", " ")
	if s.length() > largeur:
		s = s.substr(0, largeur - 3) + "..."
	return s.rpad(largeur)

func render(entetes: Array, lignes: Array, largeur_max: int = MAX_CELLULE) -> Dictionary:
	if entetes.is_empty():
		return {"ok": false, "table": "", "error": "entetes vides"}
	if lignes.size() > MAX_LIGNES:
		return {"ok": false, "table": "", "error": "trop de lignes (plafond 200)"}
	var lmax: int = clampi(largeur_max, 6, MAX_CELLULE)
	var largeurs: Array = []
	for i: int in range(entetes.size()):
		largeurs.append(mini(str(entetes[i]).length(), lmax))
	for ligne: Variant in lignes:
		var vals: Array = ligne as Array
		if vals.size() != entetes.size():
			return {"ok": false, "table": "", "error": "ligne de " + str(vals.size()) + " colonnes au lieu de " + str(entetes.size())}
		for i: int in range(vals.size()):
			var l: int = mini(str(vals[i]).length(), lmax)
			if l > int(largeurs[i]):
				largeurs[i] = l
	var separateur: String = "+"
	for l: int in largeurs:
		separateur += "-".repeat(l + 2) + "+"
	var sortie: PackedStringArray = PackedStringArray()
	sortie.append(separateur)
	var ligne_h: String = "|"
	for i: int in range(entetes.size()):
		ligne_h += " " + _cellule(entetes[i], int(largeurs[i])) + " |"
	sortie.append(ligne_h)
	sortie.append(separateur)
	for ligne: Variant in lignes:
		var vals: Array = ligne as Array
		var l2: String = "|"
		for i: int in range(vals.size()):
			l2 += " " + _cellule(vals[i], int(largeurs[i])) + " |"
		sortie.append(l2)
	sortie.append(separateur)
	return {"ok": true, "table": "\n".join(sortie), "error": ""}

func table_from_dicos(dicos: Array, largeur_max: int = MAX_CELLULE) -> Dictionary:
	if dicos.is_empty():
		return {"ok": false, "table": "", "error": "aucune donnee"}
	var cles: Array = []
	for d: Variant in dicos:
		var dd: Dictionary = d as Dictionary
		for k: Variant in dd:
			if not cles.has(str(k)):
				cles.append(str(k))
	cles.sort()
	var lignes: Array = []
	for d: Variant in dicos:
		var dd2: Dictionary = d as Dictionary
		var ligne: Array = []
		for k: String in cles:
			ligne.append(str(dd2.get(k, "")))
		lignes.append(ligne)
	return render(cles, lignes, largeur_max)

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "table : ERREUR : " + str(r.get("error", ""))
	return "table :\n" + str(r.get("table"))
