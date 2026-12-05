# AGENTS.md : instructions pour les agents IA travaillant sur mandelkraft

Ce fichier fixe les regles obligatoires pour toute contribution humaine ou IA.
Objectif : un depot propre, coherent, sans bug, ou chaque modification reste
synchronisee avec le corpus et passe la CI du premier coup.

## Le projet en 30 secondes

- `mandelkraft/` contient les **monolithes** `build_mandelkraft_*.ps1` : un script
  auto-suffisant par kit (20 410 monolithes, 111 parts). C'est la **source de verite**.
- `projet_mandelkraft_part_1.txt` a `part_111.txt` sont la **fusion v3.4** des
  monolithes (blocs `[START/nom.ps1]` ... `[nom.ps1/END]`, limite 3.8 Mo, aucun bloc
  coupe). `projet_mandelkraft_index_global.txt` indexe chaque bloc (partie, plages, taille).
- `mandelkraft/mandelkraft/` est le projet Godot 4.7 installe (resultat de l'extracteur).
- Outils racine : `_install_mandelkraft.ps1` (installation), `_mandelkraft_extractor.ps1`
  (parts -> kit), `_mandelkraft_fusion.ps1` (monolithes -> parts), `_valider_mandelkraft.ps1`
  (harnais 8 controles), `_corriger_mandelkraft.ps1`, `_renamer_mandelkraft.ps1`.

## Regles d'or (non negociables)

1. **Source de verite = monolithes.** Toute modification d'un
   `build_mandelkraft_*.ps1` doit etre rejouee dans le bloc equivalent de sa part.
   Utilise `_mandelkraft_fusion.ps1` pour un resync global, ou un remplacement
   cible ligne a ligne pour un point precis. Ne modifie jamais une part sans son
   monolithe (l'inverse non plus).
2. **ASCII strict.** Scripts PowerShell, GDScript, index et parts : aucun caractere
   non ASCII (pas d'accents, pas de guillemets typographiques, pas d'espaces
   insecables). Le validateur ASCII de la CI refuse le reste.
3. **Compatibilite PowerShell 5.1.** Les operateurs `??` et `??=` (walrus), les
   ternaires et les chaines interpolees `$"..."` sont interdits dans les scripts
   livres. Cible : `powershell.exe` 5.1 ET `pwsh` 7.
4. **Godot 4.7 fige.** `config/features=PackedStringArray("4.7", "GL Compatibility")`
   ne doit jamais etre change vers une autre version. GDScript : tabulations,
   typage des variables, `class_name` unique par fichier.
5. **Standard r3 pour tout nouveau monolithe** : 25 tests automatiques, dictionnaire
   `ACTIONS`/`METHODS`, fonctions `run()`, `self_test()`, `rapport()`, `aide()`,
   `version()`, plafonds explicites, aucune exception silencieuse.
6. **Aucun fichier vide**, aucun fichier ` - Copie`, aucun secret en clair
   (`ci/balayer_secrets.py` bloque la CI). Les jetons passent uniquement par des
   variables d'environnement (voir `outils/gestion_comptes_ia.ps1`).
7. **Pas d'edit a la main des fichiers generes** : parts, index, `.godot/`,
   rapports de validation. Regenere-les via les outils.

## Valider avant de pousser (obligatoire)

```bash
python3 ci/valider_corpus.py --racine .      # comptages parts / index / monolithes
python3 ci/valider_roundtrip.py --racine .   # contenu blocs == kit installe
python3 ci/balayer_secrets.py --racine .     # aucun secret
```

Hors CI, avec PowerShell : `_valider_mandelkraft.ps1 -KitDir mandelkraft` (harnais
complet, import Godot inclus). La CI rejoue tout ca plus le banc Godot headless
(`ci/banc_tests.gd`) et la syntaxe pwsh des outils.

## Depot en object-format SHA-256 : attention au checkout

Le depot Git est en `object-format=sha256`. **`actions/checkout` (v4/v6) echoue**
(`couldn't find remote ref`, `mismatched algorithms`). Utilise toujours le modele
deja en place dans `.github/workflows/ci.yml` :

```yaml
env:
  JETON: ${{ github.token }}
  REF: ${{ github.event.pull_request.head.ref || github.ref }}
run: |
  BRANCHE="${REF#refs/heads/}"
  git clone --depth 1 --branch "$BRANCHE" "https://x-access-token:$JETON@github.com/$GITHUB_REPOSITORY.git" .
```

En local, si `git fetch` renvoie une erreur d'algorithme :
`git init --object-format=sha256` puis recloner.

## Etiquette PR et coordination multi-agents

Plusieurs agents travaillent en parallele sur ce depot. Avant de commencer :

1. `gh pr list --state open` : liste des PR en vol. **Ne modifie pas un fichier
   porte par une PR ouverte d'un autre agent** (sinon : conflit garantit).
   Si le fichier doit changer, coordonne-toi : mets a jour TA PR autour du sujet.
2. Une PR = un sujet. Titre et commits en francais, imperatif present.
3. Mets a jour ta PR **en place** (push sur sa branche). Jamais de PR de
   remplacement, jamais de suppression de branche d'une PR ouverte.
4. La CI a `concurrency: cancel-in-progress` : evite les rafales de push, un
   push annule le run precedent de la meme branche.
5. Apres fusion d'une PR etrangere : `git fetch origin && git merge origin/main`
   dans ta branche avant de continuer.
6. Les branches totalement fusionnees dans `main` peuvent etre supprimees
   (verifier `git merge-base --is-ancestor` avant).

## Corriger un bug : procedure type

1. Reproduire (validateurs, harnais, CI, ou banc Godot headless).
2. Corriger le monolithe (ou l'outil racine) : pas le fichier genere.
3. Resynchroniser la part (fusion v3.4 ou remplacement cible ligne a ligne).
4. Relancer les 3 validateurs Python + le harnais si le kit est installe.
5. Une PR concentree, avec dans la description : symptome, cause, correctif,
   commandes de verification passees.

## Ressources

- `MISSION_FINALE.md` : tableau de bord permanent des missions (M1 a M6),
  definition de "finalise", suivi des agents et canal de communication.
- `README.md` : architecture, installation, utilisation.
- `rapports_agents/` : rapports d'audit initiaux (Agent 1 a 6) et `apprentissage.md`.
- `SECURITY.md` : politique de signalement (contact **prive**, jamais en PR publique).
