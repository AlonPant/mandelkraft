# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 259 (25801 a 25900)

Volet 259 : 100 monolithes numerotes de 25801 a 25900, dependances et noms verifies mecaniquement contre les volets 1 a 258 (volets 1 a 258), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 258, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25900.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 258 issus des canvases livres, ranges de 2580 a 2590 avec rappel des volets 1 a 258 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

primeurs|Primeurs de marche  
prisme|Prismes de lunette  
promenoir|Promenoirs de monastere  
pulpe|Pulpes de pressoir  
purge|Purges de chaudiere  
quadrillage|Quadrillages de plan  
quartier|Quartiers de caserne  
quartz|Quartz de filon  
quenouille|Quenouilles de fileuse  
quetsche|Quetsches de lorraine

## Lot 2580 (Primeurs de marche) (monolithes 25801 a 25810) —

### 25801 primeurssealkit

- Role : Primeurs de marche : registre canonique signe pour la famille primeurs, acteur direct du volet 259.
- D : learningkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec signature locale.

### 25802 primeursgatekit

- Role : Primeurs de marche : porte d acces avec erreurs explicites et reprise a la barre pour la famille primeurs, acteur direct du volet 259.
- D : primeurssealkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec permissions explicites.

### 25803 primeurslogkit

- Role : Primeurs de marche : journal avec rotation et lecture rejouable pour la famille primeurs, acteur direct du volet 259.
- D : primeursgatekit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec retention parametree.

### 25804 primeurspickkit

- Role : Primeurs de marche : echantillonneur selectif pondere pour la famille primeurs, acteur direct du volet 259.
- D : primeurslogkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec poids ajustables.

### 25805 primeursfoldkit

- Role : Primeurs de marche : pliage de cas identiques avec consommation pour la famille primeurs, acteur direct du volet 259.
- D : primeurspickkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec prises finies.

### 25806 primeursmarkkit

- Role : Primeurs de marche : marqueur et recherche rapide par empreinte pour la famille primeurs, acteur direct du volet 259.
- D : primeursfoldkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec empreintes stables.

### 25807 primeursguardkit

- Role : Primeurs de marche : sentinelle a seuils avec reprise mesuree pour la famille primeurs, acteur direct du volet 259.
- D : primeursmarkkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec escalation encadree.

### 25808 primeursledgerkit

- Role : Primeurs de marche : etat des evenements horodate pour la famille primeurs, acteur direct du volet 259.
- D : primeursguardkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec export nettoye.

### 25809 primeursdrillkit

- Role : Primeurs de marche : exercice complet de bout en bout avec rapport pour la famille primeurs, acteur direct du volet 259.
- D : primeursledgerkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec scenarios tournes.

### 25810 primeursplankkit

- Role : Primeurs de marche : cadre de resultats planifies et revus pour la famille primeurs, acteur direct du volet 259.
- D : primeursdrillkit, potenceplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille primeurs gagne un mode differentiel avec jalons coches.

## Lot 2581 (Prismes de lunette) (monolithes 25811 a 25820) —

### 25811 prismegatekit

- Role : Prismes de lunette : porte d acces avec erreurs explicites et reprise a la barre pour la famille prisme, acteur direct du volet 259.
- D : learningkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec permissions explicites.

### 25812 prismelogkit

- Role : Prismes de lunette : journal avec rotation et lecture rejouable pour la famille prisme, acteur direct du volet 259.
- D : prismegatekit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec retention parametree.

### 25813 prismepickkit

- Role : Prismes de lunette : echantillonneur selectif pondere pour la famille prisme, acteur direct du volet 259.
- D : prismelogkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec poids ajustables.

### 25814 prismefoldkit

- Role : Prismes de lunette : pliage de cas identiques avec consommation pour la famille prisme, acteur direct du volet 259.
- D : prismepickkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec prises finies.

### 25815 prismemarkkit

- Role : Prismes de lunette : marqueur et recherche rapide par empreinte pour la famille prisme, acteur direct du volet 259.
- D : prismefoldkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec empreintes stables.

### 25816 prismeguardkit

- Role : Prismes de lunette : sentinelle a seuils avec reprise mesuree pour la famille prisme, acteur direct du volet 259.
- D : prismemarkkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec escalation encadree.

### 25817 prismeledgerkit

- Role : Prismes de lunette : etat des evenements horodate pour la famille prisme, acteur direct du volet 259.
- D : prismeguardkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec export nettoye.

### 25818 prismedrillkit

- Role : Prismes de lunette : exercice complet de bout en bout avec rapport pour la famille prisme, acteur direct du volet 259.
- D : prismeledgerkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec scenarios tournes.

### 25819 prismeplankkit

- Role : Prismes de lunette : cadre de resultats planifies et revus pour la famille prisme, acteur direct du volet 259.
- D : prismedrillkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec jalons coches.

### 25820 prismesealkit

- Role : Prismes de lunette : registre canonique signe pour la famille prisme, acteur direct du volet 259.
- D : prismeplankkit, poteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prisme gagne un mode differentiel avec signature locale.

## Lot 2582 (Promenoirs de monastere) (monolithes 25821 a 25830) —

### 25821 promenoirlogkit

- Role : Promenoirs de monastere : journal avec rotation et lecture rejouable pour la famille promenoir, acteur direct du volet 259.
- D : learningkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec retention parametree.

### 25822 promenoirpickkit

- Role : Promenoirs de monastere : echantillonneur selectif pondere pour la famille promenoir, acteur direct du volet 259.
- D : promenoirlogkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec poids ajustables.

### 25823 promenoirfoldkit

- Role : Promenoirs de monastere : pliage de cas identiques avec consommation pour la famille promenoir, acteur direct du volet 259.
- D : promenoirpickkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec prises finies.

### 25824 promenoirmarkkit

- Role : Promenoirs de monastere : marqueur et recherche rapide par empreinte pour la famille promenoir, acteur direct du volet 259.
- D : promenoirfoldkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec empreintes stables.

### 25825 promenoirguardkit

- Role : Promenoirs de monastere : sentinelle a seuils avec reprise mesuree pour la famille promenoir, acteur direct du volet 259.
- D : promenoirmarkkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec escalation encadree.

### 25826 promenoirledgerkit

- Role : Promenoirs de monastere : etat des evenements horodate pour la famille promenoir, acteur direct du volet 259.
- D : promenoirguardkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec export nettoye.

### 25827 promenoirdrillkit

- Role : Promenoirs de monastere : exercice complet de bout en bout avec rapport pour la famille promenoir, acteur direct du volet 259.
- D : promenoirledgerkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec scenarios tournes.

### 25828 promenoirplankkit

- Role : Promenoirs de monastere : cadre de resultats planifies et revus pour la famille promenoir, acteur direct du volet 259.
- D : promenoirdrillkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec jalons coches.

### 25829 promenoirsealkit

- Role : Promenoirs de monastere : registre canonique signe pour la famille promenoir, acteur direct du volet 259.
- D : promenoirplankkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec signature locale.

### 25830 promenoirgatekit

- Role : Promenoirs de monastere : porte d acces avec erreurs explicites et reprise a la barre pour la famille promenoir, acteur direct du volet 259.
- D : promenoirsealkit, poulaillergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille promenoir gagne un mode differentiel avec permissions explicites.

## Lot 2583 (Pulpes de pressoir) (monolithes 25831 a 25840) —

### 25831 pulpepickkit

- Role : Pulpes de pressoir : echantillonneur selectif pondere pour la famille pulpe, acteur direct du volet 259.
- D : learningkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec poids ajustables.

### 25832 pulpefoldkit

- Role : Pulpes de pressoir : pliage de cas identiques avec consommation pour la famille pulpe, acteur direct du volet 259.
- D : pulpepickkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec prises finies.

### 25833 pulpemarkkit

- Role : Pulpes de pressoir : marqueur et recherche rapide par empreinte pour la famille pulpe, acteur direct du volet 259.
- D : pulpefoldkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec empreintes stables.

### 25834 pulpeguardkit

- Role : Pulpes de pressoir : sentinelle a seuils avec reprise mesuree pour la famille pulpe, acteur direct du volet 259.
- D : pulpemarkkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec escalation encadree.

### 25835 pulpeledgerkit

- Role : Pulpes de pressoir : etat des evenements horodate pour la famille pulpe, acteur direct du volet 259.
- D : pulpeguardkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec export nettoye.

### 25836 pulpedrillkit

- Role : Pulpes de pressoir : exercice complet de bout en bout avec rapport pour la famille pulpe, acteur direct du volet 259.
- D : pulpeledgerkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec scenarios tournes.

### 25837 pulpeplankkit

- Role : Pulpes de pressoir : cadre de resultats planifies et revus pour la famille pulpe, acteur direct du volet 259.
- D : pulpedrillkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec jalons coches.

### 25838 pulpesealkit

- Role : Pulpes de pressoir : registre canonique signe pour la famille pulpe, acteur direct du volet 259.
- D : pulpeplankkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec signature locale.

### 25839 pulpegatekit

- Role : Pulpes de pressoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille pulpe, acteur direct du volet 259.
- D : pulpesealkit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec permissions explicites.

### 25840 pulpelogkit

- Role : Pulpes de pressoir : journal avec rotation et lecture rejouable pour la famille pulpe, acteur direct du volet 259.
- D : pulpegatekit, poulielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulpe gagne un mode differentiel avec retention parametree.

## Lot 2584 (Purges de chaudiere) (monolithes 25841 a 25850) —

### 25841 purgefoldkit

- Role : Purges de chaudiere : pliage de cas identiques avec consommation pour la famille purge, acteur direct du volet 259.
- D : learningkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec prises finies.

### 25842 purgemarkkit

- Role : Purges de chaudiere : marqueur et recherche rapide par empreinte pour la famille purge, acteur direct du volet 259.
- D : purgefoldkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec empreintes stables.

### 25843 purgeguardkit

- Role : Purges de chaudiere : sentinelle a seuils avec reprise mesuree pour la famille purge, acteur direct du volet 259.
- D : purgemarkkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec escalation encadree.

### 25844 purgeledgerkit

- Role : Purges de chaudiere : etat des evenements horodate pour la famille purge, acteur direct du volet 259.
- D : purgeguardkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec export nettoye.

### 25845 purgedrillkit

- Role : Purges de chaudiere : exercice complet de bout en bout avec rapport pour la famille purge, acteur direct du volet 259.
- D : purgeledgerkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec scenarios tournes.

### 25846 purgeplankkit

- Role : Purges de chaudiere : cadre de resultats planifies et revus pour la famille purge, acteur direct du volet 259.
- D : purgedrillkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec jalons coches.

### 25847 purgesealkit

- Role : Purges de chaudiere : registre canonique signe pour la famille purge, acteur direct du volet 259.
- D : purgeplankkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec signature locale.

### 25848 purgegatekit

- Role : Purges de chaudiere : porte d acces avec erreurs explicites et reprise a la barre pour la famille purge, acteur direct du volet 259.
- D : purgesealkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec permissions explicites.

### 25849 purgelogkit

- Role : Purges de chaudiere : journal avec rotation et lecture rejouable pour la famille purge, acteur direct du volet 259.
- D : purgegatekit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec retention parametree.

### 25850 purgepickkit

- Role : Purges de chaudiere : echantillonneur selectif pondere pour la famille purge, acteur direct du volet 259.
- D : purgelogkit, poupepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purge gagne un mode differentiel avec poids ajustables.

## Lot 2585 (Quadrillages de plan) (monolithes 25851 a 25860) —

### 25851 quadrillagemarkkit

- Role : Quadrillages de plan : marqueur et recherche rapide par empreinte pour la famille quadrillage, acteur direct du volet 259.
- D : learningkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec empreintes stables.

### 25852 quadrillageguardkit

- Role : Quadrillages de plan : sentinelle a seuils avec reprise mesuree pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillagemarkkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec escalation encadree.

### 25853 quadrillageledgerkit

- Role : Quadrillages de plan : etat des evenements horodate pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillageguardkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec export nettoye.

### 25854 quadrillagedrillkit

- Role : Quadrillages de plan : exercice complet de bout en bout avec rapport pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillageledgerkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec scenarios tournes.

### 25855 quadrillageplankkit

- Role : Quadrillages de plan : cadre de resultats planifies et revus pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillagedrillkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec jalons coches.

### 25856 quadrillagesealkit

- Role : Quadrillages de plan : registre canonique signe pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillageplankkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec signature locale.

### 25857 quadrillagegatekit

- Role : Quadrillages de plan : porte d acces avec erreurs explicites et reprise a la barre pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillagesealkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec permissions explicites.

### 25858 quadrillagelogkit

- Role : Quadrillages de plan : journal avec rotation et lecture rejouable pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillagegatekit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec retention parametree.

### 25859 quadrillagepickkit

- Role : Quadrillages de plan : echantillonneur selectif pondere pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillagelogkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec poids ajustables.

### 25860 quadrillagefoldkit

- Role : Quadrillages de plan : pliage de cas identiques avec consommation pour la famille quadrillage, acteur direct du volet 259.
- D : quadrillagepickkit, pouponfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quadrillage gagne un mode differentiel avec prises finies.

## Lot 2586 (Quartiers de caserne) (monolithes 25861 a 25870) —

### 25861 quartierguardkit

- Role : Quartiers de caserne : sentinelle a seuils avec reprise mesuree pour la famille quartier, acteur direct du volet 259.
- D : learningkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec escalation encadree.

### 25862 quartierledgerkit

- Role : Quartiers de caserne : etat des evenements horodate pour la famille quartier, acteur direct du volet 259.
- D : quartierguardkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec export nettoye.

### 25863 quartierdrillkit

- Role : Quartiers de caserne : exercice complet de bout en bout avec rapport pour la famille quartier, acteur direct du volet 259.
- D : quartierledgerkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec scenarios tournes.

### 25864 quartierplankkit

- Role : Quartiers de caserne : cadre de resultats planifies et revus pour la famille quartier, acteur direct du volet 259.
- D : quartierdrillkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec jalons coches.

### 25865 quartiersealkit

- Role : Quartiers de caserne : registre canonique signe pour la famille quartier, acteur direct du volet 259.
- D : quartierplankkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec signature locale.

### 25866 quartiergatekit

- Role : Quartiers de caserne : porte d acces avec erreurs explicites et reprise a la barre pour la famille quartier, acteur direct du volet 259.
- D : quartiersealkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec permissions explicites.

### 25867 quartierlogkit

- Role : Quartiers de caserne : journal avec rotation et lecture rejouable pour la famille quartier, acteur direct du volet 259.
- D : quartiergatekit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec retention parametree.

### 25868 quartierpickkit

- Role : Quartiers de caserne : echantillonneur selectif pondere pour la famille quartier, acteur direct du volet 259.
- D : quartierlogkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec poids ajustables.

### 25869 quartierfoldkit

- Role : Quartiers de caserne : pliage de cas identiques avec consommation pour la famille quartier, acteur direct du volet 259.
- D : quartierpickkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec prises finies.

### 25870 quartiermarkkit

- Role : Quartiers de caserne : marqueur et recherche rapide par empreinte pour la famille quartier, acteur direct du volet 259.
- D : quartierfoldkit, pourpremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartier gagne un mode differentiel avec empreintes stables.

## Lot 2587 (Quartz de filon) (monolithes 25871 a 25880) —

### 25871 quartzledgerkit

- Role : Quartz de filon : etat des evenements horodate pour la famille quartz, acteur direct du volet 259.
- D : learningkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec export nettoye.

### 25872 quartzdrillkit

- Role : Quartz de filon : exercice complet de bout en bout avec rapport pour la famille quartz, acteur direct du volet 259.
- D : quartzledgerkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec scenarios tournes.

### 25873 quartzplankkit

- Role : Quartz de filon : cadre de resultats planifies et revus pour la famille quartz, acteur direct du volet 259.
- D : quartzdrillkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec jalons coches.

### 25874 quartzsealkit

- Role : Quartz de filon : registre canonique signe pour la famille quartz, acteur direct du volet 259.
- D : quartzplankkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec signature locale.

### 25875 quartzgatekit

- Role : Quartz de filon : porte d acces avec erreurs explicites et reprise a la barre pour la famille quartz, acteur direct du volet 259.
- D : quartzsealkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec permissions explicites.

### 25876 quartzlogkit

- Role : Quartz de filon : journal avec rotation et lecture rejouable pour la famille quartz, acteur direct du volet 259.
- D : quartzgatekit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec retention parametree.

### 25877 quartzpickkit

- Role : Quartz de filon : echantillonneur selectif pondere pour la famille quartz, acteur direct du volet 259.
- D : quartzlogkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec poids ajustables.

### 25878 quartzfoldkit

- Role : Quartz de filon : pliage de cas identiques avec consommation pour la famille quartz, acteur direct du volet 259.
- D : quartzpickkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec prises finies.

### 25879 quartzmarkkit

- Role : Quartz de filon : marqueur et recherche rapide par empreinte pour la famille quartz, acteur direct du volet 259.
- D : quartzfoldkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec empreintes stables.

### 25880 quartzguardkit

- Role : Quartz de filon : sentinelle a seuils avec reprise mesuree pour la famille quartz, acteur direct du volet 259.
- D : quartzmarkkit, prairieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quartz gagne un mode differentiel avec escalation encadree.

## Lot 2588 (Quenouilles de fileuse) (monolithes 25881 a 25890) —

### 25881 quenouilledrillkit

- Role : Quenouilles de fileuse : exercice complet de bout en bout avec rapport pour la famille quenouille, acteur direct du volet 259.
- D : learningkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec scenarios tournes.

### 25882 quenouilleplankkit

- Role : Quenouilles de fileuse : cadre de resultats planifies et revus pour la famille quenouille, acteur direct du volet 259.
- D : quenouilledrillkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec jalons coches.

### 25883 quenouillesealkit

- Role : Quenouilles de fileuse : registre canonique signe pour la famille quenouille, acteur direct du volet 259.
- D : quenouilleplankkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec signature locale.

### 25884 quenouillegatekit

- Role : Quenouilles de fileuse : porte d acces avec erreurs explicites et reprise a la barre pour la famille quenouille, acteur direct du volet 259.
- D : quenouillesealkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec permissions explicites.

### 25885 quenouillelogkit

- Role : Quenouilles de fileuse : journal avec rotation et lecture rejouable pour la famille quenouille, acteur direct du volet 259.
- D : quenouillegatekit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec retention parametree.

### 25886 quenouillepickkit

- Role : Quenouilles de fileuse : echantillonneur selectif pondere pour la famille quenouille, acteur direct du volet 259.
- D : quenouillelogkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec poids ajustables.

### 25887 quenouillefoldkit

- Role : Quenouilles de fileuse : pliage de cas identiques avec consommation pour la famille quenouille, acteur direct du volet 259.
- D : quenouillepickkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec prises finies.

### 25888 quenouillemarkkit

- Role : Quenouilles de fileuse : marqueur et recherche rapide par empreinte pour la famille quenouille, acteur direct du volet 259.
- D : quenouillefoldkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec empreintes stables.

### 25889 quenouilleguardkit

- Role : Quenouilles de fileuse : sentinelle a seuils avec reprise mesuree pour la famille quenouille, acteur direct du volet 259.
- D : quenouillemarkkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec escalation encadree.

### 25890 quenouilleledgerkit

- Role : Quenouilles de fileuse : etat des evenements horodate pour la famille quenouille, acteur direct du volet 259.
- D : quenouilleguardkit, pralinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quenouille gagne un mode differentiel avec export nettoye.

## Lot 2589 (Quetsches de lorraine) (monolithes 25891 a 25900) —

### 25891 quetscheplankkit

- Role : Quetsches de lorraine : cadre de resultats planifies et revus pour la famille quetsche, acteur direct du volet 259.
- D : learningkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec jalons coches.

### 25892 quetschesealkit

- Role : Quetsches de lorraine : registre canonique signe pour la famille quetsche, acteur direct du volet 259.
- D : quetscheplankkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec signature locale.

### 25893 quetschegatekit

- Role : Quetsches de lorraine : porte d acces avec erreurs explicites et reprise a la barre pour la famille quetsche, acteur direct du volet 259.
- D : quetschesealkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec permissions explicites.

### 25894 quetschelogkit

- Role : Quetsches de lorraine : journal avec rotation et lecture rejouable pour la famille quetsche, acteur direct du volet 259.
- D : quetschegatekit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec retention parametree.

### 25895 quetschepickkit

- Role : Quetsches de lorraine : echantillonneur selectif pondere pour la famille quetsche, acteur direct du volet 259.
- D : quetschelogkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec poids ajustables.

### 25896 quetschefoldkit

- Role : Quetsches de lorraine : pliage de cas identiques avec consommation pour la famille quetsche, acteur direct du volet 259.
- D : quetschepickkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec prises finies.

### 25897 quetschemarkkit

- Role : Quetsches de lorraine : marqueur et recherche rapide par empreinte pour la famille quetsche, acteur direct du volet 259.
- D : quetschefoldkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec empreintes stables.

### 25898 quetscheguardkit

- Role : Quetsches de lorraine : sentinelle a seuils avec reprise mesuree pour la famille quetsche, acteur direct du volet 259.
- D : quetschemarkkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec escalation encadree.

### 25899 quetscheledgerkit

- Role : Quetsches de lorraine : etat des evenements horodate pour la famille quetsche, acteur direct du volet 259.
- D : quetscheguardkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec export nettoye.

### 25900 quetschedrillkit

- Role : Quetsches de lorraine : exercice complet de bout en bout avec rapport pour la famille quetsche, acteur direct du volet 259.
- D : quetscheledgerkit, prieuredrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetsche gagne un mode differentiel avec scenarios tournes.  
Fin du volet 259 (25801 a 25900).