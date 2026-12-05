class_name HexTool
extends RefCounted
## HexTool : conversions hexadecimales et dump lisible.
## texte_vers_hex(texte) : utf8 -> chaine hexadecimale (Marshalls.raw_utf8).
## hex_vers_texte(hex) : inverse (valide avant conversion). est_hex(hex)
## verifie le format (paires, caracteres 0-9a-fA-F, plafond 131072).
## dump_hex(texte, largeur 16) : lignes offset + octets + colonne ascii,
## plafond 4096 octets. pur calcul : aucun fichier, aucun reseau.
## typage strict, ascii, tabs, aucun walrus.

const MAX_HEX: int = 131072
const MAX_DUMP: int = 4096

func est_hex(hex: String) -> bool:
	var h: String = hex.strip_edges().to_lower().replace(" ", "")
	if h.is_empty() or h.length() % 2 != 0 or h.length() > MAX_HEX:
		return false
	for c: String in h:
		if "0123456789abcdef".find(c) == -1:
			return false
	return true

func texte_vers_hex(texte: String) -> Dictionary:
	if texte == "":
		return {"ok": false, "hex": "", "error": "texte vide"}
	return {"ok": true, "hex": texte.to_utf8_buffer().hex_encode(), "error": ""}

func hex_vers_texte(hex: String) -> Dictionary:
	if not est_hex(hex):
		return {"ok": false, "texte": "", "error": "hex invalide (paires 0-9a-f attendues)"}
	var h: String = hex.strip_edges().to_lower().replace(" ", "")
	var octets: PackedByteArray = PackedByteArray()
	var i: int = 0
	while i < h.length():
		octets.append(("0x" + h.substr(i, 2)).hex_to_int())
		i += 2
	return {"ok": true, "texte": octets.get_string_from_utf8(), "error": ""}

func dump_hex(texte: String, largeur: int = 16) -> Dictionary:
	var octets: PackedByteArray = texte.to_utf8_buffer()
	if octets.size() > MAX_DUMP:
		return {"ok": false, "dump": "", "error": "texte trop long (plafond 4096 octets)"}
	var l: int = clampi(largeur, 4, 64)
	var lignes: PackedStringArray = PackedStringArray()
	var offset: int = 0
	while offset < octets.size():
		var partie: PackedByteArray = octets.slice(offset, offset + l)
		var hexpart: String = ""
		var ascpart: String = ""
		for o: int in partie:
			hexpart += "%02x " % o
			if o >= 32 and o <= 126:
				ascpart += String.chr(o)
			else:
				ascpart += "."
		lignes.append("%08x  %s %s" % [offset, hexpart.strip_edges().rpad(l * 3 - 1), ascpart])
		offset += l
	return {"ok": true, "dump": "\n".join(lignes), "error": ""}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "hex : ERREUR : " + str(r.get("error", ""))
	if r.has("dump"):
		return "hex :\n" + str(r.get("dump"))
	if r.has("texte"):
		return "hex : texte : " + str(r.get("texte"))
	return "hex : " + str(r.get("hex"))
