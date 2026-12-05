# Instructions de correction du dossier phases (agents IA)

Etat : le dossier `phases/` couvre les volets 1 a 304 (kits 1 a 30400). Ce document fixe le gabarit de
reference, la batterie de verification mecanique et les procedures de correction. Il complete `AGENTS.md`
a la racine (instructions generales du depot) et `panning.md` (feuille de route des phases).

## 1. Le gabarit d un volet (format Createur, volets 72 et suivants)

Chaque volet N existe en deux fichiers `monolithes_suivants_N.md` et `monolithes_suivants_N.txt`,
contenu identique ligne a ligne (le txt sans les marqueurs markdown), fins de ligne CRLF partout.

- Titre md : `# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet N (K0 a K1)` avec
  K0 = (N-1)*100+1 et K1 = N*100.
- Intro : `Volet N : 100 monolithes numerotes de K0 a K1, ... contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.`
  La chaine `V-1` est une convention historique du gabarit presente dans tous les volets : ne pas la
  remplacer (une correction isolee casserait la coherence avec le corpus fusionne).
- 9 lignes `Regles : ...` puis `Dependances p10 : ... groupes 51 a V-1 ..., ranges de (N-1)*10 a N*10 ...`.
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
- Anomalie heritee NON corrigee volontairement (cluster 80/81/82) : le bloc Createur et les themes de
  lots du volet 80 listent `hocheton` (famille sans kits) et omettent `moulage` ; le volet 81 est decale
  d une famille (Createur `moulage, nacare, ...` contre kits `nacare, ..., wavellit`) ; les ancres du
  volet 82 suivent l ordre Createur du volet 81 et non l ordre des kits. Ce decalage est REPRODUIT A
  L IDENTIQUE dans les scripts de build, les fiches et le corpus fusionne (exemple verifie : le kit
  `nacaresealkit` porte le theme `Moulages d atelier` dans les phases, les scripts et les parts).
  Corriger les phases seules casserait la coherence avec plus de 20 000 blocs : toute realignement du
  cluster 80/81/82 exige une resynchronisation complete du corpus (phases + scripts + parts + fiches)
  et doit etre decide par le proprietaire du depot.
- Quirk de gabarit NON corrige : la chaine `V-1` dans l intro et les regles de tous les volets.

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
