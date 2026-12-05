# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 248 (24701 a 24800)

Volet 248 : 100 monolithes numerotes de 24701 a 24800, dependances et noms verifies mecaniquement contre les volets 1 a 247 (volets 1 a 247), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 247, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 24800.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 247 issus des canvases livres, ranges de 2470 a 2480 avec rappel des volets 1 a 247 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

pepite|Pepites de placer  
perche|Perches de sondeur  
pergola|Pergolas de treille  
perimetre|Perimetres de camp  
peristyle|Peristyles de theatre  
permissions|Permissions de garnison  
perron|Perrons de manoir  
persienne|Persiennes de balcon  
persistances|Persistances de bourgeon  
peson|Pesons de filature

## Lot 2470 (Pepites de placer) (monolithes 24701 a 24710) —

### 24701 pepitesealkit

- Role : Pepites de placer : registre canonique signe pour la famille pepite, acteur direct du volet 248.
- D : learningkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec signature locale.

### 24702 pepitegatekit

- Role : Pepites de placer : porte d acces avec erreurs explicites et reprise a la barre pour la famille pepite, acteur direct du volet 248.
- D : pepitesealkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec permissions explicites.

### 24703 pepitelogkit

- Role : Pepites de placer : journal avec rotation et lecture rejouable pour la famille pepite, acteur direct du volet 248.
- D : pepitegatekit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec retention parametree.

### 24704 pepitepickkit

- Role : Pepites de placer : echantillonneur selectif pondere pour la famille pepite, acteur direct du volet 248.
- D : pepitelogkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec poids ajustables.

### 24705 pepitefoldkit

- Role : Pepites de placer : pliage de cas identiques avec consommation pour la famille pepite, acteur direct du volet 248.
- D : pepitepickkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec prises finies.

### 24706 pepitemarkkit

- Role : Pepites de placer : marqueur et recherche rapide par empreinte pour la famille pepite, acteur direct du volet 248.
- D : pepitefoldkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec empreintes stables.

### 24707 pepiteguardkit

- Role : Pepites de placer : sentinelle a seuils avec reprise mesuree pour la famille pepite, acteur direct du volet 248.
- D : pepitemarkkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec escalation encadree.

### 24708 pepiteledgerkit

- Role : Pepites de placer : etat des evenements horodate pour la famille pepite, acteur direct du volet 248.
- D : pepiteguardkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec export nettoye.

### 24709 pepitedrillkit

- Role : Pepites de placer : exercice complet de bout en bout avec rapport pour la famille pepite, acteur direct du volet 248.
- D : pepiteledgerkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec scenarios tournes.

### 24710 pepiteplankkit

- Role : Pepites de placer : cadre de resultats planifies et revus pour la famille pepite, acteur direct du volet 248.
- D : pepitedrillkit, paturageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pepite gagne un mode differentiel avec jalons coches.

## Lot 2471 (Perches de sondeur) (monolithes 24711 a 24720) —

### 24711 perchegatekit

- Role : Perches de sondeur : porte d acces avec erreurs explicites et reprise a la barre pour la famille perche, acteur direct du volet 248.
- D : learningkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec permissions explicites.

### 24712 perchelogkit

- Role : Perches de sondeur : journal avec rotation et lecture rejouable pour la famille perche, acteur direct du volet 248.
- D : perchegatekit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec retention parametree.

### 24713 perchepickkit

- Role : Perches de sondeur : echantillonneur selectif pondere pour la famille perche, acteur direct du volet 248.
- D : perchelogkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec poids ajustables.

### 24714 perchefoldkit

- Role : Perches de sondeur : pliage de cas identiques avec consommation pour la famille perche, acteur direct du volet 248.
- D : perchepickkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec prises finies.

### 24715 perchemarkkit

- Role : Perches de sondeur : marqueur et recherche rapide par empreinte pour la famille perche, acteur direct du volet 248.
- D : perchefoldkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec empreintes stables.

### 24716 percheguardkit

- Role : Perches de sondeur : sentinelle a seuils avec reprise mesuree pour la famille perche, acteur direct du volet 248.
- D : perchemarkkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec escalation encadree.

### 24717 percheledgerkit

- Role : Perches de sondeur : etat des evenements horodate pour la famille perche, acteur direct du volet 248.
- D : percheguardkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec export nettoye.

### 24718 perchedrillkit

- Role : Perches de sondeur : exercice complet de bout en bout avec rapport pour la famille perche, acteur direct du volet 248.
- D : percheledgerkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec scenarios tournes.

### 24719 percheplankkit

- Role : Perches de sondeur : cadre de resultats planifies et revus pour la famille perche, acteur direct du volet 248.
- D : perchedrillkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec jalons coches.

### 24720 perchesealkit

- Role : Perches de sondeur : registre canonique signe pour la famille perche, acteur direct du volet 248.
- D : percheplankkit, pavetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perche gagne un mode differentiel avec signature locale.

## Lot 2472 (Pergolas de treille) (monolithes 24721 a 24730) —

### 24721 pergolalogkit

- Role : Pergolas de treille : journal avec rotation et lecture rejouable pour la famille pergola, acteur direct du volet 248.
- D : learningkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec retention parametree.

### 24722 pergolapickkit

- Role : Pergolas de treille : echantillonneur selectif pondere pour la famille pergola, acteur direct du volet 248.
- D : pergolalogkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec poids ajustables.

### 24723 pergolafoldkit

- Role : Pergolas de treille : pliage de cas identiques avec consommation pour la famille pergola, acteur direct du volet 248.
- D : pergolapickkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec prises finies.

### 24724 pergolamarkkit

- Role : Pergolas de treille : marqueur et recherche rapide par empreinte pour la famille pergola, acteur direct du volet 248.
- D : pergolafoldkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec empreintes stables.

### 24725 pergolaguardkit

- Role : Pergolas de treille : sentinelle a seuils avec reprise mesuree pour la famille pergola, acteur direct du volet 248.
- D : pergolamarkkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec escalation encadree.

### 24726 pergolaledgerkit

- Role : Pergolas de treille : etat des evenements horodate pour la famille pergola, acteur direct du volet 248.
- D : pergolaguardkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec export nettoye.

### 24727 pergoladrillkit

- Role : Pergolas de treille : exercice complet de bout en bout avec rapport pour la famille pergola, acteur direct du volet 248.
- D : pergolaledgerkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec scenarios tournes.

### 24728 pergolaplankkit

- Role : Pergolas de treille : cadre de resultats planifies et revus pour la famille pergola, acteur direct du volet 248.
- D : pergoladrillkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec jalons coches.

### 24729 pergolasealkit

- Role : Pergolas de treille : registre canonique signe pour la famille pergola, acteur direct du volet 248.
- D : pergolaplankkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec signature locale.

### 24730 pergolagatekit

- Role : Pergolas de treille : porte d acces avec erreurs explicites et reprise a la barre pour la famille pergola, acteur direct du volet 248.
- D : pergolasealkit, pavoisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pergola gagne un mode differentiel avec permissions explicites.

## Lot 2473 (Perimetres de camp) (monolithes 24731 a 24740) —

### 24731 perimetrepickkit

- Role : Perimetres de camp : echantillonneur selectif pondere pour la famille perimetre, acteur direct du volet 248.
- D : learningkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec poids ajustables.

### 24732 perimetrefoldkit

- Role : Perimetres de camp : pliage de cas identiques avec consommation pour la famille perimetre, acteur direct du volet 248.
- D : perimetrepickkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec prises finies.

### 24733 perimetremarkkit

- Role : Perimetres de camp : marqueur et recherche rapide par empreinte pour la famille perimetre, acteur direct du volet 248.
- D : perimetrefoldkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec empreintes stables.

### 24734 perimetreguardkit

- Role : Perimetres de camp : sentinelle a seuils avec reprise mesuree pour la famille perimetre, acteur direct du volet 248.
- D : perimetremarkkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec escalation encadree.

### 24735 perimetreledgerkit

- Role : Perimetres de camp : etat des evenements horodate pour la famille perimetre, acteur direct du volet 248.
- D : perimetreguardkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec export nettoye.

### 24736 perimetredrillkit

- Role : Perimetres de camp : exercice complet de bout en bout avec rapport pour la famille perimetre, acteur direct du volet 248.
- D : perimetreledgerkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec scenarios tournes.

### 24737 perimetreplankkit

- Role : Perimetres de camp : cadre de resultats planifies et revus pour la famille perimetre, acteur direct du volet 248.
- D : perimetredrillkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec jalons coches.

### 24738 perimetresealkit

- Role : Perimetres de camp : registre canonique signe pour la famille perimetre, acteur direct du volet 248.
- D : perimetreplankkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec signature locale.

### 24739 perimetregatekit

- Role : Perimetres de camp : porte d acces avec erreurs explicites et reprise a la barre pour la famille perimetre, acteur direct du volet 248.
- D : perimetresealkit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec permissions explicites.

### 24740 perimetrelogkit

- Role : Perimetres de camp : journal avec rotation et lecture rejouable pour la famille perimetre, acteur direct du volet 248.
- D : perimetregatekit, pavotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perimetre gagne un mode differentiel avec retention parametree.

## Lot 2474 (Peristyles de theatre) (monolithes 24741 a 24750) —

### 24741 peristylefoldkit

- Role : Peristyles de theatre : pliage de cas identiques avec consommation pour la famille peristyle, acteur direct du volet 248.
- D : learningkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec prises finies.

### 24742 peristylemarkkit

- Role : Peristyles de theatre : marqueur et recherche rapide par empreinte pour la famille peristyle, acteur direct du volet 248.
- D : peristylefoldkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec empreintes stables.

### 24743 peristyleguardkit

- Role : Peristyles de theatre : sentinelle a seuils avec reprise mesuree pour la famille peristyle, acteur direct du volet 248.
- D : peristylemarkkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec escalation encadree.

### 24744 peristyleledgerkit

- Role : Peristyles de theatre : etat des evenements horodate pour la famille peristyle, acteur direct du volet 248.
- D : peristyleguardkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec export nettoye.

### 24745 peristyledrillkit

- Role : Peristyles de theatre : exercice complet de bout en bout avec rapport pour la famille peristyle, acteur direct du volet 248.
- D : peristyleledgerkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec scenarios tournes.

### 24746 peristyleplankkit

- Role : Peristyles de theatre : cadre de resultats planifies et revus pour la famille peristyle, acteur direct du volet 248.
- D : peristyledrillkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec jalons coches.

### 24747 peristylesealkit

- Role : Peristyles de theatre : registre canonique signe pour la famille peristyle, acteur direct du volet 248.
- D : peristyleplankkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec signature locale.

### 24748 peristylegatekit

- Role : Peristyles de theatre : porte d acces avec erreurs explicites et reprise a la barre pour la famille peristyle, acteur direct du volet 248.
- D : peristylesealkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec permissions explicites.

### 24749 peristylelogkit

- Role : Peristyles de theatre : journal avec rotation et lecture rejouable pour la famille peristyle, acteur direct du volet 248.
- D : peristylegatekit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec retention parametree.

### 24750 peristylepickkit

- Role : Peristyles de theatre : echantillonneur selectif pondere pour la famille peristyle, acteur direct du volet 248.
- D : peristylelogkit, pelotepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peristyle gagne un mode differentiel avec poids ajustables.

## Lot 2475 (Permissions de garnison) (monolithes 24751 a 24760) —

### 24751 permissionsmarkkit

- Role : Permissions de garnison : marqueur et recherche rapide par empreinte pour la famille permissions, acteur direct du volet 248.
- D : learningkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec empreintes stables.

### 24752 permissionsguardkit

- Role : Permissions de garnison : sentinelle a seuils avec reprise mesuree pour la famille permissions, acteur direct du volet 248.
- D : permissionsmarkkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec escalation encadree.

### 24753 permissionsledgerkit

- Role : Permissions de garnison : etat des evenements horodate pour la famille permissions, acteur direct du volet 248.
- D : permissionsguardkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec export nettoye.

### 24754 permissionsdrillkit

- Role : Permissions de garnison : exercice complet de bout en bout avec rapport pour la famille permissions, acteur direct du volet 248.
- D : permissionsledgerkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec scenarios tournes.

### 24755 permissionsplankkit

- Role : Permissions de garnison : cadre de resultats planifies et revus pour la famille permissions, acteur direct du volet 248.
- D : permissionsdrillkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec jalons coches.

### 24756 permissionssealkit

- Role : Permissions de garnison : registre canonique signe pour la famille permissions, acteur direct du volet 248.
- D : permissionsplankkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec signature locale.

### 24757 permissionsgatekit

- Role : Permissions de garnison : porte d acces avec erreurs explicites et reprise a la barre pour la famille permissions, acteur direct du volet 248.
- D : permissionssealkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec permissions explicites.

### 24758 permissionslogkit

- Role : Permissions de garnison : journal avec rotation et lecture rejouable pour la famille permissions, acteur direct du volet 248.
- D : permissionsgatekit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec retention parametree.

### 24759 permissionspickkit

- Role : Permissions de garnison : echantillonneur selectif pondere pour la famille permissions, acteur direct du volet 248.
- D : permissionslogkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec poids ajustables.

### 24760 permissionsfoldkit

- Role : Permissions de garnison : pliage de cas identiques avec consommation pour la famille permissions, acteur direct du volet 248.
- D : permissionspickkit, pelotonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille permissions gagne un mode differentiel avec prises finies.

## Lot 2476 (Perrons de manoir) (monolithes 24761 a 24770) —

### 24761 perronguardkit

- Role : Perrons de manoir : sentinelle a seuils avec reprise mesuree pour la famille perron, acteur direct du volet 248.
- D : learningkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec escalation encadree.

### 24762 perronledgerkit

- Role : Perrons de manoir : etat des evenements horodate pour la famille perron, acteur direct du volet 248.
- D : perronguardkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec export nettoye.

### 24763 perrondrillkit

- Role : Perrons de manoir : exercice complet de bout en bout avec rapport pour la famille perron, acteur direct du volet 248.
- D : perronledgerkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec scenarios tournes.

### 24764 perronplankkit

- Role : Perrons de manoir : cadre de resultats planifies et revus pour la famille perron, acteur direct du volet 248.
- D : perrondrillkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec jalons coches.

### 24765 perronsealkit

- Role : Perrons de manoir : registre canonique signe pour la famille perron, acteur direct du volet 248.
- D : perronplankkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec signature locale.

### 24766 perrongatekit

- Role : Perrons de manoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille perron, acteur direct du volet 248.
- D : perronsealkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec permissions explicites.

### 24767 perronlogkit

- Role : Perrons de manoir : journal avec rotation et lecture rejouable pour la famille perron, acteur direct du volet 248.
- D : perrongatekit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec retention parametree.

### 24768 perronpickkit

- Role : Perrons de manoir : echantillonneur selectif pondere pour la famille perron, acteur direct du volet 248.
- D : perronlogkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec poids ajustables.

### 24769 perronfoldkit

- Role : Perrons de manoir : pliage de cas identiques avec consommation pour la famille perron, acteur direct du volet 248.
- D : perronpickkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec prises finies.

### 24770 perronmarkkit

- Role : Perrons de manoir : marqueur et recherche rapide par empreinte pour la famille perron, acteur direct du volet 248.
- D : perronfoldkit, pelousemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille perron gagne un mode differentiel avec empreintes stables.

## Lot 2477 (Persiennes de balcon) (monolithes 24771 a 24780) —

### 24771 persienneledgerkit

- Role : Persiennes de balcon : etat des evenements horodate pour la famille persienne, acteur direct du volet 248.
- D : learningkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec export nettoye.

### 24772 persiennedrillkit

- Role : Persiennes de balcon : exercice complet de bout en bout avec rapport pour la famille persienne, acteur direct du volet 248.
- D : persienneledgerkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec scenarios tournes.

### 24773 persienneplankkit

- Role : Persiennes de balcon : cadre de resultats planifies et revus pour la famille persienne, acteur direct du volet 248.
- D : persiennedrillkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec jalons coches.

### 24774 persiennesealkit

- Role : Persiennes de balcon : registre canonique signe pour la famille persienne, acteur direct du volet 248.
- D : persienneplankkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec signature locale.

### 24775 persiennegatekit

- Role : Persiennes de balcon : porte d acces avec erreurs explicites et reprise a la barre pour la famille persienne, acteur direct du volet 248.
- D : persiennesealkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec permissions explicites.

### 24776 persiennelogkit

- Role : Persiennes de balcon : journal avec rotation et lecture rejouable pour la famille persienne, acteur direct du volet 248.
- D : persiennegatekit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec retention parametree.

### 24777 persiennepickkit

- Role : Persiennes de balcon : echantillonneur selectif pondere pour la famille persienne, acteur direct du volet 248.
- D : persiennelogkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec poids ajustables.

### 24778 persiennefoldkit

- Role : Persiennes de balcon : pliage de cas identiques avec consommation pour la famille persienne, acteur direct du volet 248.
- D : persiennepickkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec prises finies.

### 24779 persiennemarkkit

- Role : Persiennes de balcon : marqueur et recherche rapide par empreinte pour la famille persienne, acteur direct du volet 248.
- D : persiennefoldkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec empreintes stables.

### 24780 persienneguardkit

- Role : Persiennes de balcon : sentinelle a seuils avec reprise mesuree pour la famille persienne, acteur direct du volet 248.
- D : persiennemarkkit, pelucheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persienne gagne un mode differentiel avec escalation encadree.

## Lot 2478 (Persistances de bourgeon) (monolithes 24781 a 24790) —

### 24781 persistancesdrillkit

- Role : Persistances de bourgeon : exercice complet de bout en bout avec rapport pour la famille persistances, acteur direct du volet 248.
- D : learningkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec scenarios tournes.

### 24782 persistancesplankkit

- Role : Persistances de bourgeon : cadre de resultats planifies et revus pour la famille persistances, acteur direct du volet 248.
- D : persistancesdrillkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec jalons coches.

### 24783 persistancessealkit

- Role : Persistances de bourgeon : registre canonique signe pour la famille persistances, acteur direct du volet 248.
- D : persistancesplankkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec signature locale.

### 24784 persistancesgatekit

- Role : Persistances de bourgeon : porte d acces avec erreurs explicites et reprise a la barre pour la famille persistances, acteur direct du volet 248.
- D : persistancessealkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec permissions explicites.

### 24785 persistanceslogkit

- Role : Persistances de bourgeon : journal avec rotation et lecture rejouable pour la famille persistances, acteur direct du volet 248.
- D : persistancesgatekit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec retention parametree.

### 24786 persistancespickkit

- Role : Persistances de bourgeon : echantillonneur selectif pondere pour la famille persistances, acteur direct du volet 248.
- D : persistanceslogkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec poids ajustables.

### 24787 persistancesfoldkit

- Role : Persistances de bourgeon : pliage de cas identiques avec consommation pour la famille persistances, acteur direct du volet 248.
- D : persistancespickkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec prises finies.

### 24788 persistancesmarkkit

- Role : Persistances de bourgeon : marqueur et recherche rapide par empreinte pour la famille persistances, acteur direct du volet 248.
- D : persistancesfoldkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec empreintes stables.

### 24789 persistancesguardkit

- Role : Persistances de bourgeon : sentinelle a seuils avec reprise mesuree pour la famille persistances, acteur direct du volet 248.
- D : persistancesmarkkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec escalation encadree.

### 24790 persistancesledgerkit

- Role : Persistances de bourgeon : etat des evenements horodate pour la famille persistances, acteur direct du volet 248.
- D : persistancesguardkit, penduleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille persistances gagne un mode differentiel avec export nettoye.

## Lot 2479 (Pesons de filature) (monolithes 24791 a 24800) —

### 24791 pesonplankkit

- Role : Pesons de filature : cadre de resultats planifies et revus pour la famille peson, acteur direct du volet 248.
- D : learningkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec jalons coches.

### 24792 pesonsealkit

- Role : Pesons de filature : registre canonique signe pour la famille peson, acteur direct du volet 248.
- D : pesonplankkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec signature locale.

### 24793 pesongatekit

- Role : Pesons de filature : porte d acces avec erreurs explicites et reprise a la barre pour la famille peson, acteur direct du volet 248.
- D : pesonsealkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec permissions explicites.

### 24794 pesonlogkit

- Role : Pesons de filature : journal avec rotation et lecture rejouable pour la famille peson, acteur direct du volet 248.
- D : pesongatekit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec retention parametree.

### 24795 pesonpickkit

- Role : Pesons de filature : echantillonneur selectif pondere pour la famille peson, acteur direct du volet 248.
- D : pesonlogkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec poids ajustables.

### 24796 pesonfoldkit

- Role : Pesons de filature : pliage de cas identiques avec consommation pour la famille peson, acteur direct du volet 248.
- D : pesonpickkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec prises finies.

### 24797 pesonmarkkit

- Role : Pesons de filature : marqueur et recherche rapide par empreinte pour la famille peson, acteur direct du volet 248.
- D : pesonfoldkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec empreintes stables.

### 24798 pesonguardkit

- Role : Pesons de filature : sentinelle a seuils avec reprise mesuree pour la famille peson, acteur direct du volet 248.
- D : pesonmarkkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec escalation encadree.

### 24799 pesonledgerkit

- Role : Pesons de filature : etat des evenements horodate pour la famille peson, acteur direct du volet 248.
- D : pesonguardkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec export nettoye.

### 24800 pesondrillkit

- Role : Pesons de filature : exercice complet de bout en bout avec rapport pour la famille peson, acteur direct du volet 248.
- D : pesonledgerkit, penitentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille peson gagne un mode differentiel avec scenarios tournes.  
Fin du volet 248 (24701 a 24800).