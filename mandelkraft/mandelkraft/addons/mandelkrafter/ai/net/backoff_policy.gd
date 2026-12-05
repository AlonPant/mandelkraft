class_name BackoffPolicy
extends RefCounted

## BackoffPolicy : repli exponentiel pur, AUCUN reseau. Calcule les delais
## d attente (millisecondes) pour chaque essai : delai initial, facteur 2,
## plafond. Jitter deterministe par graine (evite les tempetes de
## reconnexions synchronisees). Partage par netkit, remotekit et les
## appels de modeles distants.

const FACTEUR: int = 2
const DELAI_DEFAUT_MS: int = 500
const DELAI_MAX_DEFAUT_MS: int = 30000
const ESSAIS_MAX_DEFAUT: int = 6
const MAX_ESSAIS_CALCUL: int = 32

## Plan complet : delais en ms pour les essais 1..essais. Garde-fous :
## essais <= 0 = plan vide ; essais plafonne a MAX_ESSAIS_CALCUL ;
## delai_initial <= 0 = defaut ; delai_max < delai_initial = delai_initial.
func plan(essais: int, delai_initial_ms: int = DELAI_DEFAUT_MS, delai_max_ms: int = DELAI_MAX_DEFAUT_MS) -> Array:
	var out: Array = []
	if essais <= 0:
		return out
	var n: int = essais
	if n > MAX_ESSAIS_CALCUL:
		n = MAX_ESSAIS_CALCUL
	var init: int = delai_initial_ms
	if init <= 0:
		init = DELAI_DEFAUT_MS
	var plafond: int = delai_max_ms
	if plafond < init:
		plafond = init
	var courant: int = init
	var i: int = 0
	while i < n:
		out.append(courant)
		courant = courant * FACTEUR
		if courant > plafond:
			courant = plafond
		i += 1
	return out

## Delai en ms pour un essai donne (essai 1 = premier essai manque).
func delai_pour(essai: int, delai_initial_ms: int = DELAI_DEFAUT_MS, delai_max_ms: int = DELAI_MAX_DEFAUT_MS) -> int:
	if essai <= 0:
		return 0
	var p: Array = plan(essai, delai_initial_ms, delai_max_ms)
	if p.is_empty():
		return 0
	return int(p[p.size() - 1])

## Faut-il reessayer apres un echec sur l essai donne (1 = premier essai) ?
func doit_reessayer(essai: int, essais_max: int = ESSAIS_MAX_DEFAUT) -> bool:
	if essais_max <= 0:
		return false
	return essai < essais_max

## Somme des delais d un plan (temps total d attente avant abandon).
func total_plan(delais: Array) -> int:
	var total: int = 0
	for d: Variant in delais:
		total += int(d)
	return total

## Jitter deterministe : multiplie chaque delai par un facteur entre 1.0
## et 1.5 derive d une graine (aucun hasard global, reproductible).
func ajoute_jitter(delais: Array, graine: int) -> Array:
	var out: Array = []
	var etat: int = graine
	if etat <= 0:
		etat = 1
	for d: Variant in delais:
		etat = (etat * 1103515245 + 12345) % 2147483648
		var facteur: float = 1.0 + float(etat % 5000) / 10000.0
		out.append(int(float(int(d)) * facteur))
	return out

## Rapport texte une ligne pour les fenetres et les TOOLs.
func report(essais_max: int, delai_initial_ms: int, delai_max_ms: int) -> String:
	return "backoff : " + String.num(essais_max) + " essai(s) max, " + String.num(delai_initial_ms) + " ms initial, plafond " + String.num(delai_max_ms) + " ms"
