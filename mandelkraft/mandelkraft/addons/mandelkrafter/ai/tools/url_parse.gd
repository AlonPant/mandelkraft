extends RefCounted
## url_parse : decoupe d une URL (module urlkit).
## v1.0 : scheme, host, port, path, query (parametres dedoublonnes),
## fragment. Decomposition par operations de chaine. ascii pur.

func run(args: Dictionary) -> Dictionary:
	var url: String = str(args.get("url", ""))
	if url == "":
		return {"ok": false, "error": "argument url manquant"}
	var fragment: String = ""
	var diese: int = url.find("#")
	if diese >= 0:
		fragment = url.substr(diese + 1)
		url = url.substr(0, diese)
	var scheme: String = ""
	var sep: int = url.find("://")
	if sep >= 0:
		scheme = url.substr(0, sep)
		url = url.substr(sep + 3)
	var query: String = ""
	var interrogation: int = url.find("?")
	if interrogation >= 0:
		query = url.substr(interrogation + 1)
		url = url.substr(0, interrogation)
	var host: String = url
	var path: String = "/"
	var barre: int = url.find("/")
	if barre >= 0:
		host = url.substr(0, barre)
		path = url.substr(barre)
	var port: String = ""
	var deux_points: int = host.rfind(":")
	if deux_points >= 0:
		var suffixe: String = host.substr(deux_points + 1)
		if suffixe.is_valid_int():
			port = suffixe
			host = host.substr(0, deux_points)
	var params: Dictionary = {}
	if query != "":
		for morceau in query.split("&"):
			var egal: int = str(morceau).find("=")
			if egal >= 0:
				params[str(morceau).substr(0, egal)] = str(morceau).substr(egal + 1)
			elif str(morceau) != "":
				params[str(morceau)] = ""
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("scheme=" + scheme + " host=" + host + " port=" + (port if port != "" else "-"))
	lignes.append("path=" + path + " fragment=" + (fragment if fragment != "" else "-"))
	lignes.append("params : " + str(params.size()))
	for cle in params:
		lignes.append("  " + str(cle) + " = " + str(params[cle]))
	return {"ok": true, "scheme": scheme, "host": host, "port": port, "path": path, "fragment": fragment, "params": params, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"url": "https://exemple.test:8443/chemin/page?x=1&y=deux#ancre"})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("parse : echec")
	else:
		if str(r.get("scheme", "")) != "https" or str(r.get("host", "")) != "exemple.test" or str(r.get("port", "")) != "8443":
			echecs += 1
			notes.append("parse : composants incorrects")
		if str(r.get("path", "")) != "/chemin/page" or str(r.get("fragment", "")) != "ancre":
			echecs += 1
			notes.append("parse : path/fragment incorrects")
		var params: Dictionary = r.get("params", {})
		if params.size() != 2 or str(params.get("y", "")) != "deux":
			echecs += 1
			notes.append("parse : params incorrects")
	var e1: Dictionary = run({"url": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("url vide acceptee")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
