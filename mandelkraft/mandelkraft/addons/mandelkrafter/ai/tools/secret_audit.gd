extends RefCounted
## secret_audit : audit local d un secret (module passkit).
## v3.0 : score sur 100, detection de motifs faibles (sequences, repetitions,
## mots courants, annees), estimation d entropie, recommandations.
## rien n est stocke ni envoye sur le reseau. ascii pur, typage strict.

const MOTS_FAIBLES: String = "password,motdepasse,azerty,qwerty,123456,admin,root,login,secret,dragon,iloveyou,bienvenue,welcome,hello,test"
const SEQUENCES: Array = ["012", "123", "234", "345", "456", "567", "678", "789", "abc", "bcd", "cde", "def", "efg", "qwe", "wer", "aze", "zer", "erty"]

func _classes(secret: String) -> Dictionary:
	var minuscule: bool = false
	var majuscule: bool = false
	var chiffre: bool = false
	var symbole: bool = false
	for c in secret:
		var code: int = c.unicode_at(0)
		if code >= 97 and code <= 122:
			minuscule = true
		elif code >= 65 and code <= 90:
			majuscule = true
		elif code >= 48 and code <= 57:
			chiffre = true
		else:
			symbole = true
	return {"minuscule": minuscule, "majuscule": majuscule, "chiffre": chiffre, "symbole": symbole}

func _charset(classes: Dictionary) -> int:
	var n: int = 26
	if bool(classes.get("majuscule", false)):
		n += 26
	if bool(classes.get("chiffre", false)):
		n += 10
	if bool(classes.get("symbole", false)):
		n += 32
	return n

func run(args: Dictionary) -> Dictionary:
	var secret: String = str(args.get("secret", args.get("mot_de_passe", "")))
	if secret == "":
		return {"ok": false, "error": "argument secret manquant (rien n est stocke ni transmis)"}
	var classes: Dictionary = _classes(secret)
	var longueur: int = secret.length()
	var nb_classes: int = 0
	for c_v in classes.values():
		if bool(c_v):
			nb_classes += 1
	var entropie: float = float(longueur) * (log(float(_charset(classes))) / log(2.0))
	var score: float = 100.0
	var problemes: Array = []
	var recommandations: Array = []
	if longueur < 8:
		score -= 40.0
		problemes.append("trop court (" + str(longueur) + " < 8)")
		recommandations.append("utilisez au moins 12 caracteres")
	elif longueur < 12:
		score -= 20.0
		problemes.append("longueur limitee (" + str(longueur) + ")")
		recommandations.append("visez 16 caracteres ou plus")
	elif longueur < 16:
		score -= 10.0
		recommandations.append("16 caracteres ou plus pour un secret durable")
	if nb_classes < 4:
		score -= 10.0 * float(4 - nb_classes)
		var manquants: PackedStringArray = PackedStringArray()
		if not bool(classes["majuscule"]):
			manquants.append("majuscule")
		if not bool(classes["chiffre"]):
			manquants.append("chiffre")
		if not bool(classes["symbole"]):
			manquants.append("symbole")
		if manquants.size() > 0:
			problemes.append("classes absentes : " + ", ".join(manquants))
			recommandations.append("melangez majuscules, chiffres et symboles")
	var bas: String = secret.to_lower()
	for mot_v in MOTS_FAIBLES.split(","):
		if bas.contains(str(mot_v)):
			score -= 15.0
			problemes.append("mot courant present : " + str(mot_v))
			recommandations.append("evitez les mots courants et previsions")
			break
	for seq_v in SEQUENCES:
		if bas.contains(str(seq_v)):
			score -= 15.0
			problemes.append("sequence previsible : " + str(seq_v))
			recommandations.append("evitez les suites de touches ou de caracteres")
			break
	var reg_rep: RegEx = RegEx.create_from_string("(.)\\1\\1")
	if reg_rep.search(secret) != null:
		score -= 15.0
		problemes.append("caractere repete 3 fois ou plus")
		recommandations.append("evitez les repetitions de caractere")
	var reg_an: RegEx = RegEx.create_from_string("(19|20)[0-9]{2}")
	if reg_an.search(secret) != null:
		score -= 10.0
		problemes.append("annee probable (19xx / 20xx)")
		recommandations.append("evitez les annees et dates")
	if entropie < 45.0:
		score -= 15.0
		problemes.append("entropie faible (%.0f bits)" % entropie)
	elif entropie < 60.0:
		score -= 5.0
	score = clampf(score, 0.0, 100.0)
	var force: String = "tres faible"
	if score >= 80.0:
		force = "forte"
	elif score >= 60.0:
		force = "moyenne"
	elif score >= 40.0:
		force = "faible"
	if problemes.is_empty():
		recommandations.append("aucun probleme detecte : conservez ce secret dans un gestionnaire dedie")
	return {"ok": true, "score": int(round(score)), "force": force, "entropie_bits": snappedf(entropie, 0.1), "problemes": problemes, "recommandations": recommandations, "resultat": "score " + str(int(round(score))) + "/100 (" + force + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var f1: Dictionary = run({"secret": "Azerty1234"})
	if not bool(f1.get("ok", false)) or int(f1.get("score", 100)) >= 60 or (f1.get("problemes", []) as Array).is_empty():
		echecs += 1
		notes.append("Azerty1234 : score trop eleve ou problemes absents")
	var f2: Dictionary = run({"secret": "K7#mQx9!vL2$pRw@"})
	if int(f2.get("score", 0)) < 80 or str(f2.get("force", "")) != "forte":
		echecs += 1
		notes.append("secret fort : score insuffisant")
	var f3: Dictionary = run({"secret": "aaaaaaaaaa"})
	var rep_ok: bool = false
	for p_v in f3.get("problemes", []):
		if str(p_v).contains("repete"):
			rep_ok = true
	if not rep_ok:
		echecs += 1
		notes.append("repetition : motif non detecte")
	var f4: Dictionary = run({"secret": "MonMotDePasse2024"})
	var an_ok: bool = false
	for p4_v in f4.get("problemes", []):
		if str(p4_v).contains("mot courant") or str(p4_v).contains("annee"):
			an_ok = true
	if not an_ok:
		echecs += 1
		notes.append("mot faible ou annee : non detecte")
	var e1: Dictionary = run({})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("secret vide accepte")
	var f5: Dictionary = run({"secret": "abc"})
	if int(f5.get("score", -1)) < 0 or int(f5.get("score", -1)) > 100:
		echecs += 1
		notes.append("score hors intervalle 0-100")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
