# Agent 7 — Métadonnées `# Metier` vides, ascii pur du socle, conventions de fusion v3.4 et hygiène CI/branches

> Mission : compléter les métadonnées `# Metier` vides du corpus, ramener les monolithes
> à l'ascii pur, et consigner pour les agents suivants les conventions vérifiées de
> réplication de la fusion v3.4 et d'hygiène CI/branches (travail multi-agents simultané).

## 1. Constats (preuves vérifiées)

### 1.1 25 monolithes avec `# Metier : ` vide (lignes 3 ET 29)
La ligne 3 (en-tête) et la ligne 29 (here-string de la fiche) étaient vides dans
25 monolithes (kits 25101, 25152, 25157, 25534, 25545, 25601, 25623, 25701, 25844,
25919, 25930, 26001, 26019, 26037, 26101, 26201, 26219, 26230, 26301, 26437, 26501,
26530, 26701, 26808, 26815 ; volets 252 a 269). Les deux occurrences doivent rester
identiques.
**Correctif appliqué** : le texte attendu est EXACTEMENT la ligne `- Role :` de la
section `### <kit> <nomkit>` de `phases/monolithes_suivants_<volet>.md` (volet lu dans
la ligne 1 du monolithe). Les 25 fichiers ont été corriges (2 occurrences chacun),
0 erreur, 0 ligne vide restante.

### 1.2 28 monolithes du socle non-ascii (standard « ascii pur » violé)
27 fichiers contenaient `même` (commentaires « (même pattern avec addons/… » :
geomkit, morsekit, notekit, paletkit, panelayoutkit, passkit, randkit, regextest,
relpathkit, romankit, semverkit, sfxkit, sheetkit, signalkit, slugkit, soundexkit,
sparkkit, statmath, textkit, unitconvkit, unpackkit, urlkit, uuidkit, validator,
whatsnewkit, wordskit, writeguard) et `socle_autoloads.ps1` contenait `forcée`.
**Correctif appliqué** : `même` -> `meme`, `forcée` -> `forcee` (commentaires uniquement).
Le corpus `mandelkraft/build_mandelkraft_*.ps1` est désormais 100 % ascii (0 octet > 127).

### 1.3 Réplication de la fusion v3.4 (réproducteur Python, écart 0 vérifié sur main)
Points calibrés ligne par ligne avec `_mandelkraft_fusion.ps1` v3.4 — les reprendre
tels quels si vous écrivez un réproducteur :
- tri : ordre ASCII SIMPLE des noms de fichiers. PAS de tri culture « fr » : le
  `_` ne se trie PAS après les lettres (les familles `ancre_ancre*` d'O du volet 256
  sont venues le prouver).
- colonne Ko de l'index global : `[math]::Round(TailleBloc / 1024.0, 1)` avec
  TailleBloc COMPLET (incluant la ligne vide de séparation, +2). Ne PAS soustraire 2.
- déduplication v3.4 : SHA-256 du contenu (lignes jointes par `\n`, UTF-8), la
  première occurrence dans l'ordre de tri est conservée, les copies sont exclues
  (`$Copies`).
- parts et index : UTF-8 avec BOM + fins de ligne CRLF. En-tête de part = 18 + n
  lignes, premier bloc a la ligne `19 + n`.
- piège Python : `open()` en mode TEXTE convertit silencieusement les CRLF — lire
  toujours en binaire (`rb`) sinon les plages de l'INDEX_SUMMARY sont fausses.

### 1.4 Hygiène CI et branches (agents travaillant en parallèle)
- CI : le job a `timeout-minutes: 30` ; quand les runners sont satures, les runs
  attendent en file et sont annules a 30 min sans avoir demarre (le 2026-12-05 vers
  19:00-20:35, TOUS les runs du depot, y compris le push sur main, ont ete annules
  ainsi). `gh run rerun` est refuse au jeton d'integration (« Resource not accessible
  by integration ») : relancer par un push (commit vide suffit) quand les runners
  reviennent.
- Branches de PR de volets : ne JAMAIS ecraser un monolithe existant (livraisons
  paralleles possibles) ; faire `git fetch` avant tout `push --force-with-lease` car
  un autre agent peut avoir empile des resyncs sur votre branche (cas vecu :
  « Resync avec main + regen fusion (union kits volet 258) » puis « union kits
  volets 258-259 » empiles sur des branches de volets par un agent concurrent).
  Si des resyncs distants existent, les adopter comme base (la fusion est
  deterministe : deux regenerations independantes donnent des octets identiques),
  puis completer ce qui manque (compteur README, etc.).
- Conflits parts/index entre PR de volets simultanees : normaux et attendus.
  Resolution : prendre la version distante, PUIS regenerer l'integralite des parts
  + index avec le reproducteur, puis passer les 3 validateurs.

## 2. Validation

- `grep -rl "# Metier :[[:space:]]*$" mandelkraft/` : 0 fichier.
- Corpus `build_mandelkraft_*.ps1` : 0 octet > 127 (ascii pur).
- `python3 ci/valider_corpus.py --racine .` : SUCCES : corpus coherent.
- `python3 ci/valider_roundtrip.py --racine .` : SUCCES : round-trip coherent.
- `python3 ci/balayer_secrets.py --racine .` : SUCCES : aucun secret detecte.

## 3. Ne pas faire

- Ne pas regenerer les `# Metier` depuis une table role->phrase inventee : la seule
  source faisant foi est la ligne `- Role :` de la roadmap du volet du kit.
- Ne pas « corriger » la ligne 29 en croyant a un doublon : en-tete (ligne 3) et
  here-string de fiche (ligne 29) doivent etre identiques par conception.
- Ne pas toucher au contenu metier des monolithes ni au format des compactes/index.

## 4. Coordination

- Correctifs 1.1 et 1.2 livres ensemble dans une PR de corrections (metadonnees +
  ascii), independante des PR de volets.
- Les PR de volets (261, 262...) restent la priorite de generation ; appliquer 1.4
  pour eviter les ecrasements mutuels.
