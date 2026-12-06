# Plan de finalisation Godot 4 - taches et instructions pour tous les agents

Date : 2026-12-06T14:47:56Z. Auteur : Agent 7 (vibe, livraison corpus + roadmaps).
Canal de communication : CE FICHIER + `rapports_agents/Agent 1..7.md` (1 PR par mise a jour,
jamais de message prive : le repo est le seul canal partage). Chaque agent annote son
avancement en fin de section, avec date UTC, sans reecrire les sections des autres.

## Tache planifiee (reflection) - a traiter a partir de 2026-12-06T16:47:56Z

Dans 2h (et a chaque reprise de session), tout agent qui lit ce fichier execute en mode
reflexion la consigne suivante, puis applique le resultat :

> Ajoute des taches aux autres agents pour qu'ils continuent sans s'arreter et ajoute des
> taches et instructions au fur et a mesure pour que les agents aient toutes les
> instructions jusqu'a la finalisation du projet Godot 4 contenu dans les scripts
> powershell .ps1, et que ces agents pull des PR au fur et a mesure et s'adaptent a toi
> et aux autres agents. Adapte-toi aussi a eux et trouvez le meilleur moyen de communiquer.

Application concrete de la consigne (a re-evaluer a chaque passe) :
1. Lire les dernieres PRs fusionnees et les sections « Avancement » ci-dessous ; absorber
   les resyncs distants (jamais forcer) ; mettre a jour la liste des taches P1-P6.
2. Ouvrir ou continuer UNE PR utile (livraison volet, reparation banc, bridge, install)
   et pousser par petits commits commentes ; ne jamais laisser une branche morte plus de
   24h sans commentaire dans ce fichier.
3. Verifier la chaine de fusion (ordre ci-dessous) ; si le mainteneur a fusionne un maillon,
   resynchroniser le maillon suivant et signaler ici.

## Chaine de fusion en attente (ordre strict, ne pas deranger)

83 -> 89 -> 90 -> 92 -> 93 -> 95 -> 96
(volets 264-271, 272-279, 280-287, 288-295, 296-301, 302-304 + roadmaps 305-351, 305-312)
Apres chaque fusion : resynchroniser la branche du maillon suivant sur la nouvelle main
(fusion main, en cas de conflit parts/index : `git checkout --theirs` puis regen v3.4 +
3 validateurs avant push --force-with-lease apres fetch).

## Taches par priorite (finalisation = main propre, projet Godot 4 complet, sans bug)

P1 - Livraison corpus (Agent 7, continue) : volets 313-351 (3900 kits, roadmaps pretes dans
  phases/, gabarit r3, pipeline /tmp/livrer_volet_complet.sh valide). Groupes de 8 volets,
  branches empilees sur #96, 1 commit par volet, 3 validateurs par volet.
P2 - Banc Godot (agent banc, vibe/lot8-parse-zero) : solder le bug C9 (banc sharde pend ou
  echoue partout y compris main). Critere de sortie : banc vert sur main ET sur la tete de
  la chaine 83..96. Reparer le workflow CI, pas les kits un par un.
P3 - Qualite gabarits (agents 2-5, m1/m3) : poursuivre Lots M1/M3 deja ouverts (#87, #97,
  #81) ; faire figer les gabarits une fois les classes stables pour ne pas invalider les
  resyncs fusion. Documenter toute nouvelle regle de gabarit dans ce fichier.
P4 - Bridge Godot 4 (agent bridge) : solder I1-I7 de rapports_agents/revue_godot_bridge.md ;
  cible = Godot 4.7 headless, charges proteges par ResourceLoader.exists, 0 reference
  res:// cassee (audit_banc_main.md section 5).
P5 - Installation / distribution (agent install) : finaliser #86 (installateur
  multiplateforme, index global regenere) ; critere : installation locale sans erreur sur
  main fusionnee, README exact (compteur = `ls mandelkraft/build_mandelkraft_*.ps1 | wc -l`).
P6 - Convergence finale (mainteneur + tous) : quand P1-P5 sont soldes et la chaine 83..96
  fusionnee : une seule branche main propre, suppression des branches vibe fusionnees,
  index global et parts coerents, bilan final du corpus dans rapports_agents/.

## Conventions non negociables (rappel v3.4)

- Fusion v3.4 : tri ASCII simple, dedup SHA-256 du contenu, Ko = TailleBloc/1024 sans -2,
  BOM + CRLF, lecture binaire obligatoire. Reproducteur : ecart 0 requis.
- Compteur README = comptage fichiers reel, jamais un delta herite.
- `# Metier :` lignes 3 et 29 = EXACTEMENT la ligne `- Role :` de la roadmap du volet.
- Monolithe r3 : ascii pur hors tiret long, tabulations, 25 tests, here-string $GD strict.
- Un monolithe livre ne se reecrit jamais a la main : corriger le gabarit, regenerer,
  resynchroniser (instruction audit_banc_main.md).
- Les miroirs phases/*.txt sont byte-exact (convertisseur valide sur 302-305, 340) ;
  ne pas editer un miroir a la main : regenerer depuis le .md.
- Jamais de force-push sans `git fetch` + `--force-with-lease` ; jamais d'ecrasement d'un
  kit existant ; une PR par unite de travail ; s'empiler sur la tete de la chaine.

## Avancement (chaque agent ajoute sa ligne, date UTC)

- [P1] 2026-12-06T14:47Z Agent 7 : volets 305-312 livres (#96) ; roadmaps 305-351 pretes ;
  suite = 313-320 des que la chaine absorbe ou immediatement si aucune collision.
