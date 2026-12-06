class_name NoiseGen
extends RefCounted

## Generateur aleatoire deterministe par graine (LCG) + bruits proceduraux.
## Le LCG est un registre interne 31 bits : meme graine = meme sequence sur
## toutes les machines. Le bruit de valeur echantillonne un treillis d
## entiers hashes par la graine puis interpole de maniere lisse (smoothstep).
## Aucune allocation dans les fonctions chaudes.

const A_LCG: int = 1103515245
const C_LCG: int = 12345
const M_LCG: int = 2147483648

var graine: int = 1
var etat: int = 1

func _init(g: int = 1) -> void:
	graine = maxi(1, absi(g))
	etat = graine

func _suivant() -> int:
	etat = (etat * A_LCG + C_LCG) % M_LCG
	return etat

func entier(max_exclu: int) -> int:
	## entier dans [0, max_exclu[.
	var m: int = maxi(1, max_exclu)
	return _suivant() % m

func flottant() -> float:
	## flottant dans [0, 1[.
	return float(_suivant()) / float(M_LCG)

func choix(liste: Array) -> Variant:
	## rend un element au hasard, liste vide = null.
	if liste.is_empty():
		return null
	return liste[entier(liste.size())]

func _hash_grille(ix: int, iy: int) -> float:
	## valeur de noeud du treillis, deterministe par graine, dans [0, 1[.
	var h: int = ix * 374761393 + iy * 668265263 + graine * 1274126177
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(absi(h) % 100000) / 100000.0

static func _lisse(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)

func bruit_1d(x: float) -> float:
	## bruit de valeur 1D continu dans [0, 1[.
	var i0: int = int(floor(x))
	var t: float = _lisse(x - floor(x))
	var a: float = _hash_grille(i0, 0)
	var b: float = _hash_grille(i0 + 1, 0)
	return a + (b - a) * t

func bruit_2d(x: float, y: float) -> float:
	## bruit de valeur 2D continu dans [0, 1[ (bilineare lisse).
	var i0: int = int(floor(x))
	var j0: int = int(floor(y))
	var tx: float = _lisse(x - floor(x))
	var ty: float = _lisse(y - floor(y))
	var a: float = _hash_grille(i0, j0)
	var b: float = _hash_grille(i0 + 1, j0)
	var c: float = _hash_grille(i0, j0 + 1)
	var d: float = _hash_grille(i0 + 1, j0 + 1)
	var haut: float = a + (b - a) * tx
	var bas: float = c + (d - c) * tx
	return haut + (bas - haut) * ty

func fbm_2d(x: float, y: float, octaves: int = 4) -> float:
	## bruit fractal somme d octaves, amplitude moitie a chaque octave,
	## resultat ramene dans [0, 1[.
	var n: int = clampi(octaves, 1, 8)
	var total: float = 0.0
	var amplitude: float = 1.0
	var frequence: float = 1.0
	var max_amp: float = 0.0
	for i: int in range(n):
		total += bruit_2d(x * frequence, y * frequence) * amplitude
		max_amp += amplitude
		amplitude *= 0.5
		frequence *= 2.0
	if max_amp <= 0.0:
		return 0.0
	return total / max_amp

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["graine"] = graine
	d["etat"] = etat
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	if typeof(d.get("graine", null)) != TYPE_INT:
		return false
	if typeof(d.get("etat", null)) != TYPE_INT:
		return false
	graine = int(d.get("graine"))
	etat = int(d.get("etat"))
	return true
func rapport() -> String:
	return "generateur bruit : graine " + str(graine) + ", etat " + str(etat)