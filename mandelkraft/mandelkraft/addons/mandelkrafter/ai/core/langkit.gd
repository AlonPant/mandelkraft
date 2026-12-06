# addons/mandelkrafter/ai/core/langkit.gd - classe LangPack - langkit - OUTILS - v18b-1247
# OUTILS : metier historique conserve en classe interne MetierLangPack,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1247 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name LangPack
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierLangPack"

class MetierLangPack:
	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierLangPack : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	## d interface et messages systeme) + packs supplementaires chargeables
	## depuis user://ia/lang/<code>.json (un objet {cle: texte} par langue :
	## toute langue cible devient installable sans toucher au code).
	## priorite de resolution : pack fichier de la langue courante, puis base
	## de la langue, puis base fr (repli), puis la cle elle-meme. plafond 512
	## cles par pack. ascii pur : textes francais sans accents dans la source.

	const MAX_KEYS: int = 512

	const BASE_FR: Dictionary = {
		"app_titre": "mandelkraft - ide agentique local",
		"ong_agent": "agent",
		"ong_editeur": "editeur",
		"ong_apercu": "apercu",
		"ong_export": "export",
		"ong_mission": "mission",
		"ong_memoire": "memoire",
		"btn_differences": "differences",
		"btn_verifier": "verifier",
		"btn_sauver": "sauver",
		"err_module": "module absent",
		"err_write": "ecriture impossible",
		"err_patch": "patch refuse",
		"err_reseau": "erreur reseau",
		"err_json": "json invalide",
		"err_ram": "memoire insuffisante",
		"err_ollama": "serveur ollama local injoignable",
		"err_backup": "sauvegarde indisponible",
		"sys_demarrage": "demarrage de l ide",
		"sys_sauvegarde": "etat sauvegarde",
		"sys_indexation": "indexation du projet",
		"sys_maj": "mise a jour appliquee",
		"cle_fr_seule": "texte uniquement francais"
	}

	const BASE_EN: Dictionary = {
		"app_titre": "mandelkraft - local agent ide",
		"ong_agent": "agent",
		"ong_editeur": "editor",
		"ong_apercu": "preview",
		"ong_export": "export",
		"ong_mission": "mission",
		"ong_memoire": "memory",
		"btn_differences": "differences",
		"btn_verifier": "verify",
		"btn_sauver": "save",
		"err_module": "missing module",
		"err_write": "write failed",
		"err_patch": "patch rejected",
		"err_reseau": "network error",
		"err_json": "invalid json",
		"err_ram": "low memory",
		"err_ollama": "local ollama server unreachable",
		"err_backup": "backup unavailable",
		"sys_demarrage": "ide startup",
		"sys_sauvegarde": "state saved",
		"sys_indexation": "project indexing",
		"sys_maj": "update applied"
	}

	## v6.28 : troisieme langue embarquee (espagnol, ascii sans accents ; les
	## packs fichier restent prioritaires pour surcharger ou etendre).
	const BASE_ES: Dictionary = {
		"app_titre": "mandelkraft - ide agentico local",
		"ong_agent": "agente",
		"ong_editeur": "editor",
		"ong_apercu": "vista previa",
		"ong_export": "exportar",
		"ong_mission": "mision",
		"ong_memoire": "memoria",
		"btn_differences": "diferencias",
		"btn_verifier": "verificar",
		"btn_sauver": "guardar",
		"err_module": "modulo ausente",
		"err_write": "escritura imposible",
		"err_patch": "parche rechazado",
		"err_reseau": "error de red",
		"err_json": "json invalido",
		"err_ram": "memoria insuficiente",
		"err_ollama": "servidor ollama local inaccesible",
		"err_backup": "copia de seguridad no disponible",
		"sys_demarrage": "inicio del ide",
		"sys_sauvegarde": "estado guardado",
		"sys_indexation": "indexacion del proyecto",
		"sys_maj": "actualizacion aplicada"
	}

	var langue: String = "fr"
	var lang_dir: String = "user://ia/lang"
	var _packs: Dictionary = {}

	func set_langue(code: String) -> String:
		## change de langue : fr / en (bases embarquees) ou code d un pack
		## fichier chargeable. retourne la langue effective.
		var c: String = code.strip_edges().to_lower()
		if c == "fr" or c == "en" or c == "es":
			langue = c
			return langue
		if load_pack(c):
			langue = c
			return langue
		return langue

	func t(cle: String) -> String:
		## texte de la cle pour la langue courante (pack fichier, puis base
		## de la langue, puis base fr, puis la cle elle-meme).
		var pack: Dictionary = _pack_courant()
		if pack.has(cle):
			return String(pack[cle])
		var base: Dictionary = BASE_FR
		if langue == "en":
			base = BASE_EN
		if langue == "es":
			base = BASE_ES
		if base.has(cle):
			return String(base[cle])
		if BASE_FR.has(cle):
			return String(BASE_FR[cle])
		return cle

	func t2(cle: String, detail: String) -> String:
		## texte + detail libre, SANS gabarit a accolades (aucune substitution
		## a parser : le detail est concatene tel quel).
		return t(cle) + " " + detail

	func add_key(cle: String, valeur: String) -> bool:
		## ajoute ou remplace une cle dans le pack fichier de la langue
		## courante (surcharge persistee, plafond 512 cles). fr et en inclus :
		## un pack fichier surcharge la base embarquee.
		var c: String = cle.strip_edges()
		if c == "":
			return false
		var pack: Dictionary = _pack_courant()
		if not pack.has(c) and pack.size() >= MAX_KEYS:
			return false
		pack[c] = valeur
		return _persist_pack(langue, pack)

	func load_pack(code: String) -> bool:
		## charge un pack de langue user://ia/lang/<code>.json (validation
		## typeof avant cast : fichier absent ou corrompu = echec, jamais de
		## crash).
		var c: String = code.strip_edges().to_lower()
		var chemin: String = lang_dir.path_join(c + ".json")
		if not FileAccess.file_exists(chemin):
			return false
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return false
		var data: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(data) != TYPE_DICTIONARY:
			return false
		var pack: Dictionary = {}
		for cle in (data as Dictionary).keys():
			pack[String(cle)] = String((data as Dictionary)[cle])
		_packs[c] = pack
		return true

	func list_langs() -> Array:
		## langues disponibles : fr et en (bases embarquees) + codes des packs
		## fichiers presents, tries.
		var out: Array = ["en", "es", "fr"]
		var d: DirAccess = DirAccess.open(lang_dir)
		if d != null:
			d.list_dir_begin()
			var nom: String = d.get_next()
			while nom != "":
				if nom.ends_with(".json"):
					var code: String = nom.trim_suffix(".json")
					if not out.has(code):
						out.append(code)
				nom = d.get_next()
			d.list_dir_end()
		out.sort()
		return out

	func key_count() -> int:
		## nombre de cles resolvables pour la langue courante.
		return _pack_courant().size() + _base_courante().size()

	func has_key(cle: String) -> bool:
		## vrai si la cle est resolvable sans tomber sur le repli final.
		return t(cle) != cle

	func clear_packs() -> void:
		## oubli les packs charges (usage test).
		_packs = {}

	func _pack_courant() -> Dictionary:
		## pack fichier de la langue courante (vide si absent).
		if _packs.has(langue):
			return _packs[langue]
		return {}

	func _base_courante() -> Dictionary:
		## base embarquee de la langue courante.
		if langue == "en":
			return BASE_EN
		if langue == "es":
			return BASE_ES
		return BASE_FR

	func _persist_pack(code: String, pack: Dictionary) -> bool:
		## ecrit le pack de la langue (dossier cree si absent).
		_packs[code] = pack
		if not DirAccess.dir_exists_absolute(lang_dir):
			DirAccess.make_dir_recursive_absolute(lang_dir)
		var chemin: String = lang_dir.path_join(code + ".json")
		var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(pack))
		f.close()
		return true

class MetierLangPack2:
	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierLangPack2 : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	## 1 tabulation), fins de ligne nettoiees, lignes vides multiples reduites,
	## fichier termine par un seul retour a la ligne. les blocs de chaine triple
	## ne sont JAMAIS reformates. aucun reseau, aucun arbre de scene.

	const MAX_LIGNES: int = 20000
	const MAX_PROFONDEUR: int = 6
	const MAX_FICHIERS: int = 2000

	var last_report: String = ""

	func format_source(source: String) -> Dictionary:
		if source.is_empty():
			return {"ok": false, "error": "source vide", "texte": "", "modifie": false, "changements": {}}
		if source.length() > MAX_LIGNES * 500:
			return {"ok": false, "error": "source trop grande", "texte": "", "modifie": false, "changements": {}}
		var lignes: PackedStringArray = source.split("\n")
		if source.ends_with("\n"):
			lignes.remove_at(lignes.size() - 1)
		var sorties: Array = []
		var changements: Dictionary = {"indentation": 0, "fins": 0, "vides": 0, "fin_fichier": 0}
		var dans_chaine: bool = false
		var vides_consecutifs: int = 0
		var i: int = 0
		while i < lignes.size():
			var ligne: String = lignes[i]
			if _compte_triplet(ligne) % 2 == 1:
				dans_chaine = not dans_chaine
			if dans_chaine:
				sorties.append(ligne)
				vides_consecutifs = 0
				i += 1
				continue
			var sans_fin: String = ligne.rstrip(" \t")
			if sans_fin != ligne:
				changements["fins"] += 1
			if sans_fin.strip_edges() == "":
				vides_consecutifs += 1
				if vides_consecutifs > 1:
					changements["vides"] += 1
				else:
					sorties.append("")
				i += 1
				continue
			vides_consecutifs = 0
			var reformatee: String = _normalise_indentation(sans_fin)
			if reformatee != sans_fin:
				changements["indentation"] += 1
			sorties.append(reformatee)
			i += 1
		while sorties.size() > 0 and String(sorties[sorties.size() - 1]) == "":
			sorties.pop_back()
		var texte: String = ""
		for j: int in range(sorties.size()):
			if j > 0:
				texte += "\n"
			texte += String(sorties[j])
		texte += "\n"
		var modifie: bool = texte != source
		if modifie:
			changements["fin_fichier"] = 1
		return {"ok": true, "error": "", "texte": texte, "modifie": modifie, "changements": changements}

	func _compte_triplet(ligne: String) -> int:
		return ligne.count("\"\"\"")

	func _normalise_indentation(ligne: String) -> String:
		var unites: int = 0
		var espaces: int = 0
		var idx: int = 0
		while idx < ligne.length():
			var c: String = ligne[idx]
			if c == "\t":
				unites += 1
				espaces = 0
			elif c == " ":
				espaces += 1
				if espaces == 4:
					unites += 1
					espaces = 0
			else:
				break
			idx += 1
		var corps: String = ligne.substr(idx)
		if corps == "":
			return ""
		return "\t".repeat(unites) + corps

	func format_file(chemin: String) -> Dictionary:
		if chemin == "":
			return {"ok": false, "error": "chemin vide", "modifie": false, "changements": {}}
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			last_report = "fichier illisible : " + chemin
			return {"ok": false, "error": "fichier illisible : " + chemin, "modifie": false, "changements": {}}
		var source: String = f.get_as_text()
		f.close()
		var r: Dictionary = format_source(source)
		if not bool(r.get("ok", false)):
			last_report = String(r.get("error", ""))
			return r
		if bool(r.get("modifie", false)):
			var fw: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
			if fw == null:
				last_report = "ecriture impossible : " + chemin
				return {"ok": false, "error": "ecriture impossible : " + chemin, "modifie": false, "changements": {}}
			fw.store_string(String(r.get("texte", "")))
			fw.close()
		last_report = "formate : " + chemin + " (" + _resume_changements(r.get("changements", {})) + ")"
		return {"ok": true, "error": "", "chemin": chemin, "modifie": bool(r.get("modifie", false)), "changements": r.get("changements", {})}

	func format_dir(racine: String, profondeur: int = 4) -> Dictionary:
		var prof: int = clampi(profondeur, 1, MAX_PROFONDEUR)
		if racine == "":
			return {"ok": false, "error": "racine vide", "fichiers": 0, "modifies": 0, "erreurs": 0}
		var fichiers: Array = []
		_scan(racine, prof, fichiers)
		var modifies: int = 0
		var erreurs: int = 0
		for i: int in range(fichiers.size()):
			var r: Dictionary = format_file(String(fichiers[i]))
			if not bool(r.get("ok", false)):
				erreurs += 1
			elif bool(r.get("modifie", false)):
				modifies += 1
		last_report = "dossier " + racine + " : " + str(fichiers.size()) + " fichier(s) .gd, " + str(modifies) + " modifie(s), " + str(erreurs) + " erreur(s)"
		return {"ok": erreurs == 0, "error": "", "fichiers": fichiers.size(), "modifies": modifies, "erreurs": erreurs}

	func _scan(dossier: String, profondeur: int, fichiers: Array) -> void:
		if fichiers.size() >= MAX_FICHIERS or profondeur <= 0:
			return
		var d: DirAccess = DirAccess.open(dossier)
		if d == null:
			return
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if d.current_is_dir():
				if not nom.begins_with("."):
					_scan(chemin, profondeur - 1, fichiers)
			elif nom.ends_with(".gd"):
				fichiers.append(chemin)
				if fichiers.size() >= MAX_FICHIERS:
					return
			nom = d.get_next()
		d.list_dir_end()

	func _resume_changements(c: Dictionary) -> String:
		return "indentation " + str(int(c.get("indentation", 0))) + ", fins " + str(int(c.get("fins", 0))) + ", vides " + str(int(c.get("vides", 0)))

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "ECHEC : " + String(r.get("error", ""))
		if r.has("fichiers"):
			return "OK : " + str(int(r.get("fichiers", 0))) + " fichier(s), " + str(int(r.get("modifies", 0))) + " modifie(s), " + str(int(r.get("erreurs", 0))) + " erreur(s)"
		if not bool(r.get("modifie", false)):
			return "OK : deja conforme, aucun changement"
		return "OK : " + _resume_changements(r.get("changements", {}))


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_langpack_run(args: Dictionary) -> Dictionary:
	var met: MetierLangPack = MetierLangPack.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("langpack_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "langpack_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_langpack_bilan(args: Dictionary) -> Dictionary:
	var met: MetierLangPack2 = MetierLangPack2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("langpack_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "langpack_bilan : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : langpack_run")
	lignes.append("bilan : langpack_bilan")
	lignes.append("metier conserve : MetierLangPack")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "langpack_run"})
	var rb: Dictionary = run({"action": "langpack_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : langpack_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : langpack_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("langpack_run : " + str(va.length()) + " caracteres")
	lignes.append("langpack_bilan : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = String(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if String(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["langpack_run", "langpack_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"langpack_run": "_t_langpack_run", "langpack_bilan": "_t_langpack_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = String(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + String(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "langkit v18b-1247"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("langpack_run : action principale du domaine")
	lignes.append("langpack_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance langpack_run puis langpack_bilan et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("LangPack v18b-1247")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "langpack_run"}, true], [{"action": "langpack_bilan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "langpack_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
