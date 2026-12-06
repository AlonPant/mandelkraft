class_name MemMapKit
extends RefCounted

# MemMap : cartographie memoire. Chaque store declare un domaine
# et un nom avec taille (octets ou unites) et compteur d entrees.
# Export texte lisible, comparaison de deux cartes, plafonds.

const PLAFOND_DOMAINES: int = 16
const PLAFOND_STORES: int = 64
const PLAFOND_TAILLE: int = 1000000000
const PLAFOND_ENTREES: int = 1000000
const PLAFOND_EXPORT: int = 2000

var _stores: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-z_]+$")
	return regex.search(nom) != null

func declarer_store(domaine: String, nom: String, taille: int, entrees: int) -> Dictionary:
	if not _est_nom_valide(domaine) or not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom ou domaine invalide"}
	if taille < 0 or taille > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "taille hors bornes"}
	if entrees < 0 or entrees > PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "compteur hors bornes"}
	if not _stores.has(domaine):
		if _stores.size() >= PLAFOND_DOMAINES:
			return {"ok": false, "resultat": {}, "error": "plafond de domaines atteint"}
		_stores[domaine] = {}
	var domaine_stores: Dictionary = _stores[domaine] as Dictionary
	if not domaine_stores.has(nom) and _compter_stores() >= PLAFOND_STORES:
		return {"ok": false, "resultat": {}, "error": "plafond de stores atteint"}
	domaine_stores[nom] = {"taille": taille, "entrees": entrees}
	return {"ok": true, "resultat": {"domaine": domaine, "nom": nom}, "error": ""}

func _compter_stores() -> int:
	var total: int = 0
	for domaine in _stores.keys():
		total += (_stores[domaine] as Dictionary).size()
	return total

func carte() -> Dictionary:
	var arbre: Dictionary = {}
	var total_taille: int = 0
	var total_entrees: int = 0
	for domaine in _stores.keys():
		var domaine_stores: Dictionary = _stores[domaine] as Dictionary
		var lignes: Array = []
		var taille_domaine: int = 0
		var entrees_domaine: int = 0
		for nom in domaine_stores.keys():
			var store: Dictionary = domaine_stores[nom] as Dictionary
			var taille: int = int(store.get("taille", 0))
			var entrees: int = int(store.get("entrees", 0))
			lignes.append({"nom": nom, "taille": taille, "entrees": entrees})
			taille_domaine += taille
			entrees_domaine += entrees
		lignes.sort_custom(Callable(self, "_comparer_lignes"))
		arbre[domaine] = {"stores": lignes, "taille": taille_domaine, "entrees": entrees_domaine}
		total_taille += taille_domaine
		total_entrees += entrees_domaine
	return {"ok": true, "resultat": {"arbre": arbre, "total_taille": total_taille, "total_entrees": total_entrees}, "error": ""}

func _comparer_lignes(a: Dictionary, b: Dictionary) -> bool:
	return str(a.get("nom", "")) < str(b.get("nom", ""))

func export_texte(plafond_lignes: int = PLAFOND_EXPORT) -> Dictionary:
	if plafond_lignes < 1 or plafond_lignes > PLAFOND_EXPORT:
		return {"ok": false, "resultat": {}, "error": "plafond hors bornes"}
	var c: Dictionary = carte()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	var arbre: Dictionary = res.get("arbre", {}) as Dictionary
	var lignes: Array = []
	lignes.append("CARTE MEMOIRE")
	lignes.append("total taille : " + str(int(res.get("total_taille", 0))))
	lignes.append("total entrees : " + str(int(res.get("total_entrees", 0))))
	for domaine in arbre.keys():
		var branche: Dictionary = arbre[domaine] as Dictionary
		lignes.append("[" + str(domaine) + "] taille " + str(int(branche.get("taille", 0))) + " entrees " + str(int(branche.get("entrees", 0))))
		for store in branche.get("stores", []) as Array:
			var s: Dictionary = store as Dictionary
			lignes.append("  " + str(s.get("nom", "")) + " : taille " + str(int(s.get("taille", 0))) + ", entrees " + str(int(s.get("entrees", 0))))
		if lignes.size() > plafond_lignes:
			break
	if lignes.size() > plafond_lignes:
		lignes = lignes.slice(0, plafond_lignes)
	var texte: String = ""
	for ligne in lignes:
		texte += (ligne as String) + "\n"
	return {"ok": true, "resultat": {"texte": texte, "lignes": lignes.size()}, "error": ""}

func diff(carte_a: Dictionary, carte_b: Dictionary) -> Dictionary:
	var res_a: Dictionary = carte_a.get("resultat", carte_a) as Dictionary
	var res_b: Dictionary = carte_b.get("resultat", carte_b) as Dictionary
	var arbre_a: Dictionary = res_a.get("arbre", {}) as Dictionary
	var arbre_b: Dictionary = res_b.get("arbre", {}) as Dictionary
	var ajoutes: Array = []
	var supprimes: Array = []
	var changes: Array = []
	for domaine in arbre_a.keys():
		if not arbre_b.has(domaine):
			supprimes.append(str(domaine))
			continue
		var branche_b: Dictionary = arbre_b[domaine] as Dictionary
		var stores_b: Dictionary = {}
		for store in branche_b.get("stores", []) as Array:
			var s: Dictionary = store as Dictionary
			stores_b[str(s.get("nom", ""))] = s
		var branche_a: Dictionary = arbre_a[domaine] as Dictionary
		for store in branche_a.get("stores", []) as Array:
			var s: Dictionary = store as Dictionary
			var nom: String = str(s.get("nom", ""))
			if not stores_b.has(nom):
				supprimes.append(str(domaine) + "/" + nom)
			else:
				var autre: Dictionary = stores_b[nom] as Dictionary
				if int(s.get("taille", 0)) != int(autre.get("taille", 0)) or int(s.get("entrees", 0)) != int(autre.get("entrees", 0)):
					changes.append(str(domaine) + "/" + nom)
	for domaine in arbre_b.keys():
		if not arbre_a.has(domaine):
			ajoutes.append(str(domaine))
			continue
		var branche_b: Dictionary = arbre_b[domaine] as Dictionary
		var stores_a: Dictionary = {}
		var branche_a: Dictionary = arbre_a[domaine] as Dictionary
		for store in branche_a.get("stores", []) as Array:
			stores_a[str((store as Dictionary).get("nom", ""))] = true
		for store in branche_b.get("stores", []) as Array:
			var nom: String = str((store as Dictionary).get("nom", ""))
			if not stores_a.has(nom):
				ajoutes.append(str(domaine) + "/" + nom)
	return {"ok": true, "resultat": {"ajoutes": ajoutes, "supprimes": supprimes, "changes": changes, "total": ajoutes.size() + supprimes.size() + changes.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declarer_store(domaine: String, nom: String, taille: int, entrees: int) -> Dictionary", "carte() -> Dictionary", "export_texte(plafond_lignes: int = PLAFOND_EXPORT) -> Dictionary", "diff(carte_a: Dictionary, carte_b: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memmapkit", "version": "1.3", "classe": "MemMapKit", "fichiers": ["addons/mandelkrafter/ai/core/mem_map.gd", "tests/memmap_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var m: MemMapKit = MemMapKit.new()
	var r1: Dictionary = m.declarer_store("agent", "cache_a", 100, 10)
	resultats.append({"nom": "declare_ok", "ok": bool(r1.get("ok", false))})
	var r2: Dictionary = m.declarer_store("MAUVAIS NOM", "x", 1, 1)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(r2.get("ok", true))})
	var r3: Dictionary = m.declarer_store("ui", "cache_b", -5, 1)
	resultats.append({"nom": "taille_negative_refusee", "ok": not bool(r3.get("ok", true))})
	m.declarer_store("ui", "cache_c", 200, 20)
	var c: Dictionary = m.carte()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	resultats.append({"nom": "carte_totaux", "ok": int(res.get("total_taille", 0)) == 300 and int(res.get("total_entrees", 0)) == 30})
	var ex: Dictionary = m.export_texte()
	var ex_res: Dictionary = ex.get("resultat", {}) as Dictionary
	resultats.append({"nom": "export_texte", "ok": str(ex_res.get("texte", "")).length() > 10})
	var m2: MemMapKit = MemMapKit.new()
	m2.declarer_store("agent", "cache_a", 150, 10)
	m2.declarer_store("tests", "cache_d", 50, 5)
	var d: Dictionary = m.diff(c, m2.carte())
	var d_res: Dictionary = d.get("resultat", {}) as Dictionary
	resultats.append({"nom": "diff_changes", "ok": (d_res.get("changes", []) as Array).has("agent/cache_a")})
	resultats.append({"nom": "diff_ajoutes", "ok": (d_res.get("ajoutes", []) as Array).has("tests/cache_d")})
	var ex2: Dictionary = m.export_texte(0)
	resultats.append({"nom": "plafond_refuse", "ok": not bool(ex2.get("ok", true))})
	var tout_ok: bool = true
	for r in resultats:
		if not bool((r as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
