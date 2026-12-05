class_name RandTool
extends RefCounted
## RandTool : aleatoire DETERMINISTE par graine (LCG 1103515245, comme
## backoffkit). meme graine = meme sequence, donc reproductible et testable.
## int_borne(graine, mini, maxi) entier dans [mini, maxi] (bornes inversees
## corrigees), flottant(graine) dans [0, 1), choix(graine, liste) un element,
## melange(graine, liste) Fisher-Yates, echantillon(graine, liste, n) sans
## remise. pur calcul : aucun fichier, aucun reseau. typage strict, ascii,
## tabs, aucun walrus.

const A: int = 1103515245
const C: int = 12345
const M: int = 2147483648

func _suivant(etat: int) -> int:
	return (etat * A + C) % M

func int_borne(graine: int, mini: int, maxi: int) -> Dictionary:
	if maxi < mini:
		var tmp: int = mini
		mini = maxi
		maxi = tmp
	var etat: int = _suivant(graine % M)
	var amplitude: int = maxi - mini + 1
	return {"ok": true, "valeur": mini + int(etat % amplitude), "error": ""}

func flottant(graine: int) -> float:
	var etat: int = _suivant(graine % M)
	return float(etat) / float(M)

func choix(graine: int, liste: Array) -> Dictionary:
	if liste.is_empty():
		return {"ok": false, "valeur": null, "error": "liste vide"}
	var r: Dictionary = int_borne(graine, 0, liste.size() - 1)
	return {"ok": true, "valeur": liste[int(r.get("valeur", 0))], "error": ""}

func melange(graine: int, liste: Array) -> Array:
	var out: Array = liste.duplicate()
	var etat: int = graine % M
	var i: int = out.size() - 1
	while i > 0:
		etat = _suivant(etat)
		var j: int = int(etat % (i + 1))
		var tmp: Variant = out[i]
		out[i] = out[j]
		out[j] = tmp
		i -= 1
	return out

func echantillon(graine: int, liste: Array, n: int) -> Dictionary:
	if n < 0 or n > liste.size():
		return {"ok": false, "valeurs": [], "error": "taille hors bornes"}
	var mel: Array = melange(graine, liste)
	var out: Array = []
	for i: int in range(n):
		out.append(mel[i])
	return {"ok": true, "valeurs": out, "error": ""}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "rand : ERREUR : " + str(r.get("error", ""))
	if r.has("valeurs"):
		return "rand : " + str(r.get("valeurs"))
	return "rand : " + str(r.get("valeur"))
