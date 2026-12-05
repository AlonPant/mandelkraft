class_name CsvKit
extends RefCounted
## CsvKit : lecture et ecriture CSV. parse(texte, delimiteur) : machine a
## etats (guillemets, guillemet double = echappement, delimiteur et retour
## ligne dans une cellule guillemee) ; serialize(rows, delimiteur) : cite
## une cellule des qu elle contient le delimiteur, un guillemet ou un
## retour ligne. plafonds : 10000 lignes, 64 colonnes, 4000 caracteres par
## cellule. aucun reseau, aucun arbre de scene : testable headless.
## ascii pur, typage strict.

const MAX_LIGNES: int = 10000
const MAX_COLONNES: int = 64
const MAX_CELLULE: int = 4000

func parse(texte: String, delimiteur: String = ",") -> Dictionary:
	var lignes: Array = []
	var out: Dictionary = {"ok": false, "error": "", "lignes": [], "nb_lignes": 0}
	if delimiteur.length() != 1:
		out["error"] = "le delimiteur doit etre un seul caractere"
		return out
	if texte.is_empty():
		out["error"] = "texte vide"
		return out
	var ligne: Array = []
	var cellule: String = ""
	var cite: bool = false
	var i: int = 0
	var n: int = texte.length()
	while i < n:
		if lignes.size() >= MAX_LIGNES:
			out["error"] = "plafond de lignes atteint (" + str(MAX_LIGNES) + ")"
			return out
		var c: String = texte[i]
		if cite:
			if c == "\"":
				if i + 1 < n and texte[i + 1] == "\"":
					cellule += "\""
					i += 2
					continue
				cite = false
			else:
				if cellule.length() >= MAX_CELLULE:
					out["error"] = "cellule trop longue (plafond " + str(MAX_CELLULE) + ")"
					return out
				cellule += c
		elif c == "\"":
			if cellule == "":
				cite = true
			else:
				out["error"] = "guillemet inattendu dans une cellule non citee"
				return out
		elif c == delimiteur:
			ligne.append(cellule)
			cellule = ""
		elif c == "\r":
			pass
		elif c == "\n":
			ligne.append(cellule)
			cellule = ""
			lignes.append(ligne)
			ligne = []
		else:
			if cellule.length() >= MAX_CELLULE:
				out["error"] = "cellule trop longue (plafond " + str(MAX_CELLULE) + ")"
				return out
			cellule += c
		i += 1
	if cite:
		out["error"] = "guillemet non ferme"
		return out
	if cellule != "" or not ligne.is_empty():
		ligne.append(cellule)
		lignes.append(ligne)
	for l in lignes:
		if (l as Array).size() > MAX_COLONNES:
			out["error"] = "trop de colonnes (plafond " + str(MAX_COLONNES) + ")"
			return out
	out["ok"] = true
	out["lignes"] = lignes
	out["nb_lignes"] = lignes.size()
	return out

func serialize(rows: Array, delimiteur: String = ",") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "texte": ""}
	if delimiteur.length() != 1:
		out["error"] = "le delimiteur doit etre un seul caractere"
		return out
	if rows.size() > MAX_LIGNES:
		out["error"] = "plafond de lignes atteint (" + str(MAX_LIGNES) + ")"
		return out
	var sorties: Array = []
	for r in rows:
		var cells: Array = r as Array
		if cells == null:
			out["error"] = "chaque ligne doit etre un tableau"
			return out
		if cells.size() > MAX_COLONNES:
			out["error"] = "trop de colonnes (plafond " + str(MAX_COLONNES) + ")"
			return out
		var ligne_s: String = ""
		var premier: bool = true
		for c in cells:
			var cellule: String = str(c)
			if cellule.length() > MAX_CELLULE:
				out["error"] = "cellule trop longue (plafond " + str(MAX_CELLULE) + ")"
				return out
			if cellule.contains(delimiteur) or cellule.contains("\"") or cellule.contains("\n"):
				cellule = "\"" + cellule.replace("\"", "\"\"") + "\""
			if not premier:
				ligne_s += delimiteur
			premier = false
			ligne_s += cellule
		sorties.append(ligne_s)
	out["ok"] = true
	out["texte"] = "\n".join(sorties)
	return out
