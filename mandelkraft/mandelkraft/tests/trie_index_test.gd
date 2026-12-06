extends RefCounted

func _c() -> TrieIndex:
	var t: TrieIndex = TrieIndex.new()
	return t

func test_ajouter_et_doublon() -> String:
	var t: TrieIndex = _c()
	if not t.ajouter("chat"):
		return "chat devrait etre ajoute"
	if t.ajouter("chat"):
		return "chat ne devrait pas etre ajoute deux fois"
	if t.ajouter("chien"):
		return "chien devrait etre ajoute"
	if t.compter() != 2:
		return "le trie devrait contenir 2 mots"
	return ""

func test_mot_vide_refuse() -> String:
	var t: TrieIndex = _c()
	if t.ajouter(""):
		return "un mot vide devrait etre refuse"
	if t.ajouter("   "):
		return "un mot de blancs devrait etre refuse"
	return ""

func test_contient() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	if not t.contient("chat"):
		return "chat devrait etre trouve"
	if t.contient("cha"):
		return "cha ne devrait pas etre un mot complet"
	if t.contient("chats"):
		return "chats ne devrait pas etre trouve"
	return ""

func test_prefixe() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	if not t.a_prefixe("cha"):
		return "cha devrait etre un prefixe"
	if not t.a_prefixe("chat"):
		return "chat devrait etre son propre prefixe"
	if t.a_prefixe("chats"):
		return "chats ne devrait pas etre un prefixe"
	return ""

func test_supprimer() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	t.ajouter("chien")
	if not t.supprimer("chat"):
		return "chat devrait etre supprime"
	if t.contient("chat"):
		return "chat ne devrait plus etre trouve"
	if not t.contient("chien"):
		return "chien devrait rester"
	if t.supprimer("chat"):
		return "supprimer un mot absent devrait echouer"
	return ""

func test_mots_tries() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chien")
	t.ajouter("chat")
	t.ajouter("cheval")
	var m: Array = t.mots()
	if m.size() != 3:
		return "la liste devrait contenir 3 mots"
	if str(m[0]) != "chat" or str(m[1]) != "cheval" or str(m[2]) != "chien":
		return "la liste devrait etre triee : chat, cheval, chien"
	return ""

func test_plus_long_prefixe() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	t.ajouter("chaton")
	if t.plus_long_prefixe("chatons") != "chaton":
		return "le plus long prefixe de chatons devrait etre chaton"
	if t.plus_long_prefixe("chat") != "chat":
		return "le plus long prefixe de chat devrait etre chat"
	if t.plus_long_prefixe("chien") != "":
		return "chien ne partage aucun mot du trie"
	return ""

func test_vide() -> String:
	var t: TrieIndex = _c()
	if t.compter() != 0:
		return "un trie neuf devrait etre vide"
	if t.contient("chat"):
		return "un trie neuf ne devrait rien contenir"
	if t.mots().size() != 0:
		return "un trie neuf ne devrait rendre aucun mot"
	return ""

func test_rapport() -> String:
	var t: TrieIndex = _c()
	t.ajouter("chat")
	if str(t.rapport()).find("1 mot") < 0:
		return "le rapport devrait annoncer 1 mot"
	return ""