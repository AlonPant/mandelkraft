extends RefCounted
## pass_gen : generation locale de mots de passe (module passkit).
## v2.0 : modes alea, phrase, pin. tout est genere sur place via Crypto,
## rien n est envoye sur le reseau. ascii pur, typage strict.

const MINUSCULES: String = "abcdefghijklmnopqrstuvwxyz"
const MAJUSCULES: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const CHIFFRES: String = "0123456789"
const SYMBOLES: String = "!@#$%&*()-_=+[]{}<>?,.;:"
const AMBIGUS: String = "Il1O0o|'\""
const MOTS: String = "abricot,baleine,cerise,dragon,eclair,faucon,guitare,harpe,iguane,jaguar,koala,lampe,mangue,navire,ocean,panda,quartz,raquette,soleil,tigre,usine,velo,wagon,yak,zebre,ancre,boussole,cactus,dolmen,ecume,fjord,gazelle,horizon,ile,jasmin,kayak,lichen,meteorite,nenuphar,orchidee,prairie,quai,rivage,sable,toundra,vallon,verveine,yucca,zephyr,amande,bambou,citron,dahlia,enclave,fuchsia,glycine,hibiscus,iris,jonquille,kiwi,lilas,magnolia,noyau,olivier,pivoine,quinoa,romarin,sauge,tulipe"

func _force(bits: float) -> String:
	if bits < 45.0:
		return "faible"
	if bits < 60.0:
		return "moyenne"
	if bits < 80.0:
		return "forte"
	return "tres forte"

func run(args: Dictionary) -> Dictionary:
	var mode: String = str(args.get("mode", "alea"))
	var crypto: Crypto = Crypto.new()
	match mode:
		"pin":
			var lp: int = clampi(int(args.get("longueur", 6)), 4, 16)
			var pin: String = ""
			for _i in range(lp):
				pin += CHIFFRES[crypto.generate_random_bytes(1)[0] % 10]
			var bits_p: float = float(lp) * (log(10.0) / log(2.0))
			return {"ok": true, "mot_de_passe": pin, "entropie_bits": snappedf(bits_p, 0.1), "resultat": pin + " (pin " + str(lp) + " chiffres, " + _force(bits_p) + ")"}
		"phrase":
			var n_mots: int = clampi(int(args.get("mots", 4)), 3, 12)
			var separateur: String = str(args.get("separateur", "-"))
			var liste: PackedStringArray = MOTS.split(",")
			var chois: PackedStringArray = PackedStringArray()
			for _i in range(n_mots):
				chois.append(liste[crypto.generate_random_bytes(2).decode_u16(0) % liste.size()])
			var phrase: String = separateur.join(chois)
			var bits_f: float = float(n_mots) * (log(float(liste.size())) / log(2.0))
			return {"ok": true, "mot_de_passe": phrase, "entropie_bits": snappedf(bits_f, 0.1), "resultat": phrase + " (" + str(n_mots) + " mots, " + _force(bits_f) + ")"}
		"alea":
			var longueur: int = clampi(int(args.get("longueur", args.get("n", 16))), 8, 128)
			var avec_maj: bool = str(args.get("maj", "1")) != "0"
			var avec_chiffres: bool = str(args.get("chiffres", "1")) != "0"
			var avec_symboles: bool = str(args.get("symboles", "1")) != "0"
			var sans_ambigus: bool = str(args.get("sans_ambigus", "0")) == "1"
			var classes: Array = [MINUSCULES]
			if avec_maj:
				classes.append(MAJUSCULES)
			if avec_chiffres:
				classes.append(CHIFFRES)
			if avec_symboles:
				classes.append(SYMBOLES)
			var jeux: Array = []
			for j_v in classes:
				var jeu: String = str(j_v)
				if sans_ambigus:
					var filtre: String = ""
					for c in jeu:
						if not AMBIGUS.contains(c):
							filtre += c
					jeu = filtre
				if jeu == "":
					return {"ok": false, "error": "jeu de caracteres vide apres filtrage"}
				jeux.append(jeu)
			var tous: String = ""
			for j2_v in jeux:
				tous += str(j2_v)
			var mot: String = ""
			for j3_v in jeux:
				var jeu_k: String = str(j3_v)
				mot += jeu_k[crypto.generate_random_bytes(1)[0] % jeu_k.length()]
			while mot.length() < longueur:
				mot += tous[crypto.generate_random_bytes(1)[0] % tous.length()]
			var lettres: PackedStringArray = PackedStringArray()
			for c2 in mot:
				lettres.append(c2)
			for i in range(lettres.size() - 1, 0, -1):
				var j4: int = crypto.generate_random_bytes(2).decode_u16(0) % (i + 1)
				var tmp: String = lettres[i]
				lettres[i] = lettres[j4]
				lettres[j4] = tmp
			var final: String = "".join(lettres)
			var bits_a: float = float(longueur) * (log(float(tous.length())) / log(2.0))
			return {"ok": true, "mot_de_passe": final, "entropie_bits": snappedf(bits_a, 0.1), "resultat": final + " (" + str(longueur) + " caracteres, " + _force(bits_a) + ")"}
		_:
			return {"ok": false, "error": "mode inconnu : " + mode + " (alea, phrase, pin)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var a1: Dictionary = run({"longueur": 24})
	if str(a1.get("mot_de_passe", "")).length() != 24:
		echecs += 1
		notes.append("alea : longueur non respectee")
	var p1: Dictionary = run({"mode": "pin", "longueur": 8})
	var pin: String = str(p1.get("mot_de_passe", ""))
	if pin.length() != 8:
		echecs += 1
		notes.append("pin : longueur non respectee")
	for ch in pin:
		if not CHIFFRES.contains(ch):
			echecs += 1
			notes.append("pin : caractere non chiffre")
			break
	var ph1: Dictionary = run({"mode": "phrase", "mots": 5})
	if str(ph1.get("mot_de_passe", "")).split("-").size() != 5:
		echecs += 1
		notes.append("phrase : mauvais nombre de mots")
	var s1: Dictionary = run({"longueur": 32, "sans_ambigus": "1"})
	var mot_s: String = str(s1.get("mot_de_passe", ""))
	for c_s in mot_s:
		if AMBIGUS.contains(c_s):
			echecs += 1
			notes.append("sans_ambigus : caractere ambigu present")
			break
	if float(a1.get("entropie_bits", 0.0)) <= 0.0 or str(a1.get("resultat", "")) == "":
		echecs += 1
		notes.append("entropie ou resultat manquant")
	var mauvais: Dictionary = run({"mode": "inconnu"})
	if bool(mauvais.get("ok", true)):
		echecs += 1
		notes.append("mode inconnu accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
