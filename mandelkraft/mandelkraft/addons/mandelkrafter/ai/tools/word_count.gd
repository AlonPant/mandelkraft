class_name WordCount
extends RefCounted
## WordCount : comptage de mots, lignes et caracteres, top des mots par
## frequence. texte plafonne a MAX_TAILLE (1 Mo). les mots sont des
## sequences de caracteres alphanumeriques (separateurs : tout le reste).
## count_fichier lit un fichier texte (absent = echec explique).
## typage strict, ascii sans accents, tabs. aucun reseau.

const MAX_TAILLE: int = 1048576

var last_report: Dictionary = {}

func count_texte(texte: String) -> Dictionary:
	if texte.length() > MAX_TAILLE:
		return {"ok": false, "error": "texte trop long (max 1 Mo)"}
	var lignes: int = 0
	if texte != "":
		lignes = 1
		for c: String in texte:
			if c == "\n":
				lignes += 1
	var mots: PackedStringArray = texte.to_lower().split(" \t\n\r.,;:!?()[]{}\"'-_/", false)
	var freq: Dictionary = {}
	for m: String in mots:
		if m != "":
			freq[m] = int(freq.get(m, 0)) + 1
	return {"ok": true, "mots": mots.size(), "lignes": lignes, "caracteres": texte.length(), "uniques": freq.size(), "freq": freq, "error": ""}

func count_fichier(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier absent : " + chemin}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {"ok": false, "error": "ouverture impossible : " + chemin}
	var texte: String = f.get_as_text()
	f.close()
	return count_texte(texte)

func _tri_freq(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("n", 0)) > int(b.get("n", 0))

func top_mots(r: Dictionary, n: int = 10) -> Array:
	var freq: Dictionary = r.get("freq", {})
	var entrees: Array = []
	for k: Variant in freq.keys():
		entrees.append({"mot": str(k), "n": int(freq.get(k, 0))})
	entrees.sort_custom(Callable(self, "_tri_freq"))
	return entrees.slice(0, clampi(n, 1, 100))

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "wc : ERREUR : " + str(r.get("error", ""))
	return "wc : " + str(int(r.get("mots", 0))) + " mots, " + str(int(r.get("lignes", 0))) + " lignes, " + str(int(r.get("caracteres", 0))) + " caracteres, " + str(int(r.get("uniques", 0))) + " mots uniques"
