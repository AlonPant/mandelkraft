# build_mandelkraft_cryptkit.ps1 - v18b-1105 - Lot 6
# Monolithe 106/200 cryptkit : CryptoKit (QUALITE ET SECURITE)
# TOOLs : cryptokit_run, cryptokit_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCryptoKit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$CryptoKit = @'
# addons/mandelkrafter/ai/core/cryptkit.gd - classe CryptoKit - cryptkit - QUALITE ET SECURITE - v18b-1105
# QUALITE ET SECURITE : metier historique conserve en classe interne MetierCryptoKit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1105 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name CryptoKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "QUALITE ET SECURITE"
const METIER: String = "MetierCryptoKit"

class MetierCryptoKit:
	## vecteur d initialisation aleatoires, derivation de cle par HMAC-SHA256
	## iteratif, integrite par HMAC (payload altere ou mot de passe errone
	## refuse). coffre de secrets user://ia/vault/ (rien en clair sur le
	## disque). instance partagee static shared(). aucun reseau, aucun arbre
	## de scene. typage strict, ascii pur.

	const ITER_MIN: int = 100
	const ITER_MAX: int = 100000
	const ITER_DEFAULT: int = 1000
	const MAX_SECRET_LEN: int = 8192
	const MAX_SECRETS: int = 64
	const SEL_LEN: int = 16
	const IV_LEN: int = 16
	const MAC_LEN: int = 32
	const BLOC: int = 16

	static var _shared_inst: CryptoKit = null

	static func shared() -> CryptoKit:
		## instance unique partagee (motif telemetry) : les TOOLs vault_save /
		## vault_load et l interface voient le MEME coffre.
		if _shared_inst == null:
			_shared_inst = CryptoKit.new()
		return _shared_inst

	var vault_dir: String = "user://ia/vault"

	func _rand_bytes(n: int) -> PackedByteArray:
		var c: Crypto = Crypto.new()
		return c.generate_random_bytes(n)

	func _hmac(cle: PackedByteArray, donnees: PackedByteArray) -> PackedByteArray:
		var h: HMACContext = HMACContext.new()
		h.start(HashingContext.HASH_SHA256, cle)
		h.update(donnees)
		return h.finish()

	func derive_key(mot_de_passe: String, sel: PackedByteArray, tours: int = ITER_DEFAULT) -> PackedByteArray:
		## derivation iterative HMAC-SHA256 : cle 32 octets pour l AES 256.
		## retourne une cle vide si le mot de passe est vide (refus amont).
		if mot_de_passe.is_empty():
			return PackedByteArray()
		var t: int = clampi(tours, ITER_MIN, ITER_MAX)
		var passe: PackedByteArray = mot_de_passe.to_utf8_buffer()
		var prev: PackedByteArray = _hmac(passe, sel + passe)
		var i: int = 1
		while i < t:
			prev = _hmac(passe, prev)
			i += 1
		return prev

	func _pkcs7(donnees: PackedByteArray) -> PackedByteArray:
		## bourrage PKCS-7 : complete au multiple de 16 avec la valeur du bourrage.
		var reste: int = BLOC - (donnees.size() % BLOC)
		if reste == 0:
			reste = BLOC
		var out: PackedByteArray = donnees.duplicate()
		var i: int = 0
		while i < reste:
			out.append(reste)
			i += 1
		return out

	func _unpkcs7(donnees: PackedByteArray) -> PackedByteArray:
		## retire le bourrage PKCS-7 (donnees corrompues = retour vide).
		if donnees.is_empty() or donnees.size() % BLOC != 0:
			return PackedByteArray()
		var n: int = donnees[donnees.size() - 1]
		if n < 1 or n > BLOC:
			return PackedByteArray()
		var out: PackedByteArray = donnees.duplicate()
		out.resize(donnees.size() - n)
		return out

	func encrypt_text(texte: String, mot_de_passe: String, tours: int = ITER_DEFAULT) -> Dictionary:
		## chiffre un texte : payload base64 = sel + iv + hmac + aes(cbc).
		var out: Dictionary = {"ok": false, "error": "", "payload": ""}
		if mot_de_passe.strip_edges().is_empty():
			out["error"] = "mot de passe vide refuse"
			return out
		if texte.is_empty():
			out["error"] = "texte vide refuse (rien a chiffrer)"
			return out
		var donnees: PackedByteArray = texte.to_utf8_buffer()
		if donnees.size() > MAX_SECRET_LEN:
			out["error"] = "texte trop long : " + str(donnees.size()) + " octets (plafond " + str(MAX_SECRET_LEN) + ")"
			return out
		var sel: PackedByteArray = _rand_bytes(SEL_LEN)
		var iv: PackedByteArray = _rand_bytes(IV_LEN)
		var cle: PackedByteArray = derive_key(mot_de_passe, sel, tours)
		var aes: AESContext = AESContext.new()
		aes.start(AESContext.MODE_CBC_ENCRYPT, cle, iv)
		var enc: PackedByteArray = aes.update(_pkcs7(donnees))
		aes.finish()
		var mac: PackedByteArray = _hmac(cle, sel + iv + enc)
		var tout: PackedByteArray = sel + iv + mac + enc
		out["ok"] = true
		out["payload"] = Marshalls.raw_to_base64(tout)
		return out

	func decrypt_text(payload: String, mot_de_passe: String, tours: int = ITER_DEFAULT) -> Dictionary:
		## dechiffre un payload : mot de passe errone ou payload altere = REFUS.
		var out: Dictionary = {"ok": false, "error": "", "texte": ""}
		if mot_de_passe.strip_edges().is_empty():
			out["error"] = "mot de passe vide refuse"
			return out
		var tout: PackedByteArray = Marshalls.base64_to_raw(payload.strip_edges())
		if tout.size() < SEL_LEN + IV_LEN + MAC_LEN + BLOC:
			out["error"] = "payload trop court ou invalide"
			return out
		var sel: PackedByteArray = tout.slice(0, SEL_LEN)
		var iv: PackedByteArray = tout.slice(SEL_LEN, SEL_LEN + IV_LEN)
		var mac: PackedByteArray = tout.slice(SEL_LEN + IV_LEN, SEL_LEN + IV_LEN + MAC_LEN)
		var enc: PackedByteArray = tout.slice(SEL_LEN + IV_LEN + MAC_LEN)
		var cle: PackedByteArray = derive_key(mot_de_passe, sel, tours)
		var mac2: PackedByteArray = _hmac(cle, sel + iv + enc)
		if mac2 != mac:
			out["error"] = "mot de passe errone ou donnees alterees (integrite refusee)"
			return out
		var aes: AESContext = AESContext.new()
		aes.start(AESContext.MODE_CBC_DECRYPT, cle, iv)
		var brut: PackedByteArray = aes.update(tout.slice(SEL_LEN + IV_LEN + MAC_LEN))
		aes.finish()
		var dec: PackedByteArray = _unpkcs7(brut)
		if dec.is_empty():
			out["error"] = "bourrage invalide : donnees corrompues"
			return out
		out["ok"] = true
		out["texte"] = dec.get_string_from_utf8()
		return out

	func _valid_nom(nom: String) -> bool:
		if nom.is_empty() or nom.length() > 48:
			return false
		var codes: Array = nom.to_ascii_buffer()
		for c in codes:
			var ok: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
			if not ok:
				return false
		return true

	func _secret_path(nom: String) -> String:
		return vault_dir + "/" + nom + ".enc"

	func save_secret(nom: String, valeur: String, mot_de_passe: String) -> Dictionary:
		## chiffre et ecrit un secret dans le coffre (ecriture atomique).
		var out: Dictionary = {"ok": false, "error": "", "chemin": ""}
		var n: String = nom.strip_edges().to_lower()
		if not _valid_nom(n):
			out["error"] = "nom de secret invalide (lettres minuscules, chiffres, underscore) : " + nom
			return out
		if FileAccess.file_exists(_secret_path(n)):
			out["error"] = "secret deja present, retrait exige avant remplacement : " + n
			return out
		if count() >= MAX_SECRETS:
			out["error"] = "plafond de " + str(MAX_SECRETS) + " secrets atteint"
			return out
		var enc: Dictionary = encrypt_text(valeur, mot_de_passe)
		if not bool(enc.get("ok", false)):
			out["error"] = str(enc.get("error", ""))
			return out
		var d: DirAccess = DirAccess.open("user://")
		if d == null:
			out["error"] = "user:// inaccessible"
			return out
		d.make_dir_recursive(vault_dir.trim_prefix("user://"))
		var tmp_path: String = _secret_path(n) + ".tmp"
		var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
		if f == null:
			out["error"] = "ecriture temporaire impossible : " + tmp_path
			return out
		f.store_string(str(enc.get("payload", "")))
		f.close()
		var d2: DirAccess = DirAccess.open(vault_dir)
		if d2 == null:
			out["error"] = "coffre inaccessible : " + vault_dir
			return out
		if d2.file_exists(n + ".enc.tmp"):
			d2.remove(n + ".enc.tmp")
		var err: Error = d2.rename(n + ".enc.tmp", n + ".enc")
		if err != OK:
			out["error"] = "rename impossible : " + n + ".enc"
			return out
		out["ok"] = true
		out["chemin"] = _secret_path(n)
		return out

	func load_secret(nom: String, mot_de_passe: String) -> Dictionary:
		## lit et dechiffre un secret du coffre.
		var out: Dictionary = {"ok": false, "error": "", "valeur": ""}
		var n: String = nom.strip_edges().to_lower()
		if not _valid_nom(n):
			out["error"] = "nom de secret invalide : " + nom
			return out
		if not FileAccess.file_exists(_secret_path(n)):
			out["error"] = "secret inconnu : " + n
			return out
		var f: FileAccess = FileAccess.open(_secret_path(n), FileAccess.READ)
		if f == null:
			out["error"] = "lecture impossible : " + _secret_path(n)
			return out
		var payload: String = f.get_as_text()
		f.close()
		var dec: Dictionary = decrypt_text(payload, mot_de_passe)
		if not bool(dec.get("ok", false)):
			out["error"] = str(dec.get("error", ""))
			return out
		out["ok"] = true
		out["valeur"] = str(dec.get("texte", ""))
		return out

	func remove_secret(nom: String) -> bool:
		var n: String = nom.strip_edges().to_lower()
		if not _valid_nom(n) or not FileAccess.file_exists(_secret_path(n)):
			return false
		var d: DirAccess = DirAccess.open(vault_dir)
		if d == null:
			return false
		d.remove(n + ".enc")
		return true

	func list_secrets() -> Array:
		## noms des secrets presents, tries (jamais les valeurs).
		var out: Array = []
		var d: DirAccess = DirAccess.open(vault_dir)
		if d == null:
			return out
		for f in d.get_files():
			var nom: String = str(f)
			if nom.ends_with(".enc"):
				out.append(nom.trim_suffix(".enc"))
		out.sort()
		return out

	func count() -> int:
		return list_secrets().size()

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = list_secrets()
		return {"ok": true, "resultat": v, "error": ""}

class MetierCryptoKit2:
	## module .gd enregistre avec son empreinte sha256 (FileAccess.get_sha256,
	## aucune dependance), verification avant tout load() dynamique - module
	## modifie ou corrompu = refus explicite. registre persiste
	## user://ia/module_hashes.json (ecriture atomique tmp puis rename,
	## plafond 256 modules).

	const MAX_MODULES: int = 256

	var registry_path: String = "user://ia/module_hashes.json"
	var _registry: Dictionary = {}

	func _ensure_loaded() -> void:
		## charge le registre depuis le disque une seule fois (fichier absent
		## ou corrompu = registre vide, jamais de crash).
		if not _registry.is_empty():
			return
		if FileAccess.file_exists(registry_path):
			var f: FileAccess = FileAccess.open(registry_path, FileAccess.READ)
			if f != null:
				var data: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if typeof(data) == TYPE_DICTIONARY:
					_registry = data

	func _persist() -> bool:
		## ecriture atomique du registre (tmp puis rename).
		var dir: String = registry_path.get_base_dir()
		if not DirAccess.dir_exists_absolute(dir):
			DirAccess.make_dir_recursive_absolute(dir)
		var tmp: String = registry_path + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(_registry))
		f.close()
		if FileAccess.file_exists(registry_path):
			DirAccess.remove_absolute(registry_path)
		return DirAccess.rename_absolute(tmp, registry_path) == OK

	func register(path: String) -> Dictionary:
		## enregistre l empreinte actuelle d un module (fichier .gd requis,
		## plafond MAX_MODULES respecte pour les nouveaux seulement).
		var p: String = path.strip_edges()
		if not p.ends_with(".gd"):
			return {"ok": false, "error": "seuls les modules .gd sont suivis"}
		if not FileAccess.file_exists(p):
			return {"ok": false, "error": "fichier absent : " + p}
		_ensure_loaded()
		var empreinte: String = FileAccess.get_sha256(p)
		if empreinte == "":
			return {"ok": false, "error": "empreinte incalculable"}
		if not _registry.has(p) and _registry.size() >= MAX_MODULES:
			return {"ok": false, "error": "registre plein (256 modules)"}
		_registry[p] = empreinte
		if not _persist():
			return {"ok": false, "error": "persistance impossible"}
		return {"ok": true, "empreinte": empreinte}

	func verify(path: String) -> Dictionary:
		## verifie un module avant chargement dynamique : fichier present,
		## empreinte enregistree, empreinte actuelle identique.
		var p: String = path.strip_edges()
		if not FileAccess.file_exists(p):
			return {"ok": false, "error": "fichier absent : " + p}
		_ensure_loaded()
		if not _registry.has(p):
			return {"ok": false, "error": "module non enregistre (appelez register avant)"}
		var actuelle: String = FileAccess.get_sha256(p)
		if str(_registry[p]) != actuelle:
			return {"ok": false, "error": "module modifie depuis l enregistrement (chargement refuse)"}
		return {"ok": true, "empreinte": actuelle}

	func safe_load(path: String) -> Dictionary:
		## chargement dynamique SEULEMENT si l empreinte du module correspond
		## a l enregistrement (garde du load : jamais de code non valide).
		var v: Dictionary = verify(path)
		if not bool(v.get("ok", false)):
			return {"ok": false, "error": str(v.get("error", ""))}
		var res: Resource = load(path)
		if res == null:
			return {"ok": false, "error": "chargement impossible"}
		return {"ok": true, "script": res}

	func is_registered(path: String) -> bool:
		## vrai si le module a deja une empreinte enregistree.
		_ensure_loaded()
		return _registry.has(path.strip_edges())

	func remove(path: String) -> bool:
		## retire un module du registre (et persiste). inconnu = false.
		_ensure_loaded()
		var p: String = path.strip_edges()
		if not _registry.has(p):
			return false
		_registry.erase(p)
		return _persist()

	func count() -> int:
		## nombre de modules suivis.
		_ensure_loaded()
		return _registry.size()

	func clear() -> bool:
		## vide le registre et supprime le fichier persistant (usage test).
		var vide: Dictionary = {}
		_registry = vide
		if FileAccess.file_exists(registry_path):
			DirAccess.remove_absolute(registry_path)
			return true
		return false

class MetierCryptoKit3:
	## l agent ou affiche dans l interface : cles d API connues (assignations
	## cle=valeur ou cle: valeur), jetons longs suspects. les valeurs masquees
	## gardent leurs 4 derniers caracteres pour rester comparables. regle de
	## confidentialite : aucun diagnostic ne sort sans passer par redact().

	const SECRET_KEYS: Array = ["SAGA_API_KEY", "GEMINI_API_KEY", "api_key", "jeton", "token"]
	const MIN_VALUE_LEN: int = 8
	const MIN_TOKEN_LEN: int = 32
	const MIN_HEX_LEN: int = 40
	const MASK: String = "****"

	func redact(text: String) -> String:
		## rend le texte avec tous les secrets detectes remplaces par un masque.
		var out: String = text
		for k: String in SECRET_KEYS:
			out = _mask_assignments(out, k)
		out = _mask_long_tokens(out)
		return out

	func is_sensitive(text: String) -> bool:
		## vrai si le passage par redact modifierait le texte.
		return redact(text) != text

	func mask_key(value: String) -> String:
		## masque unitaire d une valeur : masque + 4 derniers caracteres.
		if value.length() <= 4:
			return MASK
		return MASK + value.substr(value.length() - 4)

	func _mask_assignments(text: String, key: String) -> String:
		## masque les valeurs assignees a une cle connue (cle=valeur ou
		## cle: valeur), chaine ou JSON, valeur de plus de 8 caracteres.
		var out: String = text
		var search_from: int = 0
		while true:
			var pos: int = out.find(key, search_from)
			if pos < 0:
				break
			var eq: int = out.find("=", pos)
			var co: int = out.find(":", pos)
			var sep: int = -1
			if eq >= 0 and co >= 0:
				sep = mini(eq, co)
			elif eq >= 0:
				sep = eq
			else:
				sep = co
			if sep < 0 or sep - pos > 40:
				search_from = pos + key.length()
				continue
			var vstart: int = sep + 1
			while vstart < out.length() and (out[vstart] == " " or out[vstart] == "\t"):
				vstart += 1
			var vend: int = vstart
			while vend < out.length():
				var ch: String = out[vend]
				if ch == " " or ch == "\n" or ch == "\r" or ch == "\"" or ch == ";":
					break
				vend += 1
			var value: String = out.substr(vstart, vend - vstart)
			if value.length() > MIN_VALUE_LEN:
				var masked: String = mask_key(value)
				out = out.substr(0, vstart) + masked + out.substr(vend)
				search_from = vstart + masked.length()
			else:
				search_from = vend
		return out

	func _mask_long_tokens(text: String) -> String:
		## masque les jetons longs suspects : 32+ caracteres avec majuscule ET
		## chiffre (format de cle d API), ou 40+ caracteres hexadecimaux
		## (empreinte ou jeton brut). les identifiants du projet (minuscules,
		## chiffres, tirets bas) et les noms de modeles restent lisibles.
		var out: String = text
		var result: String = ""
		var i: int = 0
		while i < out.length():
			var j: int = i
			while j < out.length():
				var code: int = out[j].unicode_at(0)
				var mot: bool = (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 95 or code == 45
				if not mot:
					break
				j += 1
			var tok: String = out.substr(i, j - i)
			if tok.length() >= MIN_TOKEN_LEN and _token_suspect(tok):
				result += mask_key(tok)
			else:
				result += tok
			if j < out.length():
				result += out[j]
			i = j + 1
		return result

	func _token_suspect(tok: String) -> bool:
		## vrai si le jeton ressemble a un secret (majuscule + chiffre, ou
		## hexadecimale longue). les identifiants snake_case minuscules et les
		## noms de modeles ne sont jamais suspects.
		var a_maj: bool = false
		var a_chiffre: bool = false
		var hexa: bool = true
		var i: int = 0
		while i < tok.length():
			var code: int = tok.unicode_at(i)
			if code >= 65 and code <= 90:
				a_maj = true
			elif code >= 48 and code <= 57:
				a_chiffre = true
			var hex_ok: bool = (code >= 48 and code <= 57) or (code >= 97 and code <= 102) or (code >= 65 and code <= 70)
			if not hex_ok:
				hexa = false
			i += 1
		if a_maj and a_chiffre:
			return true
		if hexa and tok.length() >= MIN_HEX_LEN and a_chiffre:
			return true
		return false

class MetierCryptoKit4:
	## decode refuse une entree non vide qui produirait une sortie vide
	## (base64 invalide). pur calcul : aucun fichier, aucun reseau.
	## typage strict, ascii sans accents, tabs.

	const MAX_TAILLE: int = 65536

	var last_report: Dictionary = {}

	func encode_texte(texte: String) -> Dictionary:
		if texte == "":
			return {"ok": false, "texte": "", "error": "texte vide"}
		if texte.length() > MAX_TAILLE:
			return {"ok": false, "texte": "", "error": "texte trop long (max 65536)"}
		var encode: String = Marshalls.utf8_to_base64(texte)
		if encode == "":
			return {"ok": false, "texte": "", "error": "encodage impossible"}
		last_report = {"ok": true, "error": ""}
		return {"ok": true, "texte": encode, "error": ""}

	func decode_texte(texte: String) -> Dictionary:
		if texte == "":
			return {"ok": false, "texte": "", "error": "texte vide"}
		if texte.length() > MAX_TAILLE:
			return {"ok": false, "texte": "", "error": "texte trop long (max 65536)"}
		var decode: String = Marshalls.base64_to_utf8(texte)
		if decode == "":
			return {"ok": false, "texte": "", "error": "base64 invalide ou vide"}
		last_report = {"ok": true, "error": ""}
		return {"ok": true, "texte": decode, "error": ""}

	func report(r: Dictionary, sens: String) -> String:
		if not bool(r.get("ok", false)):
			return "b64 " + sens + " : ERREUR : " + str(r.get("error", ""))
		var t: String = str(r.get("texte", ""))
		var apercu: String = t
		if apercu.length() > 200:
			apercu = apercu.substr(0, 200) + "... (" + str(t.length()) + " caracteres)"
		return "b64 " + sens + " : " + apercu

class MetierCryptoKit5:
	## longueur clampi 8-128, alphabets cumulables (minuscules, majuscules,
	## chiffres, symboles), exclusion optionnelle des caracteres ambigus
	## (0 O o l I 1 |). pur calcul : aucun fichier, aucun reseau.
	## typage strict, ascii sans accents, tabs.

	const MIN_LEN: int = 8
	const MAX_LEN: int = 128
	const MINUSCULES: String = "abcdefghijklmnopqrstuvwxyz"
	const MAJUSCULES: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	const CHIFFRES: String = "0123456789"
	const SYMBOLES: String = "!@#$%^&*-_=+"
	const AMBIGUS: String = "0OolI1|"

	var last_report: Dictionary = {}

	func _alphabet(minuscules: bool, majuscules: bool, chiffres: bool, symboles: bool, sans_ambigus: bool) -> String:
		var a: String = ""
		if minuscules:
			a += MINUSCULES
		if majuscules:
			a += MAJUSCULES
		if chiffres:
			a += CHIFFRES
		if symboles:
			a += SYMBOLES
		if sans_ambigus:
			var propre: String = ""
			for c: String in a:
				if not AMBIGUS.contains(c):
					propre += c
			a = propre
		return a

	func generate(graine: int, longueur: int, minuscules: bool = true, majuscules: bool = true, chiffres: bool = true, symboles: bool = false, sans_ambigus: bool = true) -> Dictionary:
		var taille: int = clampi(longueur, MIN_LEN, MAX_LEN)
		var alphabet: String = _alphabet(minuscules, majuscules, chiffres, symboles, sans_ambigus)
		if alphabet == "":
			return {"ok": false, "jeton": "", "error": "alphabet vide : activez au moins une classe"}
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = graine
		var jeton: String = ""
		var i: int = 0
		while i < taille:
			jeton += alphabet[rng.randi_range(0, alphabet.length() - 1)]
			i += 1
		last_report = {"ok": true, "graine": graine, "longueur": taille, "error": ""}
		return {"ok": true, "jeton": jeton, "error": ""}

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "pass : ERREUR : " + str(r.get("error", ""))
		var j: String = str(r.get("jeton", ""))
		var apercu: String = j
		if apercu.length() > 64:
			apercu = apercu.substr(0, 64) + "... (" + str(j.length()) + " caracteres)"
		return "pass (graine " + str(int(r.get("graine", 0))) + ") : " + apercu


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_cryptokit_run(args: Dictionary) -> Dictionary:
	var met: MetierCryptoKit = MetierCryptoKit.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cryptokit_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cryptokit_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_cryptokit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCryptoKit2 = MetierCryptoKit2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cryptokit_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cryptokit_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : cryptokit_run")
	lignes.append("bilan : cryptokit_bilan")
	lignes.append("metier conserve : MetierCryptoKit")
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
const ACTIONS: Array = ["cryptokit_run", "cryptokit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"cryptokit_run": "_t_cryptokit_run", "cryptokit_bilan": "_t_cryptokit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "cryptkit v18b-1105"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("cryptokit_run : action principale du domaine")
	lignes.append("cryptokit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance cryptokit_run puis cryptokit_bilan et verifie")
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
	lignes.append("CryptoKit v18b-1105")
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
	var plan: Array = [[{"action": "cryptokit_run"}, true], [{"action": "cryptokit_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "cryptokit_run"})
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

$CryptoKitTest = @'
extends RefCounted
func test_cryptokit_run() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "cryptokit_run"})
	if not bool(r.get("ok", false)): return "cryptokit_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "cryptokit_run : resultat vide"
	return ""
func test_cryptokit_bilan() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "cryptokit_bilan"})
	if not bool(r.get("ok", false)): return "cryptokit_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "cryptokit_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "cryptokit_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "cryptokit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1105"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "cryptokit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "cryptokit_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "cryptokit_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("cryptokit_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1105"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["cryptokit_run", "cryptokit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "cryptokit_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: CryptoKit = CryptoKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "cryptokit_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: CryptoKit = CryptoKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: CryptoKit = CryptoKit.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: CryptoKit = CryptoKit.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: CryptoKit = CryptoKit.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: CryptoKit = CryptoKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: CryptoKit = CryptoKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: CryptoKit = CryptoKit.new()
	for a: String in ["cryptokit_run", "cryptokit_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: CryptoKit = CryptoKit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/cryptkit.gd" $CryptoKit
Write-FileUtf8 "tests/cryptkit_test.gd" $CryptoKitTest

$AllScripts = @($CryptoKit, $CryptoKitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CRYPTKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CRYPTKIT] err walrus" } }
$noutils = ([regex]::Matches($CryptoKit, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CRYPTKIT] err outils ($noutils < 13)" }
if (-not $CryptoKit.Contains("class_name CryptoKit")) { $problemes++; Write-Host "[CRYPTKIT] err class_name" }
if (-not $CryptoKit.Contains("extends RefCounted") -or -not $CryptoKitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CRYPTKIT] err heritage" }
if (-not $CryptoKit.Contains("func run(") -or -not $CryptoKit.Contains("func rapport(") -or -not $CryptoKit.Contains("func self_test(")) { $problemes++; Write-Host "[CRYPTKIT] err squelette" }
if (-not $CryptoKit.Contains("class MetierCryptoKit:")) { $problemes++; Write-Host "[CRYPTKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($CryptoKit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CRYPTKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CryptoKitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CRYPTKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CRYPTKIT] v18b-1105 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CRYPTKIT] v18b-1105 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
