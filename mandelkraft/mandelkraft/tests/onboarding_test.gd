extends RefCounted

func _ob() -> OnboardOnboarding:
	var o: OnboardOnboarding = OnboardOnboarding.new()
	o.chemin = "user://tmp_onboard_test.json"
	o.faites = {}
	return o

func test_etape_inconnue() -> String:
	var o: OnboardOnboarding = _ob()
	if o.cocher("voler", true).get("ok", false):
		return "etape inconnue cochable"
	return ""

func test_cocher() -> String:
	var o: OnboardOnboarding = _ob()
	if not o.cocher("lancer ollama", true).get("ok", false):
		return "cochage refuse"
	if o.progression() != int(100 / OnboardOnboarding.ETAPES.size()):
		return "progression erronee"
	return ""

func test_decocher() -> String:
	var o: OnboardOnboarding = _ob()
	o.cocher("lancer ollama", true)
	o.cocher("lancer ollama", false)
	if o.progression() != 0:
		return "decochage sans effet"
	return ""

func test_prochaine() -> String:
	var o: OnboardOnboarding = _ob()
	if o.prochaine() != "lancer ollama":
		return "premiere etape erronee"
	o.cocher("lancer ollama", true)
	if o.prochaine() != "choisir un modele":
		return "deuxieme etape erronee"
	return ""

func test_prochaine_vide() -> String:
	var o: OnboardOnboarding = _ob()
	for etape: String in OnboardOnboarding.ETAPES:
		o.cocher(etape, true)
	if o.prochaine() != "":
		return "parcours jamais termine"
	return ""

func test_conseil() -> String:
	var o: OnboardOnboarding = _ob()
	if o.conseil("lancer ollama").find("ollama") < 0:
		return "conseil absent"
	if o.conseil("inconnue") != "":
		return "conseil inconnu non vide"
	return ""

func test_reinitialiser() -> String:
	var o: OnboardOnboarding = _ob()
	o.cocher("lancer ollama", true)
	o.reinitialiser()
	if o.progression() != 0:
		return "remise a zero incomplete"
	return ""

func test_rapport() -> String:
	var o: OnboardOnboarding = _ob()
	if o.rapport().find("0 %") < 0:
		return "rapport errone"
	return ""
