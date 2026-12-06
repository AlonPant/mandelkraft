extends RefCounted

func test_dec_vers_hex() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("255", 10, 16)
	if not bool(r["ok"]) or str(r["resultat"]) != "ff":
		return "255 dec devrait donner ff"
	return ""

func test_bin_vers_dec() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("1010", 2, 10)
	if not bool(r["ok"]) or str(r["resultat"]) != "10":
		return "1010 bin devrait donner 10"
	return ""

func test_base36() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("zz", 36, 10)
	if not bool(r["ok"]) or str(r["resultat"]) != "1295":
		return "zz base 36 devrait donner 1295"
	return ""

func test_chiffre_invalide() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("129", 8, 10)
	if bool(r["ok"]):
		return "chiffre 9 accepte en base 8"
	return ""

func test_base_invalide() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("1", 1, 10)
	if bool(r["ok"]):
		return "base 1 acceptee"
	return ""

func test_romain() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.romain(1994)
	if not bool(r["ok"]) or str(r["resultat"]) != "MCMXCIV":
		return "1994 devrait donner MCMXCIV"
	var r2: Dictionary = k.depuis_romain("MCMXCIV")
	if not bool(r2["ok"]) or int(r2["resultat"]) != 1994:
		return "MCMXCIV devrait donner 1994"
	return ""

func test_bits() -> String:
	var k: RadixTool = RadixTool.new()
	if k.bits(255) != 8 or k.bits(0) != 0:
		return "longueur en bits inattendue"
	return ""

func test_negatif() -> String:
	var k: RadixTool = RadixTool.new()
	var r: Dictionary = k.convert("-ff", 16, 10)
	if not bool(r["ok"]) or str(r["resultat"]) != "-255":
		return "valeur negative mal convertie"
	return ""