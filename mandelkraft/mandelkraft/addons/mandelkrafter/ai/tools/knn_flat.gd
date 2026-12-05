class_name KnnFlat
extends RefCounted
## KnnFlat : recherche des k plus proches voisins par similarite cosinus
## sur des embeddings PackedFloat32Array. pur calcul, plafonds 1024
## dimensions et 4096 vecteurs. resultats tries par score decroissant.

const MAX_DIM: int = 1024
const MAX_VECTEURS: int = 4096

func score(requete: PackedFloat32Array, vecteur: PackedFloat32Array) -> Dictionary:
	if requete.size() == 0 or requete.size() > MAX_DIM:
		return {"ok": false, "score": 0.0, "error": "dimension de requete invalide"}
	if vecteur.size() != requete.size():
		return {"ok": false, "score": 0.0, "error": "dimensions incompatibles"}
	var produit: float = 0.0
	var norme_q: float = 0.0
	var norme_v: float = 0.0
	for i: int in requete.size():
		produit += requete[i] * vecteur[i]
		norme_q += requete[i] * requete[i]
		norme_v += vecteur[i] * vecteur[i]
	if norme_q <= 0.0 or norme_v <= 0.0:
		return {"ok": false, "score": 0.0, "error": "vecteur nul"}
	return {"ok": true, "score": produit / sqrt(norme_q * norme_v), "error": ""}

func recherche(requete: PackedFloat32Array, index: Array, k: int) -> Dictionary:
	if requete.size() == 0 or requete.size() > MAX_DIM:
		return {"ok": false, "resultats": [], "error": "dimension de requete invalide"}
	if index.size() == 0 or index.size() > MAX_VECTEURS:
		return {"ok": false, "resultats": [], "error": "index vide ou trop grand"}
	if k <= 0:
		return {"ok": false, "resultats": [], "error": "k invalide"}
	var resultats: Array = []
	for idx: int in index.size():
		var v: PackedFloat32Array = index[idx] as PackedFloat32Array
		var s: Dictionary = score(requete, v)
		if not bool(s.get("ok", false)):
			return {"ok": false, "resultats": [], "error": str(s.get("error", "")) + " (vecteur " + str(idx) + ")"}
		resultats.append({"index": idx, "score": float(s.get("score", 0.0))})
	resultats.sort_custom(_tri_score_desc)
	var limite: int = k
	if limite > resultats.size():
		limite = resultats.size()
	return {"ok": true, "resultats": resultats.slice(0, limite), "error": ""}

func _tri_score_desc(a: Dictionary, b: Dictionary) -> bool:
	return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
