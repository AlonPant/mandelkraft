class_name PathTool
extends RefCounted

## normalisation de chemins pour l agent mandelkraft.
## jointure base + chemin si relatif, separateurs "/" unifies, reduction des
## "//" et des segments ".", resolution simple des ".." (sans toucher au disque).
## pur calcul, aucun fichier, aucun reseau. typage strict, ascii sans accents.

const PLAFOND: int = 4096

func norm(chemin: String, base: String) -> Dictionary:
	if chemin == "":
		return {"ok": false, "error": "chemin vide refuse", "chemin": ""}
	if chemin.length() > PLAFOND or base.length() > PLAFOND:
		return {"ok": false, "error": "chemin trop long (plafond 4096)", "chemin": ""}
	var p: String = chemin.replace("\\", "/")
	var b: String = base.replace("\\", "/")
	var absolu: bool = p.begins_with("res://") or p.begins_with("user://") or p.begins_with("/")
	if not absolu:
		if b == "":
			b = "res://"
		p = b + ("" if b.ends_with("/") else "/") + p
	var scheme: String = ""
	var reste: String = p
	if p.begins_with("res://"):
		scheme = "res://"
		reste = p.substr(6)
	elif p.begins_with("user://"):
		scheme = "user://"
		reste = p.substr(8)
	elif p.begins_with("/"):
		scheme = "/"
		reste = p.substr(1)
	var morceaux: PackedStringArray = reste.split("/", false)
	var pile: Array = []
	for m: String in morceaux:
		if m == ".":
			continue
		if m == "..":
			if pile.size() > 0 and str(pile[pile.size() - 1]) != "..":
				pile.pop_back()
			continue
		pile.append(m)
	var out: String = scheme + "/".join(pile)
	return {"ok": true, "error": "", "chemin": out}

func extension(p: String) -> String:
	var nom: String = p.replace("\\", "/").get_file()
	var pos: int = nom.rfind(".")
	if pos <= 0:
		return ""
	return nom.substr(pos + 1).to_lower()

func nom_sans_ext(p: String) -> String:
	var nom: String = p.replace("\\", "/").get_file()
	var pos: int = nom.rfind(".")
	if pos <= 0:
		return nom
	return nom.substr(0, pos)

func relatif(p: String, base: String) -> Dictionary:
	var r: Dictionary = norm(p, "")
	if not bool(r.get("ok", false)):
		return r
	var rb: Dictionary = norm(base, "")
	if not bool(rb.get("ok", false)):
		return rb
	var chemin: String = str(r.get("chemin", ""))
	var racine: String = str(rb.get("chemin", ""))
	if racine == "" or not chemin.begins_with(racine):
		return {"ok": false, "error": "hors de la base", "chemin": chemin}
	var reste2: String = chemin.substr(racine.length())
	if reste2.begins_with("/"):
		reste2 = reste2.substr(1)
	return {"ok": true, "error": "", "chemin": reste2}

func report(r: Dictionary) -> String:
	return "chemin : " + str(r.get("chemin", ""))
