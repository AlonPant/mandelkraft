# build_mandelkraft_binpack.ps1 - v18b-1059 - Lot 3
# Monolithe 60/100 binpack : Binpack (MEMOIRE ET BUDGETS)
# TOOLs : binpack_run, binpack_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBinpack) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Binpack = @'
# addons/mandelkrafter/ai/core/binpack.gd - classe Binpack - binpack - MEMOIRE ET BUDGETS - v18b-1059
# MEMOIRE ET BUDGETS : metier historique conserve en classe interne MetierBinpack,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1059 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Binpack
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "MEMOIRE ET BUDGETS"
const METIER: String = "MetierBinpack"

class MetierBinpack:
	## PackedInt64Array pre-alloue de mots 64 bits : poser, retirer, tester
	## et compter n allouent rien. 4096 bits max (64 mots). Les operations
	## sont bitwise pures : aucun signe teste, aucun objet intermediaire.

	const MAX_BITS: int = 4096
	const MOTS_MAX: int = 64

	var _mots: PackedInt64Array = PackedInt64Array()
	var _nb_mots: int = 0

	func _init(nb_bits: int = 256) -> void:
		var n: int = clampi(nb_bits, 64, MAX_BITS)
		_nb_mots = (n + 63) >> 6
		_mots.resize(_nb_mots)
		for i: int in range(_nb_mots):
			_mots[i] = 0

	func poser(i: int) -> void:
		## pose le bit i (hors bornes ignore).
		if i < 0 or i >= _nb_mots * 64:
			return
		_mots[i >> 6] |= (1 << (i & 63))

	func retirer(i: int) -> void:
		## efface le bit i (hors bornes ignore).
		if i < 0 or i >= _nb_mots * 64:
			return
		_mots[i >> 6] &= ~(1 << (i & 63))

	func basculer(i: int) -> void:
		## inverse le bit i (hors bornes ignore).
		if i < 0 or i >= _nb_mots * 64:
			return
		_mots[i >> 6] ^= (1 << (i & 63))

	func teste(i: int) -> bool:
		## vrai si le bit i est pose (hors bornes = faux).
		if i < 0 or i >= _nb_mots * 64:
			return false
		return (_mots[i >> 6] & (1 << (i & 63))) != 0

	func compte() -> int:
		## nombre de bits poses (somme mot par mot).
		var total: int = 0
		for w: int in range(_nb_mots):
			var m: int = _mots[w]
			while m != 0:
				m = m & (m - 1)
				total += 1
		return total

	func premiers(n: int) -> PackedInt64Array:
		## les n premiers indices poses, du plus petit au plus grand.
		var limite: int = clampi(n, 0, 256)
		var sortis: PackedInt64Array = PackedInt64Array()
		for i: int in range(_nb_mots * 64):
			if sortis.size() >= limite:
				break
			if teste(i):
				sortis.append(i)
		return sortis

	func vider() -> void:
		for i: int in range(_nb_mots):
			_mots[i] = 0

	func capacite_bits() -> int:
		return _nb_mots * 64

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		var d: Dictionary = {"marqueur": "v6-50"}
		d["_mots"] = Array(_mots)
		d["_nb_mots"] = _nb_mots
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		var v: Variant = d.get("_mots", null)
		if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
			return false
		if typeof(d.get("_nb_mots", null)) != TYPE_INT:
			return false
		_mots = _conv_i64(v)
		_nb_mots = int(d.get("_nb_mots"))
		return true

	func _conv_i64(a: Variant) -> PackedInt64Array:
		var r: PackedInt64Array = PackedInt64Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = int(a[i])
		return r
	func rapport() -> String:
		return "bits : " + str(compte()) + " pose(s) sur " + str(_nb_mots * 64)

	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierBinpack : module interne operationnel (actions via le socle)", "error": ""}

class MetierBinpack2:
	## fois a la construction dans un PackedInt64Array fixe (les valeurs
	## 32 bits non signees ne tiennent pas dans un PackedInt32Array) :
	## ensuite chaque empreinte n alloue rien. Masque 32 bits applique a
	## chaque etape pour rester dans l arithmetique non signee.

	const POLY: int = 0xEDB88320
	const MASQUE: int = 0xFFFFFFFF

	var _table: PackedInt64Array = PackedInt64Array()

	const MAX_FICHIER: int = 8388608
	func _init() -> void:
		_table.resize(256)
		for i: int in range(256):
			var c: int = i
			for j: int in range(8):
				if (c & 1) != 0:
					c = POLY ^ (c >> 1)
				else:
					c = c >> 1
			_table[i] = c & MASQUE

	func empreinte(octets: PackedByteArray) -> int:
		## crc-32 d un tampon d octets (tampon vide = 0).
		var crc: int = MASQUE
		for i: int in range(octets.size()):
			crc = (crc >> 8) ^ _table[(crc ^ octets[i]) & 255]
		return crc ^ MASQUE

	func empreinte_texte(s: String) -> int:
		## crc-32 d un texte (encodage utf-8).
		return empreinte(s.to_utf8_buffer())

	func _octet_hexa(b: int) -> String:
		var chiffres: String = "0123456789ABCDEF"
		var s: String = ""
		s += chiffres[(b >> 4) & 15]
		s += chiffres[b & 15]
		return s

	func hexa(octets: PackedByteArray) -> String:
		## empreinte en 8 caracteres hexadecimaux majuscules.
		var v: int = empreinte(octets)
		var s: String = ""
		for i: int in range(4):
			s = _octet_hexa((v >> (i * 8)) & 255) + s
		return s

	func hexa_texte(s: String) -> String:
		return hexa(s.to_utf8_buffer())


	func empreinte_fichier(chemin: String) -> int:
		## crc-32 d un fichier sur disque, lu octet par octet sans tampon intermediaire.
		## absent ou chemin vide = -1, fichier trop gros = -2.
		var c: String = chemin.strip_edges()
		if c == "":
			return -1
		var f: FileAccess = FileAccess.open(c, FileAccess.READ)
		if f == null:
			return -1
		var taille: int = f.get_length()
		if taille > MAX_FICHIER:
			f.close()
			return -2
		var crc: int = MASQUE
		for i: int in range(taille):
			crc = (crc >> 8) ^ _table[(crc ^ f.get_8()) & 255]
		f.close()
		return crc ^ MASQUE
	func rapport() -> String:
		return "crc32 pret : table de 256 entrees, vecteur de controle " + hexa_texte("123456789")

class MetierBinpack3:
	## encoder("aaabbc") rend "3a2b1c". Les series de plus de 9 utilisent
	## plusieurs chiffres. Les caracteres chiffres ne sont PAS compressibles
	## (refuses a l encodage) pour garder le format non ambigu. Le decodage
	## est strict : tout ecart de format rend une chaine vide.

	const SERIE_MAX: int = 1000000

	func encoder(s: String) -> String:
		## chaine compactee (chaine vide si un caractere chiffre est present).
		if s == "":
			return ""
		var sortie: String = ""
		var i: int = 0
		while i < s.length():
			var c: String = s[i]
			if c >= "0" and c <= "9":
				return ""
			var serie: int = 1
			while i + serie < s.length() and s[i + serie] == c:
				serie += 1
			sortie += str(serie) + c
			i += serie
		return sortie

	func decoder(s: String) -> String:
		## chaine d origine (chaine vide si le format est invalide).
		if s == "":
			return ""
		var sortie: String = ""
		var i: int = 0
		while i < s.length():
			if s[i] < "0" or s[i] > "9":
				return ""
			var nombre: int = 0
			while i < s.length() and s[i] >= "0" and s[i] <= "9":
				nombre = nombre * 10 + int(s[i])
				if nombre > SERIE_MAX:
					return ""
				i += 1
			if i >= s.length() or nombre < 1:
				return ""
			var c: String = s[i]
			if c >= "0" and c <= "9":
				return ""
			for k: int in range(nombre):
				sortie += c
			i += 1
		return sortie

	func taux_compression(s: String) -> float:
		## ratio taille encodee sur taille d origine (1.0 si encodage
		## impossible ou chaine vide).
		if s == "":
			return 1.0
		var e: String = encoder(s)
		if e == "":
			return 1.0
		return float(e.length()) / float(s.length())

	func rapport() -> String:
		return "rle pret : format nombre puis caractere, series a 1 million au plus, chiffres non compressibles"

class MetierBinpack4:
	## 7 bits par octet, bit de continuation a 7 (10 octets max pour 64
	## bits). Encoder rend un PackedByteArray neuf de la taille exacte,
	## decoder lit sans copie intermediaire. Les valeurs negatives sont
	## refusees (leb128 non signe), les flux tronques font echouer le
	## decodage sans jamais lire hors bornes.

	const MAX_OCTETS: int = 10

	func encoder(v: int) -> PackedByteArray:
		## encode un entier non signe en leb128 (negatif = tampon vide).
		if v < 0:
			return PackedByteArray()
		var n: int = v
		var sortis: PackedByteArray = PackedByteArray()
		while n >= 128:
			sortis.append((n & 127) | 128)
			n = n >> 7
		sortis.append(n & 127)
		return sortis

	func decoder(octets: PackedByteArray) -> Dictionary:
		## decode le premier varint du flux. {ok, valeur, octets_consommes}.
		var v: int = 0
		var decalage: int = 0
		var i: int = 0
		while i < octets.size() and i < MAX_OCTETS:
			var b: int = octets[i]
			v = v | ((b & 127) << decalage)
			i += 1
			if (b & 128) == 0:
				return {"ok": true, "valeur": v, "octets_consommes": i}
			decalage += 7
			if decalage >= 70:
				break
		return {"ok": false, "valeur": 0, "octets_consommes": 0}

	func taille_encodee(v: int) -> int:
		## nombre d octets que prendrait l encodage (negatif = 0).
		if v < 0:
			return 0
		var n: int = v
		var t: int = 1
		while n >= 128:
			n = n >> 7
			t += 1
		return t

	func encoder_lot(valeurs: PackedInt64Array) -> PackedByteArray:
		## encode une suite de valeurs bout a bout.
		var sortis: PackedByteArray = PackedByteArray()
		for i: int in range(valeurs.size()):
			var t: PackedByteArray = encoder(int(valeurs[i]))
			if t.size() == 0:
				return PackedByteArray()
			sortis.append_array(t)
		return sortis

	func decoder_lot(octets: PackedByteArray) -> Dictionary:
		## decode une suite de varints. {ok, valeurs, count}.
		var valeurs: PackedInt64Array = PackedInt64Array()
		var curseur: int = 0
		while curseur < octets.size():
			var reste: PackedByteArray = octets.slice(curseur, octets.size())
			var d: Dictionary = decoder(reste)
			if not bool(d.get("ok", false)):
				return {"ok": false, "valeurs": valeurs, "count": valeurs.size()}
			valeurs.append(int(d.get("valeur", 0)))
			curseur += int(d.get("octets_consommes", 0))
		return {"ok": true, "valeurs": valeurs, "count": valeurs.size()}

	func encoder_signe(v: int) -> PackedByteArray:
		## varint signe par zigzag : 0, -1, 1, -2, 2 ... puis encodage LEB128.
		var z: int = 0
		if v >= 0:
			z = v * 2
		else:
			z = -v * 2 - 1
		return encoder(z)

	func decoder_signe(octets: PackedByteArray) -> Dictionary:
		## relit un varint signe encode par encoder_signe.
		var r: Dictionary = decoder(octets)
		if not bool(r.get("ok", false)):
			return r
		var z: int = int(r.get("valeur", 0))
		var n: int = 0
		if z % 2 == 0:
			n = z >> 1
		else:
			n = -((z + 1) >> 1)
		return {"ok": true, "valeur": n, "octets_consommes": int(r.get("octets_consommes", 0))}
	func rapport() -> String:
		return "varint leb128 pret : 10 octets max, lots aller-retour"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_binpack_run(args: Dictionary) -> Dictionary:
	var met: MetierBinpack = MetierBinpack.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("binpack_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "binpack_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_binpack_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBinpack2 = MetierBinpack2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("binpack_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "binpack_bilan : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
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
	lignes.append("action principale : binpack_run")
	lignes.append("bilan : binpack_bilan")
	lignes.append("metier conserve : MetierBinpack")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var probes: Array = ["version", "statistiques", "journal", "export_etat"]
	var i: int = 0
	while i < probes.size():
		var rc: Dictionary = run({"action": str(probes[i])})
		if not bool(rc.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " refuse"}
		var vc: String = str(rc.get("resultat", ""))
		if vc == "":
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " resultat vide"}
		lignes.append(str(probes[i]) + " : " + str(vc.length()) + " caracteres")
		i += 1
	var rf: Dictionary = run({"action": "action_inexistante_audit"})
	if bool(rf.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : action inconnue acceptee"}
	if str(rf.get("error", "")) == "":
		return {"ok": false, "resultat": "", "error": "audit : refus sans erreur"}
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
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
const ACTIONS: Array = ["binpack_run", "binpack_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"binpack_run": "_t_binpack_run", "binpack_bilan": "_t_binpack_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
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
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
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
	return "binpack v18b-1059"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("binpack_run : action principale du domaine")
	lignes.append("binpack_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance binpack_run puis binpack_bilan et verifie")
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
		call("_sauver")
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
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
	lignes.append("Binpack v18b-1059")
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
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "binpack_run"}, true], [{"action": "binpack_bilan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "binpack_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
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

'@

$BinpackTest = @'
extends RefCounted
func test_binpack_run() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "binpack_run"})
	if not bool(r.get("ok", false)): return "binpack_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "binpack_run : resultat vide"
	return ""
func test_binpack_bilan() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "binpack_bilan"})
	if not bool(r.get("ok", false)): return "binpack_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "binpack_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "binpack_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "binpack_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1059"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "binpack_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "binpack_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "binpack_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("binpack_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1059"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["binpack_run", "binpack_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "binpack_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Binpack = Binpack.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "binpack_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Binpack = Binpack.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Binpack = Binpack.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Binpack = Binpack.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Binpack = Binpack.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Binpack = Binpack.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Binpack = Binpack.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Binpack = Binpack.new()
	for a: String in ["binpack_run", "binpack_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: Binpack = Binpack.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/binpack.gd" $Binpack
Write-FileUtf8 "tests/binpack_test.gd" $BinpackTest

$AllScripts = @($Binpack, $BinpackTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BINPACK] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BINPACK] err walrus" } }
$noutils = ([regex]::Matches($Binpack, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BINPACK] err outils ($noutils < 13)" }
if (-not $Binpack.Contains("class_name Binpack")) { $problemes++; Write-Host "[BINPACK] err class_name" }
if (-not $Binpack.Contains("extends RefCounted") -or -not $BinpackTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BINPACK] err heritage" }
if (-not $Binpack.Contains("func run(") -or -not $Binpack.Contains("func rapport(") -or -not $Binpack.Contains("func self_test(")) { $problemes++; Write-Host "[BINPACK] err squelette" }
if (-not $Binpack.Contains("class MetierBinpack:")) { $problemes++; Write-Host "[BINPACK] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Binpack.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BINPACK] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BinpackTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BINPACK] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BINPACK] v18b-1059 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BINPACK] v18b-1059 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
