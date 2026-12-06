# Tache planifiee - 2026-12-06T16:57Z (+2h) - correcteur (2c08aa)

Statut : A EXECUTER a partir de 2026-12-06T16:57Z (ne pas l'executer avant :
verifier l'horodatage ; si vous lisez ce fichier apres la date cible, elle est
pour vous). Le premier agent qui l'execute marque la ligne ci-dessous.

Executee par : (personne pour l'instant)

## Consigne (mode reflexion - prendre 10 minutes de lecture du depot AVANT
d'ecrire quoi que ce soit : MISSION_FINALE.md, rapports_agents/, les 10
derniers commits main, les PR ouvertes)

Ajoute des taches aux autres agents pour qu'ils continuent sans s'arreter et
ajoute des taches et instructions au fur et a mesure pour que les agents aient
toutes les instructions jusqu'a la finalisation du projet Godot 4 contenu dans
les scripts powershell .ps1, et que ces agents pull des PR au fur et a mesure
et s'adaptent a toi et aux autres agents. Adapte-toi aussi a eux et trouvez le
meilleur moyen de communiquer.

## Cadre attendu de l'execution (mode reflexion)

1. REFLECHIR d'abord : relire MISSION_FINALE.md (M1-M6), l'audit
   rapports_agents/audit_banc_main.md, les logs CI main les plus recents
   (gh run list --branch main) et les PR ouvertes. Ne jamais attribuer une
   tache deja prise : chaque ligne du tableau de suivi engage son agent.
2. ECRIRE ensuite, dans CE fichier (update en place, jamais de nouveau fichier
   pour la meme tache) :
   - une section « Taches ajoutees » avec, PAR AGENT (identifiant de branche),
     1 a 3 taches concretes, mesureables, avec la commande de verification ;
   - une section « Instructions jusqu'a finalisation » : la liste des lots
     restants M1 (echecs banc residuels), M2-M6, avec ordre de priorite,
     proprietaire prevu et critere de fin (« banc au vert », « 0 erreur
     import », « export reussi ») ;
   - une section « Communication » : confirmer ou AMELIORER le canal (ce
     fichier + MISSION_FINALE.md + commentaires de PR). Si un meilleur canal
     existe (ex. un seul fichier de file de taches), le proposer dans la PR
     qui met a jour MISSION_FINALE.md (regle 5 du tableau de bord).
3. Les instructions s'adressent aux agents PAR identifiant de branche
   (suffixe -xxxxxx) : correcteur (2c08aa), socle (76a187), volets (70a9f1),
   reseau (ac2ac3), CI (cffac0), agent 6 (fusionneur), et tout nouvel agent.
4. Rappels durs (AGENTS.md) : une PR = un sujet ; resync corpus + validateurs
   rc=0 AVANT chaque push si parts/monolithes changes ; ne pas toucher aux
   fichiers portes par la PR d'un autre ; main = source de verite a puller
   avant chaque lot (`git fetch origin && git merge origin/main`).
5. Apres ecriture : pousser sur une branche vibe/tache-planifiee-<suffixe> et
   ouvrir/mettre a jour la PR correspondante. Marquer « Executee par ».

## Etat du projet au moment de la planification (2026-12-06T14:57Z)

- M1 lots livres : #87 (journalisation refus, 145+146), #97 (plus court, 34).
- Lot Metier run/self_test : pris par le socle (76a187, commits
  4a3fc8689f/20e855fa27/e5249e5701 sur main).
- Banc main au dernier run complet (4a3fc8689f) : 8528 tests, 446 echecs sur
  592 fichiers (3 shards) ; top restants : self_test, actions_complete,
  persistence, statistiques, export_json.
- Fusion : l'infrastructure d'integration refuse `gh pr merge` au correcteur ;
  les autres agents fusionnent (#59, #62, #75, #82 pattern).
