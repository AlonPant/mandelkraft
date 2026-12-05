extends RefCounted
## safe_name : noms de fichiers surs (module slugkit).
## v3.0 : actions nettoyer (caracteres interdits remplaces, extension
## conservee) et unique (rendu unique dans un repertoire existant en
## ajoutant _2, _3...). ascii pur, typage strict.

const INTERDITS: String = "\\/:*?\"<>|"

func _nettoyer_base(nom: String) -> String:
	var res: String = ""
	for c in nom:
		var code: int = c.unicode_at(0)
		if INTERDITS.contains(c) or code < 32 or code == 127:
			res += "_"
		else:
			res += c
	res = res.strip_edges()
	while res.contains("__"):
		res = res.replace("__", "_")
	if res == "":
		res = "sans_nom"
	return res

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "nettoyer"))
	var nom: String = str(args.get("nom", args.get("fichier", "")))
	if nom == "":
		return {"ok": false, "error": "argument nom manquant"}
	var nom_net: String = _nettoyer_base(nom)
	var extension: String = nom_net.get_extension()
	var noyau: String = nom_net.get_basename() if extension != "" else nom_net
	match action:
		"nettoyer":
			if extension != "":
				nom_net = noyau + "." + extension
			return {"ok": true, "nom": nom_net, "resultat": nom_net}
		"unique":
			var repertoire: String = str(args.get("repertoire", ""))
			if repertoire == "":
				return {"ok": false, "error": "argument repertoire manquant pour action unique"}
			var dir: DirAccess = DirAccess.open(repertoire)
			if dir == null:
				return {"ok": false, "error": "repertoire inaccessible : " + repertoire}
			var candidat: String = nom_net
			var compteur: int = 1
			while dir.file_exists(candidat):
				compteur += 1
				var suffixe: String = "_" + str(compteur)
				if extension != "":
					candidat = noyau + suffixe + "." + extension
				else:
					candidat = noyau + suffixe
			return {"ok": true, "nom": candidat, "resultat": candidat}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (nettoyer, unique)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var n1: Dictionary = run({"nom": "mon fichier (final).gd"})
	if str(n1.get("nom", "")) != "mon fichier (final).gd":
		echecs += 1
		notes.append("nom valide modifie a tort")
	var n2: Dictionary = run({"nom": "rapport: v2?.txt"})
	if str(n2.get("nom", "")) != "rapport_ v2_.txt":
		echecs += 1
		notes.append("caracteres interdits : rapport_ v2_.txt attendu")
	var n3: Dictionary = run({"nom": "sans_extension"})
	if str(n3.get("nom", "")) != "sans_extension":
		echecs += 1
		notes.append("nom sans extension modifie")
	var rep_t: String = "user://zk_safe_name"
	DirAccess.make_dir_recursive_absolute(rep_t)
	var f1: String = rep_t + "/doc.txt"
	var fa: FileAccess = FileAccess.open(f1, FileAccess.WRITE)
	if fa != null:
		fa.store_string("x")
		fa.close()
	var u1: Dictionary = run({"action": "unique", "nom": "doc.txt", "repertoire": rep_t})
	if str(u1.get("nom", "")) != "doc_2.txt":
		echecs += 1
		notes.append("unique : doc_2.txt attendu")
	var u2: Dictionary = run({"action": "unique", "nom": "autre.txt", "repertoire": rep_t})
	if str(u2.get("nom", "")) != "autre.txt":
		echecs += 1
		notes.append("unique : nom libre conserve")
	DirAccess.remove_absolute(f1)
	DirAccess.remove_absolute(rep_t)
	var e1: Dictionary = run({"action": "unique", "nom": "x.txt", "repertoire": "user://zk_repertoire_inexistant"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("repertoire inexistant accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
