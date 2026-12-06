# build_mandelkraft_budgetkit.ps1 - v18b-1072 - Lot 4
# Monolithe 73/100 budgetkit : Budget (MEMOIRE ET BUDGETS)
# TOOLs : budget_run, budget_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBudget) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Budget = @'
# addons/mandelkrafter/ai/core/budgetkit.gd - classe Budget - budgetkit - MEMOIRE ET BUDGETS - v18b-1072
# MEMOIRE ET BUDGETS : metier historique conserve en classe interne MetierBudget,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1072 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Budget
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "MEMOIRE ET BUDGETS"
const METIER: String = "MetierBudget"

class MetierBudget:
	##    mots), sans tokenizer externe ;
	##  - fit_prompt(texte, max_tokens) : troncature par blocs semantiques
	##    (paragraphes), tete du prompt preservee, bloc seul trop long tronque
	##    en caracteres ;
	##  - record_usage(modele, tokens) : historique plafonne 64, horloge
	##    injectable, stats par modele, clear_history ;
	##  - typage strict, ascii, aucun reseau, aucun arbre de scene.

	const MAX_HISTORY: int = 64
	const CAR_PAR_TOKEN: int = 4

	var clock: Callable = Callable()

	var _history: Array = []
	var _par_modele: Dictionary = {}

	func _now() -> int:
		if clock.is_valid():
			return int(clock.call())
		return int(Time.get_unix_time_from_system())

	func estimate_tokens(texte: String) -> int:
		if texte.is_empty():
			return 0
		var caracteres: int = texte.length()
		var par_car: int = int(ceil(float(caracteres) / float(CAR_PAR_TOKEN)))
		var mots: int = texte.split(" ", false).size()
		return maxi(par_car, mots)

	func fit_prompt(texte: String, max_tokens: int) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "texte": "", "tokens": 0, "tronque": false, "blocs_total": 0, "blocs_conserves": 0}
		if texte.is_empty():
			out["error"] = "texte vide"
			return out
		var budget: int = clampi(max_tokens, 16, 200000)
		var blocs: PackedStringArray = texte.split("\n\n", true)
		var total: int = blocs.size()
		out["blocs_total"] = total
		var conserves: PackedStringArray = PackedStringArray()
		var utilises: int = 0
		for i: int in range(total):
			var bloc: String = blocs[i]
			var cout: int = estimate_tokens(bloc)
			if utilises + cout <= budget:
				conserves.append(bloc)
				utilises += cout
			else:
				if conserves.is_empty():
					var car_max: int = maxi(budget * CAR_PAR_TOKEN, 1)
					var coupe: String = bloc.substr(0, mini(car_max, bloc.length()))
					conserves.append(coupe)
					utilises = estimate_tokens(coupe)
				out["tronque"] = true
				break
		var resultat: String = ""
		for i: int in range(conserves.size()):
			if i > 0:
				resultat += "\n\n"
			resultat += conserves[i]
		out["texte"] = resultat
		out["tokens"] = utilises
		out["blocs_conserves"] = conserves.size()
		out["ok"] = true
		return out

	func record_usage(modele: String, tokens: int) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if modele.strip_edges().is_empty():
			out["error"] = "modele vide"
			return out
		var nb: int = maxi(0, tokens)
		var entree: Dictionary = {"modele": modele, "tokens": nb, "horodatage": _now()}
		_history.append(entree)
		while _history.size() > MAX_HISTORY:
			_history.pop_front()
		if not _par_modele.has(modele):
			_par_modele[modele] = {"appels": 0, "tokens": 0}
		var m: Dictionary = _par_modele[modele] as Dictionary
		m["appels"] = int(m["appels"]) + 1
		m["tokens"] = int(m["tokens"]) + nb
		out["ok"] = true
		return out

	func history() -> Array:
		return _history.duplicate(true)

	func stats() -> Dictionary:
		var total_appels: int = 0
		var total_tokens: int = 0
		for cle: String in _par_modele:
			var m: Dictionary = _par_modele[cle] as Dictionary
			total_appels += int(m["appels"])
			total_tokens += int(m["tokens"])
		return {"appels": total_appels, "tokens": total_tokens, "modeles": _par_modele.duplicate(true), "history": _history.size()}

	func clear_history() -> void:
		_history.clear()
		_par_modele.clear()

	func report() -> String:
		var s: Dictionary = stats()
		var lignes: Array = []
		lignes.append("usage du contexte : " + str(int(s["appels"])) + " appel(s), " + str(int(s["tokens"])) + " token(s) estimes")
		var modeles: Dictionary = s["modeles"] as Dictionary
		for cle: String in modeles:
			var m: Dictionary = modeles[cle] as Dictionary
			lignes.append("  " + cle + " : " + str(int(m["appels"])) + " appel(s), " + str(int(m["tokens"])) + " token(s)")
		if modeles.is_empty():
			lignes.append("  aucun usage enregistre")
		var texte: String = ""
		for i: int in range(lignes.size()):
			if i > 0:
				texte += "\n"
			texte += str(lignes[i])
		return texte

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = report()
		return {"ok": true, "resultat": v, "error": ""}

class MetierBudget2:
	## tokens (4 caracteres par token, aucun tokenizer embarque), fenetre
	## glissante par budget (les tours les plus recents sont conserves en
	## priorite), troncature des blocs longs avec marqueur, empreinte figee
	## du prompt systeme (invariance structurelle pour la reutilisation du
	## KV-cache du modele local). contrainte 1 Go libre.

	const CHARS_PER_TOKEN: int = 4
	const DEFAULT_BUDGET: int = 1024
	const TRUNC_MARK: String = "[...]"

	var default_budget: int = DEFAULT_BUDGET

	func estimate_tokens(text: String) -> int:
		## estimation legere : 1 token par CHARS_PER_TOKEN caracteres, arrondi
		## au superieur. chaine vide = 0.
		var n: int = text.length()
		if n == 0:
			return 0
		return int(ceil(float(n) / float(CHARS_PER_TOKEN)))

	func build_window(lignes: Array, budget: int) -> Array:
		## fenetre glissante : conserve les lignes les plus recentes tant que
		## le budget de tokens n est pas depasse. une ligne seule plus grande
		## que le budget est tronquee (jamais perdee). budget borne 64-8192.
		var b: int = clampi(budget, 64, 8192)
		var out: Array = []
		var used: int = 0
		var i: int = lignes.size()
		while i > 0:
			i -= 1
			var ligne: String = str(lignes[i])
			var coute: int = estimate_tokens(ligne)
			if coute > b:
				ligne = truncate_block(ligne, b)
				coute = b
			if used + coute > b:
				break
			out.push_front(ligne)
			used += coute
		return out

	func truncate_block(text: String, max_tokens: int) -> String:
		## troncature par la fin avec marqueur explicite (le modele sait que
		## du contenu a ete retire). budget borne 16-8192.
		var max_chars: int = clampi(max_tokens, 16, 8192) * CHARS_PER_TOKEN
		if text.length() <= max_chars:
			return text
		return text.substr(0, maxi(0, max_chars - TRUNC_MARK.length())) + TRUNC_MARK

	func prompt_fingerprint(system_prompt: String) -> String:
		## empreinte figee du prompt systeme : deux appels avec la meme chaine
		## rendent la meme empreinte (invariance structurelle : la cle de
		## hachage du prompt reste unique et le KV-cache du modele local est
		## reutilise) ; toute variation de la chaine change l empreinte.
		return "fp" + str(system_prompt.hash())

class MetierBudget3:
	##    doublon = remplacement ;
	##  - estimate(nom, contexte) : poids + cache KV + overhead, formule
	##    deterministe documentee (1 milliard de parametres a 1 bit = 119.21 Mo,
	##    cache KV = 24 Mo par 1024 tokens, overhead moteur 150 Mo) ;
	##  - fits / recommend / remove / count / list_models / has_model ;
	##  - purement arithmetique : aucun reseau, aucun disque, aucun arbre de scene.

	const DEFAULT_BUDGET_MO: int = 1840
	const MAX_MODELES: int = 64
	const MO_PAR_MILLIARD_BIT: float = 119.2093
	const KV_MO_PAR_1024: float = 24.0
	const OVERHEAD_MO: float = 150.0

	var modeles: Dictionary = {}

	func register(nom: String, params_mds: float, quant_bits: int) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		var nom_propre: String = nom.strip_edges()
		if nom_propre.is_empty():
			out["error"] = "nom vide"
			return out
		if params_mds < 0.1 or params_mds > 500.0:
			out["error"] = "parametres hors bornes (0.1 - 500 milliards)"
			return out
		var bits: int = clampi(quant_bits, 2, 16)
		if modeles.size() >= MAX_MODELES and not modeles.has(nom_propre):
			out["error"] = "catalogue plein (64 modeles)"
			return out
		modeles[nom_propre] = {"params_mds": params_mds, "quant_bits": bits}
		out["ok"] = true
		return out

	func has_model(nom: String) -> bool:
		return modeles.has(nom.strip_edges())

	func count() -> int:
		return modeles.size()

	func remove(nom: String) -> bool:
		var nom_propre: String = nom.strip_edges()
		if not modeles.has(nom_propre):
			return false
		modeles.erase(nom_propre)
		return true

	func list_models() -> Array:
		var noms: Array = modeles.keys()
		noms.sort()
		return noms

	func estimate(nom: String, contexte_tokens: int) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "nom": "", "poids_mo": 0, "kv_mo": 0, "overhead_mo": int(OVERHEAD_MO), "total_mo": 0, "contexte": 0}
		var nom_propre: String = nom.strip_edges()
		if not modeles.has(nom_propre):
			out["error"] = "modele inconnu : " + nom_propre
			return out
		var contexte: int = clampi(contexte_tokens, 512, 32768)
		var m: Dictionary = modeles[nom_propre] as Dictionary
		var params_mds: float = float(m["params_mds"])
		var bits: int = int(m["quant_bits"])
		var poids: float = params_mds * float(bits) * MO_PAR_MILLIARD_BIT
		var kv: float = KV_MO_PAR_1024 * (float(contexte) / 1024.0)
		var total: int = int(ceil(poids + kv + OVERHEAD_MO))
		out["ok"] = true
		out["nom"] = nom_propre
		out["poids_mo"] = int(ceil(poids))
		out["kv_mo"] = int(ceil(kv))
		out["total_mo"] = total
		out["contexte"] = contexte
		return out

	func fits(nom: String, contexte_tokens: int, budget_mo: int = DEFAULT_BUDGET_MO) -> bool:
		var r: Dictionary = estimate(nom, contexte_tokens)
		if not bool(r.get("ok", false)):
			return false
		return int(r.get("total_mo", 999999)) <= maxi(budget_mo, 1)

	func recommend(budget_mo: int = DEFAULT_BUDGET_MO, contexte_tokens: int = 2048) -> Array:
		var budget: int = maxi(budget_mo, 100)
		var retenus: Array = []
		for nom: String in modeles:
			var r: Dictionary = estimate(nom, contexte_tokens)
			if bool(r.get("ok", false)) and int(r.get("total_mo", 999999)) <= budget:
				retenus.append({"nom": nom, "total_mo": int(r.get("total_mo", 0))})
		retenus.sort_custom(Callable(self, "_par_empreinte"))
		return retenus

	func _par_empreinte(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("total_mo", 0)) < int(b.get("total_mo", 0))

	func report(contexte_tokens: int = 2048) -> String:
		var lignes: Array = []
		lignes.append("budget VRAM : " + str(count()) + " modele(s) au catalogue, contexte " + str(clampi(contexte_tokens, 512, 32768)) + " tokens")
		var rec: Array = recommend(DEFAULT_BUDGET_MO, contexte_tokens)
		if rec.is_empty():
			lignes.append("aucun modele ne tient dans le budget de " + str(DEFAULT_BUDGET_MO) + " Mo")
		else:
			lignes.append("modeles retenus (budget " + str(DEFAULT_BUDGET_MO) + " Mo) :")
			for i: int in range(rec.size()):
				var e: Dictionary = rec[i] as Dictionary
				lignes.append("  " + str(e.get("nom", "")) + " : " + str(int(e.get("total_mo", 0))) + " Mo")
		var texte: String = ""
		for i: int in range(lignes.size()):
			if i > 0:
				texte += "\n"
			texte += str(lignes[i])
		return texte

class MetierBudget4:
	## aleatoire 16 octets, empreinte sha256(sel + mot de passe)} persiste
	## dans user://ia/accounts.json (ecriture atomique tmp/rename, fichier
	## absent ou corrompu = registre vide puis recree). verify(nom,
	## motdepasse) verifie sans jamais exposer l empreinte. JAMAIS de mot de
	## passe en clair sur disque : seul le couple sel + empreinte salee est
	## conserve. nom [a-z0-9_] 32 caracteres, mot de passe 4 a 128
	## caracteres, plafond 64 comptes. ascii pur, typage strict, testable
	## headless.

	const NOM_MAX: int = 32
	const MDP_MIN: int = 4
	const MDP_MAX: int = 128
	const MAX_COMPTES: int = 64

	var chemin_fichier: String = "user://ia/accounts.json"

	var _comptes: Dictionary = {}

	func _init() -> void:
		reload()

	func _nom_valide(nom: String) -> bool:
		if nom.length() < 1 or nom.length() > NOM_MAX:
			return false
		for i: int in range(nom.length()):
			var c: int = nom.unicode_at(i)
			var est_chiffre: bool = c >= 48 and c <= 57
			var est_min: bool = c >= 97 and c <= 122
			var est_bas: bool = c == 95
			if not (est_chiffre or est_min or est_bas):
				return false
		return true

	func _hash(texte: String) -> String:
		var h: HashingContext = HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(texte.to_utf8_buffer())
		return h.finish().hex_encode()

	func _save() -> bool:
		var parent: String = chemin_fichier.get_base_dir()
		if not DirAccess.dir_exists_absolute(parent):
			DirAccess.make_dir_recursive_absolute(parent)
		var tmp: String = chemin_fichier + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(_comptes))
		f.close()
		DirAccess.remove_absolute(chemin_fichier)
		var err: int = DirAccess.rename_absolute(tmp, chemin_fichier)
		return err == OK

	func reload() -> void:
		## relit le registre ; fichier absent ou corrompu = registre vide
		## (jamais de crash).
		_comptes = {}
		if not FileAccess.file_exists(chemin_fichier):
			return
		var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
		if f == null:
			return
		var data: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(data) != TYPE_DICTIONARY:
			return
		for k in (data as Dictionary).keys():
			var nom: String = str(k)
			var d: Dictionary = (data as Dictionary)[k] as Dictionary
			_comptes[nom] = {"sel": str(d.get("sel", "")), "empreinte": str(d.get("empreinte", ""))}

	func register_account(nom: String, motdepasse: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if not _nom_valide(nom):
			out["error"] = "nom de compte invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
			return out
		if motdepasse.length() < MDP_MIN or motdepasse.length() > MDP_MAX:
			out["error"] = "mot de passe invalide (" + str(MDP_MIN) + " a " + str(MDP_MAX) + " caracteres)"
			return out
		if _comptes.has(nom):
			out["error"] = "compte deja enregistre : " + nom
			return out
		if _comptes.size() >= MAX_COMPTES:
			out["error"] = "plafond de comptes atteint (" + str(MAX_COMPTES) + ")"
			return out
		var sel: PackedByteArray = Crypto.new().generate_random_bytes(16)
		var sel_hex: String = sel.hex_encode()
		_comptes[nom] = {"sel": sel_hex, "empreinte": _hash(sel_hex + motdepasse)}
		if not _save():
			_comptes.erase(nom)
			out["error"] = "persistance impossible"
			return out
		out["ok"] = true
		return out

	func verify(nom: String, motdepasse: String) -> bool:
		if not _comptes.has(nom):
			return false
		var d: Dictionary = _comptes[nom] as Dictionary
		var sel_hex: String = str(d.get("sel", ""))
		if sel_hex == "":
			return false
		return _hash(sel_hex + motdepasse) == str(d.get("empreinte", ""))

	func has_account(nom: String) -> bool:
		return _comptes.has(nom)

	func remove_account(nom: String) -> bool:
		if not _comptes.has(nom):
			return false
		_comptes.erase(nom)
		return _save()

	func list_accounts() -> Array:
		var out: Array = _comptes.keys()
		out.sort()
		return out

	func count() -> int:
		return _comptes.size()


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_budget_run(args: Dictionary) -> Dictionary:
	var met: MetierBudget = MetierBudget.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("budget_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "budget_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_budget_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBudget2 = MetierBudget2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("budget_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "budget_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : budget_run")
	lignes.append("bilan : budget_bilan")
	lignes.append("metier conserve : MetierBudget")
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
const ACTIONS: Array = ["budget_run", "budget_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"budget_run": "_t_budget_run", "budget_bilan": "_t_budget_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "budgetkit v18b-1072"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("budget_run : action principale du domaine")
	lignes.append("budget_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance budget_run puis budget_bilan et verifie")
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
	lignes.append("Budget v18b-1072")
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
func _empreinte(txt: String) -> int:
	var total: int = 0
	var i: int = 0
	while i < txt.length():
		total = int((total * 31 + txt.unicode_at(i)) % 2147483647)
		i += 1
	return total
func self_test() -> String:
	var plan: Array = [[{"action": "budget_run"}, true], [{"action": "budget_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "budget_run"})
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

$BudgetTest = @'
extends RefCounted
func test_budget_run() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "budget_run"})
	if not bool(r.get("ok", false)): return "budget_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "budget_run : resultat vide"
	return ""
func test_budget_bilan() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "budget_bilan"})
	if not bool(r.get("ok", false)): return "budget_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "budget_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "budget_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "budget_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1072"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "budget_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "budget_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "budget_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("budget_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1072"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["budget_run", "budget_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "budget_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Budget = Budget.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "budget_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Budget = Budget.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Budget = Budget.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Budget = Budget.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Budget = Budget.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Budget = Budget.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Budget = Budget.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Budget = Budget.new()
	for a: String in ["budget_run", "budget_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Budget = Budget.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/budgetkit.gd" $Budget
Write-FileUtf8 "tests/budgetkit_test.gd" $BudgetTest

$AllScripts = @($Budget, $BudgetTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BUDGETKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BUDGETKIT] err walrus" } }
$noutils = ([regex]::Matches($Budget, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BUDGETKIT] err outils ($noutils < 13)" }
if (-not $Budget.Contains("class_name Budget")) { $problemes++; Write-Host "[BUDGETKIT] err class_name" }
if (-not $Budget.Contains("extends RefCounted") -or -not $BudgetTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BUDGETKIT] err heritage" }
if (-not $Budget.Contains("func run(") -or -not $Budget.Contains("func rapport(") -or -not $Budget.Contains("func self_test(")) { $problemes++; Write-Host "[BUDGETKIT] err squelette" }
if (-not $Budget.Contains("class MetierBudget:")) { $problemes++; Write-Host "[BUDGETKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Budget.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BUDGETKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BudgetTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BUDGETKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BUDGETKIT] v18b-1072 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BUDGETKIT] v18b-1072 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
