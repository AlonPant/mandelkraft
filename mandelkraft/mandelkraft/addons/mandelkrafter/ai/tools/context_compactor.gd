class_name ContextCompactor
extends RefCounted

## anti-derive contextuelle des agents mandelkraft.
## compacte un historique trop long en resume synthetique : objectif conserve,
## tours anterieurs compresses (premiere ligne de chacun), dernieres
## observations intactes. pur calcul, aucun fichier, aucun reseau.

const PLAFOND_DEFAUT: int = 6000
const GARDER_DERNIERS: int = 3

func compacte(objectif: String, historique: Array, plafond: int = PLAFOND_DEFAUT) -> Dictionary:
	if objectif.is_empty():
		return {"ok": false, "erreur": "objectif vide"}
	if historique.is_empty():
		return {"ok": true, "texte": "objectif : " + objectif, "avant": 0, "apres": objectif.length() + 11, "compacts": 0}
	var avant: int = objectif.length()
	for h in historique:
		avant += str(h).length() + 1
	var garder: int = GARDER_DERNIERS
	if garder > historique.size():
		garder = historique.size()
	var anciens: int = historique.size() - garder
	var lignes: String = "objectif : " + objectif + "\n"
	if anciens > 0:
		lignes += "tours anterieurs (" + str(anciens) + ", compresses) :\n"
		for i in range(anciens):
			var ligne: String = str(historique[i]).split("\n")[0]
			if ligne.length() > 120:
				ligne = ligne.substr(0, 120)
			lignes += "- " + ligne + "\n"
	lignes += "dernieres observations :\n"
	for i in range(anciens, historique.size()):
		lignes += str(historique[i]) + "\n"
	var texte: String = lignes.strip_edges()
	var apres: int = texte.length()
	if apres > plafond:
		texte = texte.substr(apres - plafond, plafond)
		apres = plafond
	return {"ok": true, "texte": texte, "avant": avant, "apres": apres, "compacts": anciens}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "contexte : REFUS " + str(r.get("erreur", "?"))
	return "contexte : " + str(int(r.get("avant", 0))) + " -> " + str(int(r.get("apres", 0))) + " caracteres, " + str(int(r.get("compacts", 0))) + " tour(s) compact(s)"
