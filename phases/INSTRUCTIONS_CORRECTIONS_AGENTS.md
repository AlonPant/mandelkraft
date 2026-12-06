# Instructions de correction du dossier phases (agents IA)

Etat : le dossier `phases/` couvre les volets 1 a 304 (kits 1 a 30400). Ce document fixe le gabarit de
reference, la batterie de verification mecanique et les procedures de correction. Il complete `AGENTS.md`
a la racine (instructions generales du depot) et `panning.md` (feuille de route des phases).

## 1. Le gabarit d un volet (format Createur, volets 72 et suivants)

Chaque volet N existe en deux fichiers `monolithes_suivants_N.md` et `monolithes_suivants_N.txt`,
contenu identique ligne a ligne (le txt sans les marqueurs markdown), fins de ligne CRLF partout.

- Titre md : `# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet N (K0 a K1)` avec
  K0 = (N-1)*100+1 et K1 = N*100.
- Intro : `Volet N : 100 monolithes numerotes de K0 a K1, ... contre les volets 1 a N-1 (volets 1 a N-1), les precints dump et learningkit.`
  (Historique : les volets 72 a 171 portaient la chaine litterale `V-1` a la place du numero reel ;
  cette quirk de gabarit a ete corrigee par un resync global decide par le proprietaire, remplacee
  par `N-1` partout. Ne plus jamais ecrire `V-1` dans un volet.)
- 9 lignes `Regles : ...` puis `Dependances p10 : ... groupes 51 a N-1 ..., ranges de (N-1)*10 a N*10 ...`.
- Bloc `## Createur de familles de themes (prefixe|theme) —` : 10 lignes `prefix|Theme  `
  (deux espaces finales, la derniere ligne sans).
- 10 sections `## Lot L (Theme) —` avec L = (N-1)*10+i, i de 1 a 10. Dans les volets anciens le lot 10
  porte le theme conventionnel `gouvernance bilan des NNN00` : c'est legitime, pas une anomalie.
- 100 blocs `### NUM kitname` avec champs `Role`, `D`, `Sortie`, `Tests`, `Evolution`
  (deux espaces finales sur chaque champ). Le md se termine par `Fin du volet N (K0 a K1).`
  sans saut de ligne final ; le txt se termine par `Fin du volet N (K0 a K1).` suivi de CRLF.

## 2. Regles de nommage et d ancrage (regles canoniques)

- Suffixes en rotation : `sealkit, gatekit, logkit, pickkit, foldkit, markkit, guardkit, ledgerkit,
  drillkit, plankkit`. Le kit j (0 a 9) de la famille f (0 a 9) porte le suffixe d indice (f+j) modulo 10.
  Attention : le dernier kit d une famille finit donc par `plankkit` pour la famille 1 mais par
  `drillkit` pour la famille 10.
- Numerotation : famille f, kit j : numero (N-1)*100 + 10*f + j + 1. Les 100 numeros sont continus.
- Ancres : tous les kits de la famille f du volet N citent en seconde composante de `D` le DERNIER kit
  de la famille f du volet N-1, pris dans l ORDRE DES BLOCS DE KITS (et non dans l ordre du bloc
  Createur, et non par tri alphabetique). Premiere composante de `D` : `learningkit` pour le premier
  kit de la famille, sinon le nom du kit precedent de la meme famille.
- Les noms de kits sont uniques sur tout le corpus (plus de 30 000 noms livres).

## 3. Batterie de verification mecanique (obligatoire avant toute PR)

Verifier a chaque livraison de volet, par script :

1. Structure : 10 familles Createur, 10 lots, 100 blocs de kits, 100 lignes `D` (md et txt).
2. Numerotation continue K0 a K1, lots (N-1)*10 a N*10-1.
3. Prefixe constant a l interieur de chaque famille de kits ; suffixe conforme a la rotation.
4. Ancres par index de famille dans l ordre des blocs de kits du volet precedent (regle du 2.).
5. Unicite des noms de kits contre tous les volets deja livres (phases, et scripts
   `mandelkraft/build_mandelkraft_*.ps1` qui font foi sur les noms historiques).
6. md et txt coherents ligne a ligne (meme sequence de kits, memes `D`).
7. ASCII pur (seul le tiret long U+2014 est tolere), zero octet NUL, CRLF partout,
   md sans saut de ligne final, txt avec.
8. Le premier kit de chaque famille cite `learningkit` en premiere composante de `D`.

Piege historique a ne pas reproduire : apparier les ancres par tri alphabetique des noms cites au lieu
de l index de famille produit un decalage silencieux (bug corrige du generateur, visible sur le volet 277
avant correction). Toujours deriver les ancres de l ordre des familles.

## 4. Cycles alphabetiques

Les prefixes de familles suivent des cycles alphabetiques d environ 10 volets. Cycle 262-271 clos sur
`verger`, prolonge en v-z par les volets 272-277 (derniere famille : zouave), puis nouveau cycle demarre
au volet 278 avec la lettre `a`. Dans un cycle, chaque lettre n utilise qu une fois un prefixe donne :
filtrer tout nouveau prefixe contre l ensemble des prefixes et noms de kits deja livres.

## 5. Anomalies connues et etat des corrections

- Corrige (PR corrections phases) :
  - Volet 127 : le md contenait une copie concatenee du volet 77 (kits 7601 a 7700) apres la fin
    normale du volet. Tronque a `Fin du volet 127 (12601 a 12700).` Le txt etait sain.
  - Volet 174 : le md et le txt etaient une copie du volet 175 (entete `volet 175`). Le volet reel
    (familles bassinoire, batelage, bayadere, beauce, beige, berthe, besogne, bismuth, bistouri, bocal ;
    kits 17301 a 17400 ; themes `Bassinoires de lissage` ... `Bocaux de scellage`) a ete reconstruit et
    verifie kit par kit contre les 100 scripts `mandelkraft/build_mandelkraft_*.ps1` du volet 174, qui
    font foi. Les ancres du volet 175 (bassinoireplankkit, ..., bocaldrillkit) redeviennent valides.
- Corrige (resync complet decide par le proprietaire) :
  - Cluster 80/81/82 : le bloc Createur et les themes de lots du volet 80 ont ete alignes sur les
    noms de kits reels (familles corrida, devinaille, esperance, flamand, gavot, incarnat, jaseur,
    kermesse, lunetier, moulage ; la famille fantome `hocheton` a ete retiree) ; le volet 81 aligne
    sur `nacare, outarde, piment, quointeau, ravelin, sorbeeur, toupiller, usure, vanneron, wavellit`
    (theme invente pour la famille wavellit : `Wavellites de gisement`) ; les ancres du volet 82
    recalees sur l ordre des blocs de kits du volet 81 (`nacareplankkit, outardesealkit, pimentgatekit,
    quointeaulogkit, ravelinpickkit, sorbeeurfoldkit, toupillermarkkit, usureguardkit, vanneronledgerkit,
    wavellitdrillkit`). Les themes des lignes `Role` (50 kits du volet 80, 100 kits du volet 81) ont
    ete corriges A L IDENTIQUE dans les phases (md+txt), les 150 scripts `build_mandelkraft_*.ps1`
    et leurs blocs dans le corpus fusionne ; l index global a ete resynchronise (plages et tailles).
    `ci/valider_corpus.py` et `ci/valider_roundtrip.py` restent verts.
  - Chaine `V-1` : les volets 72 a 171 portaient la chaine litterale `V-1` dans l intro, les regles
    et les dependances (4 occurrences par fichier, 199 fichiers, 995 occurrences). Remplacee par le
    numero reel `N-1` partout ; les volets 172 et suivants portaient deja le numero correct.
  - Marqueurs de conflit git dans 129 monolithes (commit de fusion `57578598a`) : les monolithes
    nouveaux de main (volets 262-263, familles rente a viande) ont ete commits avec des blocs
    `<<<<<<<<` / `========` / `>>>>>>>>` incrustes (marqueurs a 8 caracteres), le cote HEAD citant un
    fichier etranger (`addons/mandelkrafter/ai/kits/echeveau/echeveauledger.gd`). Contenu correct
    restaure depuis le parent main de la fusion (`683f46ec5`), blocs re-injectes dans les parts,
    resumes internes et index global resynchronises. PIEGE A NE PAS REPRODUIRE : lors d une fusion,
    ne jamais committer un fichier qui contient encore un marqueur de conflit ; verifier par
    `grep -l '^<<<<<<<' mandelkraft/` avant tout commit.
  - Garde de verification `if ($DefautsMono.Count -gt 0)` incompatible `Set-StrictMode -Version
    Latest` (132 monolithes) : quand `Verifier-MonoKraft` retourne 0 defaut, `return @()` se deploie
    en `$null` et `.Count` leve `PropertyNotFoundException` (idem sur un defaut unique retourne en
    scalaire). Corrige en `if ($null -ne $DefautsMono -and @($DefautsMono).Count -gt 0)`. PIEGE :
    toute garde `.Count` sur le retour d une fonction doit etre protegee ainsi sous StrictMode.
    Installation complete re-jouee ensuite avec `-Reprendre` jusqu a 0 echec.
- Ancien etat du cluster 80/81/82 (avant resync, conserve pour memoire) : le bloc Createur et les
  themes de lots du volet 80 listaient `hocheton` (famille sans kits) et omettaient `moulage` ; le
  volet 81 etait decale d une famille ; les ancres du volet 82 suivaient l ordre Createur du volet 81
  et non l ordre des kits. Ce decalage etait reproduit a l identique dans les scripts, fiches et parts.

## 6. Procedure de correction type

1. Reproduire l anomalie par script (la batterie du 3. doit echouer sur le volet vise).
2. Chercher la preuve du contenu reel : scripts `mandelkraft/build_mandelkraft_<kit>.ps1` (entete
   `# Mandelkraft - volet N - kit NUM/ - lot L`, ligne `Metier` ou `Fiche` portant theme et famille),
   fiches, corpus fusionne, volets adjacents.
3. Corriger le minimum : un volet corrompu se reconstruit depuis le volet precedent avec le generateur
   du gabarit, jamais a la main ligne a ligne ; une copie parasite se tronque a la fin normale du volet.
4. Re-executer toute la batterie du 3. sur le volet corrige ET ses voisins (N-1, N, N+1) : les ancres
   sont des dependances croisees.
5. Ne jamais toucher aux themes/lots des volets 80 a 82 sans la resynchronisation complete (voir 5.).
6. Livrer sur une branche dediee, PR draft, commits separes par volet ou par lot de volets, en
   rebaseant sur origin/main avant chaque push (plusieurs agents travaillent en parallele sur le depot).

## 7. Coordination multi-agents

- Lire `AGENTS.md` a la racine avant toute intervention sur le depot.
- Avant de corriger un volet, verifier les PR ouvertes (une correction de corpus ou de metadonnees Metier
  peut toucher les memes fichiers) et commenter la PR plutot que de doubler le travail.
- Un rapport d audit joint a la PR (liste des anomalies, preuves, correctifs) evite les corrections
  contradictoires entre agents.
- Toute reference a un kit dans une correction doit citer un nom reellement livre : en cas de doute,
  les scripts de build font foi sur les noms historiques.
