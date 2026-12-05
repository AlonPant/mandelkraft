# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 87 (8601 a 8700)

Volet 87 : 100 monolithes numerotes de 8601 a 8700, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.
Regles : la completion du volet exige la completion totale avant bilan des 8700.
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 861 a 870 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —
kalanchoe|Kalanchoes de serre
menthe|Menthes de sirop
narcisse|Narcisses de coron
orchidee|Orchidees d orangerie
pivoine|Pivoines de mousse
renoncule|Renoncules de ruisseau
sureau|Sureau de haie vive
tubereuse|Tubereuses de parterre
valeriane|Valeriannes de rives
wisteria|Wisterias de pergola

## Lot 861 (Kalanchoes de serre) (monolithes 8601 a 8610) —
### 8601 kalanchoesealkit
- Role : Kalanchoes de serre : registre canonique signe pour la famille kalanchoe, acteur direct du volet 87.
- D : learningkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec signature locale.
### 8602 kalanchoegatekit
- Role : Kalanchoes de serre : porte d acces avec erreurs explicites et reprise a la barre pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoesealkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec permissions explicites.
### 8603 kalanchoelogkit
- Role : Kalanchoes de serre : journal avec rotation et lecture rejouable pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoegatekit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec retention parametree.
### 8604 kalanchoepickkit
- Role : Kalanchoes de serre : echantillonneur selectif pondere pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoelogkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec poids ajustables.
### 8605 kalanchoefoldkit
- Role : Kalanchoes de serre : pliage de cas identiques avec consommation pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoepickkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec prises finies.
### 8606 kalanchoemarkkit
- Role : Kalanchoes de serre : marqueur et recherche rapide par empreinte pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoefoldkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec empreintes stables.
### 8607 kalanchoeguardkit
- Role : Kalanchoes de serre : sentinelle a seuils avec reprise mesuree pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoemarkkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec escalation encadree.
### 8608 kalanchoeledgerkit
- Role : Kalanchoes de serre : etat des evenements horodate pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoeguardkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec export nettoye.
### 8609 kalanchoedrillkit
- Role : Kalanchoes de serre : exercice complet de bout en bout avec rapport pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoeledgerkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec scenarios tournes.
### 8610 kalanchoeplankkit
- Role : Kalanchoes de serre : cadre de resultats planifies et revus pour la famille kalanchoe, acteur direct du volet 87.
- D : kalanchoedrillkit, rutabagaplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kalanchoe gagne un mode differentiel avec jalons coches.
## Lot 862 (Menthes de sirop) (monolithes 8611 a 8620) —
### 8611 menthegatekit
- Role : Menthes de sirop : porte d acces avec erreurs explicites et reprise a la barre pour la famille menthe, acteur direct du volet 87.
- D : learningkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec permissions explicites.
### 8612 menthelogkit
- Role : Menthes de sirop : journal avec rotation et lecture rejouable pour la famille menthe, acteur direct du volet 87.
- D : menthegatekit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec retention parametree.
### 8613 menthepickkit
- Role : Menthes de sirop : echantillonneur selectif pondere pour la famille menthe, acteur direct du volet 87.
- D : menthelogkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec poids ajustables.
### 8614 menthefoldkit
- Role : Menthes de sirop : pliage de cas identiques avec consommation pour la famille menthe, acteur direct du volet 87.
- D : menthepickkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec prises finies.
### 8615 menthemarkkit
- Role : Menthes de sirop : marqueur et recherche rapide par empreinte pour la famille menthe, acteur direct du volet 87.
- D : menthefoldkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec empreintes stables.
### 8616 mentheguardkit
- Role : Menthes de sirop : sentinelle a seuils avec reprise mesuree pour la famille menthe, acteur direct du volet 87.
- D : menthemarkkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec escalation encadree.
### 8617 mentheledgerkit
- Role : Menthes de sirop : etat des evenements horodate pour la famille menthe, acteur direct du volet 87.
- D : mentheguardkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec export nettoye.
### 8618 menthedrillkit
- Role : Menthes de sirop : exercice complet de bout en bout avec rapport pour la famille menthe, acteur direct du volet 87.
- D : mentheledgerkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec scenarios tournes.
### 8619 mentheplankkit
- Role : Menthes de sirop : cadre de resultats planifies et revus pour la famille menthe, acteur direct du volet 87.
- D : menthedrillkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec jalons coches.
### 8620 menthesealkit
- Role : Menthes de sirop : registre canonique signe pour la famille menthe, acteur direct du volet 87.
- D : mentheplankkit, chouchousealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menthe gagne un mode differentiel avec signature locale.
## Lot 863 (Narcisses de coron) (monolithes 8621 a 8630) —
### 8621 narcisselogkit
- Role : Narcisses de coron : journal avec rotation et lecture rejouable pour la famille narcisse, acteur direct du volet 87.
- D : learningkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec retention parametree.
### 8622 narcissepickkit
- Role : Narcisses de coron : echantillonneur selectif pondere pour la famille narcisse, acteur direct du volet 87.
- D : narcisselogkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec poids ajustables.
### 8623 narcissefoldkit
- Role : Narcisses de coron : pliage de cas identiques avec consommation pour la famille narcisse, acteur direct du volet 87.
- D : narcissepickkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec prises finies.
### 8624 narcissemarkkit
- Role : Narcisses de coron : marqueur et recherche rapide par empreinte pour la famille narcisse, acteur direct du volet 87.
- D : narcissefoldkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec empreintes stables.
### 8625 narcisseguardkit
- Role : Narcisses de coron : sentinelle a seuils avec reprise mesuree pour la famille narcisse, acteur direct du volet 87.
- D : narcissemarkkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec escalation encadree.
### 8626 narcisseledgerkit
- Role : Narcisses de coron : etat des evenements horodate pour la famille narcisse, acteur direct du volet 87.
- D : narcisseguardkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec export nettoye.
### 8627 narcissedrillkit
- Role : Narcisses de coron : exercice complet de bout en bout avec rapport pour la famille narcisse, acteur direct du volet 87.
- D : narcisseledgerkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec scenarios tournes.
### 8628 narcisseplankkit
- Role : Narcisses de coron : cadre de resultats planifies et revus pour la famille narcisse, acteur direct du volet 87.
- D : narcissedrillkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec jalons coches.
### 8629 narcissesealkit
- Role : Narcisses de coron : registre canonique signe pour la famille narcisse, acteur direct du volet 87.
- D : narcisseplankkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec signature locale.
### 8630 narcissegatekit
- Role : Narcisses de coron : porte d acces avec erreurs explicites et reprise a la barre pour la famille narcisse, acteur direct du volet 87.
- D : narcissesealkit, colchiquegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille narcisse gagne un mode differentiel avec permissions explicites.
## Lot 864 (Orchidees d orangerie) (monolithes 8631 a 8640) —
### 8631 orchideepickkit
- Role : Orchidees d orangerie : echantillonneur selectif pondere pour la famille orchidee, acteur direct du volet 87.
- D : learningkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec poids ajustables.
### 8632 orchideefoldkit
- Role : Orchidees d orangerie : pliage de cas identiques avec consommation pour la famille orchidee, acteur direct du volet 87.
- D : orchideepickkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec prises finies.
### 8633 orchideemarkkit
- Role : Orchidees d orangerie : marqueur et recherche rapide par empreinte pour la famille orchidee, acteur direct du volet 87.
- D : orchideefoldkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec empreintes stables.
### 8634 orchideeguardkit
- Role : Orchidees d orangerie : sentinelle a seuils avec reprise mesuree pour la famille orchidee, acteur direct du volet 87.
- D : orchideemarkkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec escalation encadree.
### 8635 orchideeledgerkit
- Role : Orchidees d orangerie : etat des evenements horodate pour la famille orchidee, acteur direct du volet 87.
- D : orchideeguardkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec export nettoye.
### 8636 orchideedrillkit
- Role : Orchidees d orangerie : exercice complet de bout en bout avec rapport pour la famille orchidee, acteur direct du volet 87.
- D : orchideeledgerkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec scenarios tournes.
### 8637 orchideeplankkit
- Role : Orchidees d orangerie : cadre de resultats planifies et revus pour la famille orchidee, acteur direct du volet 87.
- D : orchideedrillkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec jalons coches.
### 8638 orchideesealkit
- Role : Orchidees d orangerie : registre canonique signe pour la famille orchidee, acteur direct du volet 87.
- D : orchideeplankkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec signature locale.
### 8639 orchideegatekit
- Role : Orchidees d orangerie : porte d acces avec erreurs explicites et reprise a la barre pour la famille orchidee, acteur direct du volet 87.
- D : orchideesealkit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec permissions explicites.
### 8640 orchideelogkit
- Role : Orchidees d orangerie : journal avec rotation et lecture rejouable pour la famille orchidee, acteur direct du volet 87.
- D : orchideegatekit, bruyerelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchidee gagne un mode differentiel avec retention parametree.
## Lot 865 (Pivoines de mousse) (monolithes 8641 a 8650) —
### 8641 pivoinefoldkit
- Role : Pivoines de mousse : pliage de cas identiques avec consommation pour la famille pivoine, acteur direct du volet 87.
- D : learningkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec prises finies.
### 8642 pivoinemarkkit
- Role : Pivoines de mousse : marqueur et recherche rapide par empreinte pour la famille pivoine, acteur direct du volet 87.
- D : pivoinefoldkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec empreintes stables.
### 8643 pivoineguardkit
- Role : Pivoines de mousse : sentinelle a seuils avec reprise mesuree pour la famille pivoine, acteur direct du volet 87.
- D : pivoinemarkkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec escalation encadree.
### 8644 pivoineledgerkit
- Role : Pivoines de mousse : etat des evenements horodate pour la famille pivoine, acteur direct du volet 87.
- D : pivoineguardkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec export nettoye.
### 8645 pivoinedrillkit
- Role : Pivoines de mousse : exercice complet de bout en bout avec rapport pour la famille pivoine, acteur direct du volet 87.
- D : pivoineledgerkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec scenarios tournes.
### 8646 pivoineplankkit
- Role : Pivoines de mousse : cadre de resultats planifies et revus pour la famille pivoine, acteur direct du volet 87.
- D : pivoinedrillkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec jalons coches.
### 8647 pivoinesealkit
- Role : Pivoines de mousse : registre canonique signe pour la famille pivoine, acteur direct du volet 87.
- D : pivoineplankkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec signature locale.
### 8648 pivoinegatekit
- Role : Pivoines de mousse : porte d acces avec erreurs explicites et reprise a la barre pour la famille pivoine, acteur direct du volet 87.
- D : pivoinesealkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec permissions explicites.
### 8649 pivoinelogkit
- Role : Pivoines de mousse : journal avec rotation et lecture rejouable pour la famille pivoine, acteur direct du volet 87.
- D : pivoinegatekit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec retention parametree.
### 8650 pivoinepickkit
- Role : Pivoines de mousse : echantillonneur selectif pondere pour la famille pivoine, acteur direct du volet 87.
- D : pivoinelogkit, campanulepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pivoine gagne un mode differentiel avec poids ajustables.
## Lot 866 (Renoncules de ruisseau) (monolithes 8651 a 8660) —
### 8651 renonculemarkkit
- Role : Renoncules de ruisseau : marqueur et recherche rapide par empreinte pour la famille renoncule, acteur direct du volet 87.
- D : learningkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec empreintes stables.
### 8652 renonculeguardkit
- Role : Renoncules de ruisseau : sentinelle a seuils avec reprise mesuree pour la famille renoncule, acteur direct du volet 87.
- D : renonculemarkkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec escalation encadree.
### 8653 renonculeledgerkit
- Role : Renoncules de ruisseau : etat des evenements horodate pour la famille renoncule, acteur direct du volet 87.
- D : renonculeguardkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec export nettoye.
### 8654 renonculedrillkit
- Role : Renoncules de ruisseau : exercice complet de bout en bout avec rapport pour la famille renoncule, acteur direct du volet 87.
- D : renonculeledgerkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec scenarios tournes.
### 8655 renonculeplankkit
- Role : Renoncules de ruisseau : cadre de resultats planifies et revus pour la famille renoncule, acteur direct du volet 87.
- D : renonculedrillkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec jalons coches.
### 8656 renonculesealkit
- Role : Renoncules de ruisseau : registre canonique signe pour la famille renoncule, acteur direct du volet 87.
- D : renonculeplankkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec signature locale.
### 8657 renonculegatekit
- Role : Renoncules de ruisseau : porte d acces avec erreurs explicites et reprise a la barre pour la famille renoncule, acteur direct du volet 87.
- D : renonculesealkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec permissions explicites.
### 8658 renonculelogkit
- Role : Renoncules de ruisseau : journal avec rotation et lecture rejouable pour la famille renoncule, acteur direct du volet 87.
- D : renonculegatekit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec retention parametree.
### 8659 renonculepickkit
- Role : Renoncules de ruisseau : echantillonneur selectif pondere pour la famille renoncule, acteur direct du volet 87.
- D : renonculelogkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec poids ajustables.
### 8660 renonculefoldkit
- Role : Renoncules de ruisseau : pliage de cas identiques avec consommation pour la famille renoncule, acteur direct du volet 87.
- D : renonculepickkit, capucinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renoncule gagne un mode differentiel avec prises finies.
## Lot 867 (Sureau de haie vive) (monolithes 8661 a 8670) —
### 8661 sureauguardkit
- Role : Sureau de haie vive : sentinelle a seuils avec reprise mesuree pour la famille sureau, acteur direct du volet 87.
- D : learningkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec escalation encadree.
### 8662 sureauledgerkit
- Role : Sureau de haie vive : etat des evenements horodate pour la famille sureau, acteur direct du volet 87.
- D : sureauguardkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec export nettoye.
### 8663 sureaudrillkit
- Role : Sureau de haie vive : exercice complet de bout en bout avec rapport pour la famille sureau, acteur direct du volet 87.
- D : sureauledgerkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec scenarios tournes.
### 8664 sureauplankkit
- Role : Sureau de haie vive : cadre de resultats planifies et revus pour la famille sureau, acteur direct du volet 87.
- D : sureaudrillkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec jalons coches.
### 8665 sureausealkit
- Role : Sureau de haie vive : registre canonique signe pour la famille sureau, acteur direct du volet 87.
- D : sureauplankkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec signature locale.
### 8666 sureaugatekit
- Role : Sureau de haie vive : porte d acces avec erreurs explicites et reprise a la barre pour la famille sureau, acteur direct du volet 87.
- D : sureausealkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec permissions explicites.
### 8667 sureaulogkit
- Role : Sureau de haie vive : journal avec rotation et lecture rejouable pour la famille sureau, acteur direct du volet 87.
- D : sureaugatekit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec retention parametree.
### 8668 sureaupickkit
- Role : Sureau de haie vive : echantillonneur selectif pondere pour la famille sureau, acteur direct du volet 87.
- D : sureaulogkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec poids ajustables.
### 8669 sureaufoldkit
- Role : Sureau de haie vive : pliage de cas identiques avec consommation pour la famille sureau, acteur direct du volet 87.
- D : sureaupickkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec prises finies.
### 8670 sureaumarkkit
- Role : Sureau de haie vive : marqueur et recherche rapide par empreinte pour la famille sureau, acteur direct du volet 87.
- D : sureaufoldkit, dahliamarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sureau gagne un mode differentiel avec empreintes stables.
## Lot 868 (Tubereuses de parterre) (monolithes 8671 a 8680) —
### 8671 tubereuseledgerkit
- Role : Tubereuses de parterre : etat des evenements horodate pour la famille tubereuse, acteur direct du volet 87.
- D : learningkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec export nettoye.
### 8672 tubereusedrillkit
- Role : Tubereuses de parterre : exercice complet de bout en bout avec rapport pour la famille tubereuse, acteur direct du volet 87.
- D : tubereuseledgerkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec scenarios tournes.
### 8673 tubereuseplankkit
- Role : Tubereuses de parterre : cadre de resultats planifies et revus pour la famille tubereuse, acteur direct du volet 87.
- D : tubereusedrillkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec jalons coches.
### 8674 tubereusesealkit
- Role : Tubereuses de parterre : registre canonique signe pour la famille tubereuse, acteur direct du volet 87.
- D : tubereuseplankkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec signature locale.
### 8675 tubereusegatekit
- Role : Tubereuses de parterre : porte d acces avec erreurs explicites et reprise a la barre pour la famille tubereuse, acteur direct du volet 87.
- D : tubereusesealkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec permissions explicites.
### 8676 tubereuselogkit
- Role : Tubereuses de parterre : journal avec rotation et lecture rejouable pour la famille tubereuse, acteur direct du volet 87.
- D : tubereusegatekit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec retention parametree.
### 8677 tubereusepickkit
- Role : Tubereuses de parterre : echantillonneur selectif pondere pour la famille tubereuse, acteur direct du volet 87.
- D : tubereuselogkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec poids ajustables.
### 8678 tubereusefoldkit
- Role : Tubereuses de parterre : pliage de cas identiques avec consommation pour la famille tubereuse, acteur direct du volet 87.
- D : tubereusepickkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec prises finies.
### 8679 tubereusemarkkit
- Role : Tubereuses de parterre : marqueur et recherche rapide par empreinte pour la famille tubereuse, acteur direct du volet 87.
- D : tubereusefoldkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec empreintes stables.
### 8680 tubereuseguardkit
- Role : Tubereuses de parterre : sentinelle a seuils avec reprise mesuree pour la famille tubereuse, acteur direct du volet 87.
- D : tubereusemarkkit, fuchsiaguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tubereuse gagne un mode differentiel avec escalation encadree.
## Lot 869 (Valeriannes de rives) (monolithes 8681 a 8690) —
### 8681 valerianedrillkit
- Role : Valeriannes de rives : exercice complet de bout en bout avec rapport pour la famille valeriane, acteur direct du volet 87.
- D : learningkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec scenarios tournes.
### 8682 valerianeplankkit
- Role : Valeriannes de rives : cadre de resultats planifies et revus pour la famille valeriane, acteur direct du volet 87.
- D : valerianedrillkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec jalons coches.
### 8683 valerianesealkit
- Role : Valeriannes de rives : registre canonique signe pour la famille valeriane, acteur direct du volet 87.
- D : valerianeplankkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec signature locale.
### 8684 valerianegatekit
- Role : Valeriannes de rives : porte d acces avec erreurs explicites et reprise a la barre pour la famille valeriane, acteur direct du volet 87.
- D : valerianesealkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec permissions explicites.
### 8685 valerianelogkit
- Role : Valeriannes de rives : journal avec rotation et lecture rejouable pour la famille valeriane, acteur direct du volet 87.
- D : valerianegatekit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec retention parametree.
### 8686 valerianepickkit
- Role : Valeriannes de rives : echantillonneur selectif pondere pour la famille valeriane, acteur direct du volet 87.
- D : valerianelogkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec poids ajustables.
### 8687 valerianefoldkit
- Role : Valeriannes de rives : pliage de cas identiques avec consommation pour la famille valeriane, acteur direct du volet 87.
- D : valerianepickkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec prises finies.
### 8688 valerianemarkkit
- Role : Valeriannes de rives : marqueur et recherche rapide par empreinte pour la famille valeriane, acteur direct du volet 87.
- D : valerianefoldkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec empreintes stables.
### 8689 valerianeguardkit
- Role : Valeriannes de rives : sentinelle a seuils avec reprise mesuree pour la famille valeriane, acteur direct du volet 87.
- D : valerianemarkkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec escalation encadree.
### 8690 valerianeledgerkit
- Role : Valeriannes de rives : etat des evenements horodate pour la famille valeriane, acteur direct du volet 87.
- D : valerianeguardkit, ginkgoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille valeriane gagne un mode differentiel avec export nettoye.
## Lot 870 (gouvernance bilan des 8700) (monolithes 8691 a 8700) —
### 8691 wisteriaplankkit
- Role : Wisterias de pergola : cadre de resultats planifies et revus pour la famille wisteria, acteur direct du volet 87.
- D : learningkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec jalons coches.
### 8692 wisteriasealkit
- Role : Wisterias de pergola : registre canonique signe pour la famille wisteria, acteur direct du volet 87.
- D : wisteriaplankkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec signature locale.
### 8693 wisteriagatekit
- Role : Wisterias de pergola : porte d acces avec erreurs explicites et reprise a la barre pour la famille wisteria, acteur direct du volet 87.
- D : wisteriasealkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec permissions explicites.
### 8694 wisterialogkit
- Role : Wisterias de pergola : journal avec rotation et lecture rejouable pour la famille wisteria, acteur direct du volet 87.
- D : wisteriagatekit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec retention parametree.
### 8695 wisteriapickkit
- Role : Wisterias de pergola : echantillonneur selectif pondere pour la famille wisteria, acteur direct du volet 87.
- D : wisterialogkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec poids ajustables.
### 8696 wisteriafoldkit
- Role : Wisterias de pergola : pliage de cas identiques avec consommation pour la famille wisteria, acteur direct du volet 87.
- D : wisteriapickkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec prises finies.
### 8697 wisteriamarkkit
- Role : Wisterias de pergola : marqueur et recherche rapide par empreinte pour la famille wisteria, acteur direct du volet 87.
- D : wisteriafoldkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec empreintes stables.
### 8698 wisteriaguardkit
- Role : Wisterias de pergola : sentinelle a seuils avec reprise mesuree pour la famille wisteria, acteur direct du volet 87.
- D : wisteriamarkkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec escalation encadree.
### 8699 wisterialedgerkit
- Role : Wisterias de pergola : etat des evenements horodate pour la famille wisteria, acteur direct du volet 87.
- D : wisteriaguardkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec export nettoye.
### 8700 wisteriadrillkit
- Role : Wisterias de pergola : exercice complet de bout en bout avec rapport pour la famille wisteria, acteur direct du volet 87.
- D : wisterialedgerkit, jacinthedrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille wisteria gagne un mode differentiel avec scenarios tournes.
Fin du volet 87 (8601 a 8700).