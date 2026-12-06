class_name RadixTool
extends RefCounted

## Conversion de bases numeriques 2 a 36 et chiffres romains. Pur calcul,
## aucun acces fichier ni reseau. Les valeurs restent dans les entiers 64 bits.

const CHIFFRES: String = "0123456789abcdefghijklmnopqrstuvwxyz"
const BASE_MIN: int = 2
const BASE_MAX: int = 36
const ROMAIN_MAX: int = 3999

func convert(valeur: String, de: int = 10, vers: int = 16) -> Dictionary:
	if de < BASE_MIN or de > BASE_MAX or vers < BASE_MIN or vers > BASE_MAX:
		return {"ok": false, "resultat": "", "error": "base hors limites (2 a 36)"}
	var s: String = valeur.strip_edges().to_lower()
	if s == "":
		return {"ok": false, "resultat": "", "error": "valeur vide"}
	var negatif: bool = false
	if s.begins_with("-"):
		negatif = true
		s = s.substr(1)
		if s == "":
			return {"ok": false, "resultat": "", "error": "valeur vide"}
	var n: int = 0
	for i: int in range(s.length()):
		var pos: int = CHIFFRES.find(s[i])
		if pos < 0:
			return {"ok": false, "resultat": "", "error": "caractere invalide : " + s[i]}
		if pos >= de:
			return {"ok": false, "resultat": "", "error": "chiffre " + s[i] + " invalide en base " + str(de)}
		n = n * de + pos
	var res: String = _vers_base(n, vers)
	if negatif:
		res = "-" + res
	return {"ok": true, "resultat": res, "error": ""}

func _vers_base(n: int, base: int) -> String:
	if n == 0:
		return "0"
	var hors: String = ""
	var v: int = n
	while v > 0:
		hors = CHIFFRES[v % base] + hors
		v = v / base
	return hors

func romain(n: int) -> Dictionary:
	if n < 1 or n > ROMAIN_MAX:
		return {"ok": false, "resultat": "", "error": "hors limites romaines (1 a 3999)"}
	var milliers: Array = ["", "M", "MM", "MMM"]
	var centaines: Array = ["", "C", "CC", "CCC", "CD", "D", "DC", "DCC", "DCCC", "CM"]
	var dizaines: Array = ["", "X", "XX", "XXX", "XL", "L", "LX", "LXX", "LXXX", "XC"]
	var unites: Array = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"]
	var res: String = str(milliers[n / 1000]) + str(centaines[(n % 1000) / 100]) + str(dizaines[(n % 100) / 10]) + str(unites[n % 10])
	return {"ok": true, "resultat": res, "error": ""}

func depuis_romain(s: String) -> Dictionary:
	var valeurs: Dictionary = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}
	var t: String = s.strip_edges().to_upper()
	if t == "":
		return {"ok": false, "resultat": 0, "error": "valeur vide"}
	var total: int = 0
	for i: int in range(t.length()):
		if not valeurs.has(t[i]):
			return {"ok": false, "resultat": 0, "error": "caractere non romain : " + t[i]}
		var v: int = int(valeurs[t[i]])
		if i + 1 < t.length() and int(valeurs[t[i + 1]]) > v:
			total -= v
		else:
			total += v
	if total < 1 or total > ROMAIN_MAX:
		return {"ok": false, "resultat": 0, "error": "valeur romaine hors limites (1 a 3999)"}
	return {"ok": true, "resultat": total, "error": ""}

func bits(n: int) -> int:
	if n <= 0:
		return 0
	var v: int = n
	var nb: int = 0
	while v > 0:
		v = v / 2
		nb += 1
	return nb

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "radix_convert : erreur (" + str(r.get("error", "")) + ")"
	return "radix_convert : " + str(r.get("resultat", ""))