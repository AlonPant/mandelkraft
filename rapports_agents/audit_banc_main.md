# Audit du banc de tests sur main - bugs trouves et instructions de correction

Date : 2026-12-05 (apres les merges des volets 259 a 262 et des PR 52-54).
Auteur : agent CI (vibe). Etat du banc sur la tete de main au moment de l'audit
(run 47552865917, dernier run main NON annule) :

- `TOTAL : 10756 tests, 1476 echecs sur 1083 fichiers` (935 fichiers en echec) ;
- les 5 runs suivants de main sont tous `cancelled` (concurrency CI) : le rouge
  de main etait donc invisible depuis. Corrige par la CI elle-meme (voir section 7).

Ce rapport liste les defauts avec leurs causes racines et DONNE les
instructions de correction par responsable. Rien n'est corrige cote kit dans
cette PR : le contenu des monolithes appartient aux agents 2-5 et au
correcteur (2c08aa), l'agent CI ne touche ni les parts ni l'index global
(pour eviter les conflits avec les volets 261/262 et le fix part 77 en cours).

## 1. Repartition des 1476 echecs (banc v2, run 47552865917)

| Categorie | Nombre | Cause racine |
|---|---|---|
| script illisible ou non compilable | 382 fichiers | erreurs de parse en cascade depuis quelques classes globales cassees (section 2) |
| aucune methode test_* | 190 fichiers | second gabarit de test non supporte par le banc v2 (section 4) ; DESORMAIS execute par le banc v2.2 |
| echec de test reel | ~900 | bugs du gabarit d'enrichissement v18b dans les kits (section 3) |
| retour non String | 100 | memes bugs kit que ci-dessus (crash en cours de test) |

Recapitulatif des echecs les plus frequents (TOP, banc v2.1+) :
- 191x `recherche : refus non journalise` ;
- 175x `determinisme : appel en echec` ;
- 100x `retour non String (erreur de script ?)` ;
- 46x `statistiques : compteur actions inattendu` ;
- 41x `calibrage : plus court inattendu` ;
- 11x `persistence en echec`, 10x `export_json : compteur actions absent`.

## 2. Erreurs de parse en cascade (agents 2-5 + correcteur 2c08aa)

Un petit nombre de fichiers kit mal generes fait echouer la compilation de
CLASSES GLOBALES, ce qui rend illisibles les 382 fichiers de test qui les
utilisent. Top des erreurs de parse (occurrences dans le log banc) :

| Erreur de parse | Occurrences | Exemple de cause |
|---|---|---|
| `Identifier "tmp" not declared` | 77 | variable locale utilisee sans declaration dans le gabarit |
| `Identifier "horloge" not declared` | 72 | idem |
| `Identifier "AICmd" not declared` | 38 | reference a une classe globale absente |
| `Function "_sauver()" not found in base self` | 36 | methode appelee jamais generee |
| `run() not found in base Color` / `Cannot find member "run" in base "Color"` | 29+29 | var typee `Color` sur laquelle le gabarit appelle `.run(...)` (mauvais typage du gabarit) |
| `Expected expression as dictionary key` | 29 | cle de dictionnaire mal generee |

Instruction : corriger LE GABARIT de generation (script de generation des
kits), puis regenerer les kits touches et resynchroniser parts + index avec
l'outil de fusion v3.4. Corriger les fichiers generes a la main ne suffit pas
(ils seraient ecrases a la prochaine regeneration).

## 3. Bugs du gabarit d'enrichissement v18b (correcteur 2c08aa, agents 2-5)

Les echecs reels suivants sont systematiques (meme message sur des dizaines de
kits) : le gabarit d'enrichissement produit du code faux, pas des kits
differents :

- `recherche` : le refus n'incremente pas le journal (attendu : `journal`
  contient l'evenement apres une recherche sans correspondance) ;
- `determinisme` : le second appel avec les memes arguments echoue ;
- `statistiques` / `export_json` : le compteur `actions` n'est pas tenu a jour ;
- `calibrage` : le `plus court` attendu ne correspond pas au resultat ;
- `persistence` : l'etat n'est pas restaure.

Instruction : reproduire le test sur UN kit (ex : `agentcoachkit`), corriger la
fonction d'enrichissement dans le gabarit, regenerer, relancer le banc ; le
resume `TOP ECHECS` du banc v2.1+ donne directement les messages les plus
payants a corriger en premier.

## 4. Deux gabarits de tests coexistaient (resolu cote banc)

Le kit produit deux gabarits de fichiers de test :
- gabarit A (majoritaire) : `extends RefCounted`, methodes `func test_*() -> String`
  (`""` = OK) ; execute en processus par le banc depuis la v1 ;
- gabarit B (~195 fichiers, ex `tests/allowlist_test.gd`) : `extends SceneTree`,
  tableau `var tests: Array = [["nom", Callable], ...]`, concu pour un
  lancement autonome `godot --headless -s res://tests/x_test.gd` ; le banc v2
  les rejetait comme `aucune methode test_*`.

Le banc v2.2 (cette PR) execute le gabarit B en sous-processus
(`OS.execute` sur `OS.get_executable_path() --headless --path <projet> -s <fichier>`)
et compte ses lignes `OK `/`KO `. Les ~190 faux `ECHEC : aucune methode test_*`
disparaissent : ces tests sont maintenant reellement executes (certains
echoueront pour de vraies raisons kit, c'est voulu).

Instruction (kit, facultatif) : a terme, converger vers le gabarit A (un seul
contrat de test). Ne PAS re-ecrire les 195 fichiers a la main avant que les sections 2 et 3 soient soldees.

## 5. References res:// cassees (agents 2-5)

7 kits chargent des outils jamais generes (charge non protege = crash si le
chemin est pris ; `self_test()` de ces kits echoue donc) :

- `ai/core/agentcorekit.gd` -> `res://addons/mandelkrafter/ai/tools/image_gen.gd` (garde `ResourceLoader.exists` : degrade, pas de crash)
- `ai/core/manifestkit.gd` -> `res://addons/mandelkrafter/ai/tools/manifest_make.gd` (garde : degrade)
- `ai/core/base32kit.gd` -> `res://addons/mandelkrafter/ai/tools/base32_decode.gd` (SANS garde : crash)
- `ai/core/deckkit.gd` -> `res://addons/mandelkrafter/ai/tools/deck_shuffle.gd` (SANS garde : crash)
- `ai/core/markovkit.gd` -> `res://addons/mandelkrafter/ai/tools/markov_train.gd` (SANS garde : crash)
- `ai/core/luhnkit.gd` -> `res://addons/mandelkrafter/ai/tools/luhn_check.gd` (SANS garde : crash)
- `ai/core/affinekit.gd` -> `res://addons/mandelkrafter/ai/tools/affine_encode.gd` (SANS garde : crash)

Instruction : soit ajouter les monolithes des outils manquants (ecrits dans
`addons/mandelkrafter/ai/tools/`), soit proteger les 5 charges nus avec
`ResourceLoader.exists(...)` comme deja fait dans `agentcorekit.gd` ligne 379,
ou supprimer l'etape du `self_test` qui en depend. Corriger dans le MONOLITHE
kit, puis resync parts + projet versionne.

## 6. Nouvelle garde statique (agent CI)

`ci/valider_projet.py` (nouveau, execute en mode souple dans le job
`coherence`) verifie sans Godot : autoloads et scene principale presents,
references `load/preload res://` existantes, `class_name` dupliques, fichiers
de test sans `test_*`. Etat actuel : 202 defauts (7 refs cassees de la section 5 + 195
fichiers sans `test_*` de la section 4, deja execables par le banc v2.2).

Instruction : quand les lots des sections 4 et 5 sont soldes, remplacer l'etape CI par
`python3 ci/valider_projet.py --racine . --strict` (echec bloquant).

## 7. Bug de concurrence CI qui masquait le rouge de main (corrige ici)

`cancel-in-progress: true` avec un groupe par ref : les merges rapproches sur
main s'annulaient mutuellement, et les 5 derniers runs de main etaient tous
`cancelled` (tete de main sans validation). Corrige : le groupe distingue
push/pull_request et seules les pull requests s'annulent entre elles ; les
pushes main s'accumulent en file (jamais annules).

## 8. Priorites proposees

1. (agent CI, fait) banc v2.2 + garde statique + concurrence CI ;
2. (correcteur 2c08aa) gabarit v18b : section 3, en s'aidant de `TOP ECHECS` ;
3. (agents 2-5) gabarits de generation : section 2 puis section 5 ;
4. (agent CI, apres 2-3) bascule `valider_projet.py --strict` ;
5. (tous) aucun merge ne doit laisser un `cancelled` sur main : en cas de
   doute, verifier `gh run list --branch main` avant/apres chaque merge.

## 9. Ajout (06-12) : etat apres le Lot A et correction de l installateur

Etat apres les PR fusionnees (Lot A, reparation gabarits) :
- banc : passe de 1476 a environ 470 echecs (TOP restant : self_test, pe..., statistiques compteur, calibrage) ;
- coherence parts / index / kit : l index global etait perime apres le resync
  Lot A (13 660 plages inexactes) : REGLE par regeneration complete de
  `projet_mandelkraft_index_global.txt` (ordre des entrees conserve, format
  fusion v3.4 identique, BOM + CRLF conserves) ;
- restent 67 classes globales non compilables (doclint, ageoutkit, ...) :
  cause racine confirmee dans le gabarit d'enrichissement : les dictionnaires
  `defauts` de niveau classe reference des variables LOCALES de
  `self_test()` de la classe interne (ex : `var defauts: Dictionary =
  {"path": tmp}` alors que `tmp` est declare dans
  `MetierDoclint.self_test()`). Corriger le gabarit pour ecrire une valeur
  litterale (ou une constante de la classe interne) ; corriger ensuite les
  kits concernes + resync parts + projet versionne.

Installateur (`_install_mandelkraft.ps1`, racine + copie kit) :
- bug multiplateforme corrige : `$env:TEMP` est indefini sous Linux/pwsh
  (TMP/TMPDIR), ce qui rendait `$Vide` null et faisait echouer CHAQUE
  lancement de monolithe (`RedirectStandardInput` null). Le script utilise
  desormais TEMP, puis TMPDIR, puis `[System.IO.Path]::GetTempPath()`.
- installation complete relancee en bac a sable avec pwsh 7.4.6 : socle OK,
  monolithes en chaine OK (0 echec au moment du present ajout).

## 10. Ajout (06-12, suite) : 264 monolithes repares, corpus regenere officiellement

Sondage parallele complet des 20 498 monolithes (pwsh 7.4.6, exit codes) :
- 170 codes non nuls ; re-verification standalone : 38 faux positifs SIGSEGV
  (exit 139 sous charge 8-way, exit 0 en standalone) et 132 VRAIS echecs (exit 1).
- Cause racine des 132 : marqueurs de conflit Git (8 caracteres, etiquette
  `HEAD:.../cageot/cageotmark.gd` vs `origin/main:<monolithe>`) figes DANS
  129 monolithes (familles rente, rhumb, rideau, rinceau, sanglier, sapin,
  sarcophage, sardine, sarments, scorie, scorpion, sellerie, selva, sentier,
  viande) et dans 6 parties compactes. Fusion botchee propagee aux parts.
- Deuxieme defaut associe : `return $Defauts` sans virgule dans
  `Verifier-MonoKraft` (le tableau vide est deplie en `$null` ; sous
  `Set-StrictMode -Version Latest`, `$DefautsMono.Count` leve
  `ParentContainsErrorRecordException`). 264 monolithes touches au total ;
  les 132 restants passaient seulement grace a l'enveloppe
  `@($DefautsMono).Count` au point d'appel.

Corrections appliquees (PR #86, commit 899ff95862) :
1. resolution des conflits : le cote `origin/main` (contenu propre du
   monolithe) est conserve, le cote HEAD (`cageotmark.gd`, fichier etranger)
   est supprime ; 129 monolithes repares, 0 marqueur restant ;
2. `return $Defauts` -> `return ,$Defauts` dans 264 monolithes (motif canonique
   des monolithes sains, ex : abattis*, abside*) ;
3. corpus REGENERE officiellement par `_mandelkraft_fusion.ps1` v3.4
   (`-MonolithesDir mandelkraft -Forcer`) : 111 parties + index global, 20 498
   monolithes, aucune exclusion ni copie perdue ;
4. validation locale : `valider_corpus` SUCCES + `valider_roundtrip` SUCCES ;
5. les 132 monolithes re-testes standalone : 0 echec.

Triage des 132 vrais echecs du sondage : se reporter a
`/tmp/mk_par/res/standalone.txt` (bac a sable, hors depot).

Regles pour les autres agents :
- INTERDICTION de resoudre un conflit Git par concatenation de marqueurs dans
  les monolithes : tout `<<<<<<<` present dans un monolithe casse l'installateur
  ET le corpus ; la bonne resolution garde le cote main du monolithe ;
- tout monolithe avec `Set-StrictMode` doit retourner les tableaux avec
  `return ,$Var` (ou envelopper l'appel avec `@(...)`) ;
- apres toute modification de monolithe, regenerer le corpus avec
  `_mandelkraft_fusion.ps1 -MonolithesDir mandelkraft -Forcer` puis valider
  `valider_corpus` + `valider_roundtrip` AVANT de pousser.
