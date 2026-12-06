class_name OllamaReq
extends RefCounted

## Constructeur de trames HTTP pour le demon local. Le corps JSON est
## ecrit octet par octet dans un PackedByteArray (echappement manuel des
## guillemets, antislashs, retours a la ligne et tabulations), l en-tete
## Content-Length est calculee sur le corps reel. Hote 127.0.0.1 explicite
## (piege v6.4.2 : localhost peut resoudre en IPv6). Aucun appel reseau :
## le transport reste OllamaClient / SagaClient.

const HOTE: String = "127.0.0.1"
const PORT: int = 11434
const MAX_PROMPT: int = 262144

var dernier_corps: PackedByteArray = PackedByteArray()

func _echapper_vers(tampon: PackedByteArray, s: String) -> void:
	## ajoute une chaine JSON echappee (sans guillemets englobants).
	var octets: PackedByteArray = s.to_utf8_buffer()
	for i: int in range(octets.size()):
		var b: int = int(octets[i])
		if b == 34:
			tampon.append(92)
			tampon.append(34)
		elif b == 92:
			tampon.append(92)
			tampon.append(92)
		elif b == 10:
			tampon.append(92)
			tampon.append(110)
		elif b == 9:
			tampon.append(92)
			tampon.append(116)
		elif b == 13:
			tampon.append(92)
			tampon.append(114)
		else:
			tampon.append(b)

func _chaine_entiere(tampon: PackedByteArray, s: String) -> void:
	tampon.append(34)
	_echapper_vers(tampon, s)
	tampon.append(34)

func corps_generate(modele: String, prompt: String, temperature: float, num_predict: int) -> PackedByteArray:
	## corps JSON de /api/generate. prompt vide ou trop long = corps vide.
	var corps: PackedByteArray = PackedByteArray()
	var m: String = modele.strip_edges()
	var p: String = prompt
	if m == "" or p == "" or p.length() > MAX_PROMPT:
		return corps
	corps.append(123)
	_chaine_entiere(corps, "model")
	corps.append(58)
	_chaine_entiere(corps, m)
	corps.append(44)
	_chaine_entiere(corps, "prompt")
	corps.append(58)
	_chaine_entiere(corps, p)
	corps.append(44)
	_chaine_entiere(corps, "stream")
	corps.append(58)
	_echapper_vers(corps, "true")
	corps.append(44)
	_chaine_entiere(corps, "options")
	corps.append(58)
	corps.append(123)
	_chaine_entiere(corps, "temperature")
	corps.append(58)
	_echapper_vers(corps, String.num(clampf(temperature, 0.0, 2.0), 2))
	corps.append(44)
	_chaine_entiere(corps, "num_predict")
	corps.append(58)
	_echapper_vers(corps, str(clampi(num_predict, 1, 8192)))
	corps.append(125)
	corps.append(125)
	return corps

func construire(modele: String, prompt: String, temperature: float = 0.2, num_predict: int = 2048) -> PackedByteArray:
	## trame HTTP complete : ligne de requete, en-tetes, corps. corps
	## invalide = tampon vide.
	var corps: PackedByteArray = corps_generate(modele, prompt, temperature, num_predict)
	if corps.size() == 0:
		return PackedByteArray()
	dernier_corps = corps
	var tete: PackedByteArray = PackedByteArray()
	var ligne: String = "POST /api/generate HTTP/1.1\r\nHost: " + HOTE + ":" + str(PORT) + "\r\nContent-Type: application/json\r\nContent-Length: " + str(corps.size()) + "\r\n\r\n"
	tete.append_array(ligne.to_utf8_buffer())
	tete.append_array(corps)
	return tete

func decouper_ndjson(reponse: String) -> PackedStringArray:
	## decoupe une reponse ndjson en lignes non vides (fins de ligne \n).
	var lignes: PackedStringArray = PackedStringArray()
	for ligne in reponse.split("\n"):
		var l: String = str(ligne).strip_edges()
		if l != "":
			lignes.append(l)
	return lignes

func extraire_champ(ligne: String, champ: String) -> String:
	## extrait la valeur texte d un champ de premier niveau d une ligne
	## ndjson (recherche directe du motif "champ": "valeur" ou numerique).
	var motif: String = "\"" + champ + "\":"
	var i: int = ligne.find(motif)
	if i < 0:
		var motif2: String = "\"" + champ + "\": "
		i = ligne.find(motif2)
		if i < 0:
			return ""
		i += motif2.length()
	else:
		i += motif.length()
	while i < ligne.length() and ligne[i] == " ":
		i += 1
	if i >= ligne.length():
		return ""
	if ligne[i] == "\"":
		var fin: int = ligne.find("\"", i + 1)
		if fin < 0:
			return ""
		return ligne.substr(i + 1, fin - i - 1)
	var j: int = i
	while j < ligne.length() and ligne[j] != "," and ligne[j] != char(125):
		j += 1
	return ligne.substr(i, j - i).strip_edges()

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	var octets: PackedInt64Array = PackedInt64Array()
	for i: int in range(dernier_corps.size()):
		octets.append(int(dernier_corps[i]))
	d["dernier_corps"] = Array(octets)
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("dernier_corps", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
		return false
	dernier_corps = PackedByteArray()
	var conv: PackedInt64Array = _conv_i64(v)
	for i: int in range(conv.size()):
		dernier_corps.append(conv[i] & 0xFF)
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "constructeur requetes : hote " + HOTE + ":" + str(PORT) + ", dernier corps " + str(dernier_corps.size()) + " octet(s)"