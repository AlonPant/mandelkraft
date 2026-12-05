# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 278 (27701 a 27800)

Volet 278 : 100 monolithes numerotes de 27701 a 27800, dependances et noms verifies mecaniquement contre les volets 1 a 277 (volets 1 a 277), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 277, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 27800.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 277 issus des canvases livres, ranges de 2770 a 2780 avec rappel des volets 1 a 277 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

abeille|Abeilles de rucher  
acacia|Acacias de foret  
aeronef|Aeronefs de cour  
aiguille|Aiguilles de cadran  
aimant|Aimants de boussole  
alize|Alizes de trajectoire  
amande|Amandes de casse  
anorak|Anoraks de gel  
arbalete|Arbaletes de tour de garde  
archet|Archets de violon

## Lot 2770 (Abeilles de rucher) (monolithes 27701 a 27710) —

### 27701 abeillesealkit

- Role : Abeilles de rucher : registre canonique signe pour la famille abeille, acteur direct du volet 278.
- D : learningkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec signature locale.

### 27702 abeillegatekit

- Role : Abeilles de rucher : porte d acces avec erreurs explicites et reprise a la barre pour la famille abeille, acteur direct du volet 278.
- D : abeillesealkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec permissions explicites.

### 27703 abeillelogkit

- Role : Abeilles de rucher : journal avec rotation et lecture rejouable pour la famille abeille, acteur direct du volet 278.
- D : abeillegatekit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec retention parametree.

### 27704 abeillepickkit

- Role : Abeilles de rucher : echantillonneur selectif pondere pour la famille abeille, acteur direct du volet 278.
- D : abeillelogkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec poids ajustables.

### 27705 abeillefoldkit

- Role : Abeilles de rucher : pliage de cas identiques avec consommation pour la famille abeille, acteur direct du volet 278.
- D : abeillepickkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec prises finies.

### 27706 abeillemarkkit

- Role : Abeilles de rucher : marqueur et recherche rapide par empreinte pour la famille abeille, acteur direct du volet 278.
- D : abeillefoldkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec empreintes stables.

### 27707 abeilleguardkit

- Role : Abeilles de rucher : sentinelle a seuils avec reprise mesuree pour la famille abeille, acteur direct du volet 278.
- D : abeillemarkkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec escalation encadree.

### 27708 abeilleledgerkit

- Role : Abeilles de rucher : etat des evenements horodate pour la famille abeille, acteur direct du volet 278.
- D : abeilleguardkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec export nettoye.

### 27709 abeilledrillkit

- Role : Abeilles de rucher : exercice complet de bout en bout avec rapport pour la famille abeille, acteur direct du volet 278.
- D : abeilleledgerkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec scenarios tournes.

### 27710 abeilleplankkit

- Role : Abeilles de rucher : cadre de resultats planifies et revus pour la famille abeille, acteur direct du volet 278.
- D : abeilledrillkit, zebreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille abeille gagne un mode differentiel avec jalons coches.

## Lot 2771 (Acacias de foret) (monolithes 27711 a 27720) —

### 27711 acaciagatekit

- Role : Acacias de foret : porte d acces avec erreurs explicites et reprise a la barre pour la famille acacia, acteur direct du volet 278.
- D : learningkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec permissions explicites.

### 27712 acacialogkit

- Role : Acacias de foret : journal avec rotation et lecture rejouable pour la famille acacia, acteur direct du volet 278.
- D : acaciagatekit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec retention parametree.

### 27713 acaciapickkit

- Role : Acacias de foret : echantillonneur selectif pondere pour la famille acacia, acteur direct du volet 278.
- D : acacialogkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec poids ajustables.

### 27714 acaciafoldkit

- Role : Acacias de foret : pliage de cas identiques avec consommation pour la famille acacia, acteur direct du volet 278.
- D : acaciapickkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec prises finies.

### 27715 acaciamarkkit

- Role : Acacias de foret : marqueur et recherche rapide par empreinte pour la famille acacia, acteur direct du volet 278.
- D : acaciafoldkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec empreintes stables.

### 27716 acaciaguardkit

- Role : Acacias de foret : sentinelle a seuils avec reprise mesuree pour la famille acacia, acteur direct du volet 278.
- D : acaciamarkkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec escalation encadree.

### 27717 acacialedgerkit

- Role : Acacias de foret : etat des evenements horodate pour la famille acacia, acteur direct du volet 278.
- D : acaciaguardkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec export nettoye.

### 27718 acaciadrillkit

- Role : Acacias de foret : exercice complet de bout en bout avec rapport pour la famille acacia, acteur direct du volet 278.
- D : acacialedgerkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec scenarios tournes.

### 27719 acaciaplankkit

- Role : Acacias de foret : cadre de resultats planifies et revus pour la famille acacia, acteur direct du volet 278.
- D : acaciadrillkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec jalons coches.

### 27720 acaciasealkit

- Role : Acacias de foret : registre canonique signe pour la famille acacia, acteur direct du volet 278.
- D : acaciaplankkit, zebusealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acacia gagne un mode differentiel avec signature locale.

## Lot 2772 (Aeronefs de cour) (monolithes 27721 a 27730) —

### 27721 aeroneflogkit

- Role : Aeronefs de cour : journal avec rotation et lecture rejouable pour la famille aeronef, acteur direct du volet 278.
- D : learningkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec retention parametree.

### 27722 aeronefpickkit

- Role : Aeronefs de cour : echantillonneur selectif pondere pour la famille aeronef, acteur direct du volet 278.
- D : aeroneflogkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec poids ajustables.

### 27723 aeroneffoldkit

- Role : Aeronefs de cour : pliage de cas identiques avec consommation pour la famille aeronef, acteur direct du volet 278.
- D : aeronefpickkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec prises finies.

### 27724 aeronefmarkkit

- Role : Aeronefs de cour : marqueur et recherche rapide par empreinte pour la famille aeronef, acteur direct du volet 278.
- D : aeroneffoldkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec empreintes stables.

### 27725 aeronefguardkit

- Role : Aeronefs de cour : sentinelle a seuils avec reprise mesuree pour la famille aeronef, acteur direct du volet 278.
- D : aeronefmarkkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec escalation encadree.

### 27726 aeronefledgerkit

- Role : Aeronefs de cour : etat des evenements horodate pour la famille aeronef, acteur direct du volet 278.
- D : aeronefguardkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec export nettoye.

### 27727 aeronefdrillkit

- Role : Aeronefs de cour : exercice complet de bout en bout avec rapport pour la famille aeronef, acteur direct du volet 278.
- D : aeronefledgerkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec scenarios tournes.

### 27728 aeronefplankkit

- Role : Aeronefs de cour : cadre de resultats planifies et revus pour la famille aeronef, acteur direct du volet 278.
- D : aeronefdrillkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec jalons coches.

### 27729 aeronefsealkit

- Role : Aeronefs de cour : registre canonique signe pour la famille aeronef, acteur direct du volet 278.
- D : aeronefplankkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec signature locale.

### 27730 aeronefgatekit

- Role : Aeronefs de cour : porte d acces avec erreurs explicites et reprise a la barre pour la famille aeronef, acteur direct du volet 278.
- D : aeronefsealkit, zenithgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aeronef gagne un mode differentiel avec permissions explicites.

## Lot 2773 (Aiguilles de cadran) (monolithes 27731 a 27740) —

### 27731 aiguillepickkit

- Role : Aiguilles de cadran : echantillonneur selectif pondere pour la famille aiguille, acteur direct du volet 278.
- D : learningkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec poids ajustables.

### 27732 aiguillefoldkit

- Role : Aiguilles de cadran : pliage de cas identiques avec consommation pour la famille aiguille, acteur direct du volet 278.
- D : aiguillepickkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec prises finies.

### 27733 aiguillemarkkit

- Role : Aiguilles de cadran : marqueur et recherche rapide par empreinte pour la famille aiguille, acteur direct du volet 278.
- D : aiguillefoldkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec empreintes stables.

### 27734 aiguilleguardkit

- Role : Aiguilles de cadran : sentinelle a seuils avec reprise mesuree pour la famille aiguille, acteur direct du volet 278.
- D : aiguillemarkkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec escalation encadree.

### 27735 aiguilleledgerkit

- Role : Aiguilles de cadran : etat des evenements horodate pour la famille aiguille, acteur direct du volet 278.
- D : aiguilleguardkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec export nettoye.

### 27736 aiguilledrillkit

- Role : Aiguilles de cadran : exercice complet de bout en bout avec rapport pour la famille aiguille, acteur direct du volet 278.
- D : aiguilleledgerkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec scenarios tournes.

### 27737 aiguilleplankkit

- Role : Aiguilles de cadran : cadre de resultats planifies et revus pour la famille aiguille, acteur direct du volet 278.
- D : aiguilledrillkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec jalons coches.

### 27738 aiguillesealkit

- Role : Aiguilles de cadran : registre canonique signe pour la famille aiguille, acteur direct du volet 278.
- D : aiguilleplankkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec signature locale.

### 27739 aiguillegatekit

- Role : Aiguilles de cadran : porte d acces avec erreurs explicites et reprise a la barre pour la famille aiguille, acteur direct du volet 278.
- D : aiguillesealkit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec permissions explicites.

### 27740 aiguillelogkit

- Role : Aiguilles de cadran : journal avec rotation et lecture rejouable pour la famille aiguille, acteur direct du volet 278.
- D : aiguillegatekit, zigzaglogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aiguille gagne un mode differentiel avec retention parametree.

## Lot 2774 (Aimants de boussole) (monolithes 27741 a 27750) —

### 27741 aimantfoldkit

- Role : Aimants de boussole : pliage de cas identiques avec consommation pour la famille aimant, acteur direct du volet 278.
- D : learningkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec prises finies.

### 27742 aimantmarkkit

- Role : Aimants de boussole : marqueur et recherche rapide par empreinte pour la famille aimant, acteur direct du volet 278.
- D : aimantfoldkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec empreintes stables.

### 27743 aimantguardkit

- Role : Aimants de boussole : sentinelle a seuils avec reprise mesuree pour la famille aimant, acteur direct du volet 278.
- D : aimantmarkkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec escalation encadree.

### 27744 aimantledgerkit

- Role : Aimants de boussole : etat des evenements horodate pour la famille aimant, acteur direct du volet 278.
- D : aimantguardkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec export nettoye.

### 27745 aimantdrillkit

- Role : Aimants de boussole : exercice complet de bout en bout avec rapport pour la famille aimant, acteur direct du volet 278.
- D : aimantledgerkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec scenarios tournes.

### 27746 aimantplankkit

- Role : Aimants de boussole : cadre de resultats planifies et revus pour la famille aimant, acteur direct du volet 278.
- D : aimantdrillkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec jalons coches.

### 27747 aimantsealkit

- Role : Aimants de boussole : registre canonique signe pour la famille aimant, acteur direct du volet 278.
- D : aimantplankkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec signature locale.

### 27748 aimantgatekit

- Role : Aimants de boussole : porte d acces avec erreurs explicites et reprise a la barre pour la famille aimant, acteur direct du volet 278.
- D : aimantsealkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec permissions explicites.

### 27749 aimantlogkit

- Role : Aimants de boussole : journal avec rotation et lecture rejouable pour la famille aimant, acteur direct du volet 278.
- D : aimantgatekit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec retention parametree.

### 27750 aimantpickkit

- Role : Aimants de boussole : echantillonneur selectif pondere pour la famille aimant, acteur direct du volet 278.
- D : aimantlogkit, zingueurpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aimant gagne un mode differentiel avec poids ajustables.

## Lot 2775 (Alizes de trajectoire) (monolithes 27751 a 27760) —

### 27751 alizemarkkit

- Role : Alizes de trajectoire : marqueur et recherche rapide par empreinte pour la famille alize, acteur direct du volet 278.
- D : learningkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec empreintes stables.

### 27752 alizeguardkit

- Role : Alizes de trajectoire : sentinelle a seuils avec reprise mesuree pour la famille alize, acteur direct du volet 278.
- D : alizemarkkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec escalation encadree.

### 27753 alizeledgerkit

- Role : Alizes de trajectoire : etat des evenements horodate pour la famille alize, acteur direct du volet 278.
- D : alizeguardkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec export nettoye.

### 27754 alizedrillkit

- Role : Alizes de trajectoire : exercice complet de bout en bout avec rapport pour la famille alize, acteur direct du volet 278.
- D : alizeledgerkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec scenarios tournes.

### 27755 alizeplankkit

- Role : Alizes de trajectoire : cadre de resultats planifies et revus pour la famille alize, acteur direct du volet 278.
- D : alizedrillkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec jalons coches.

### 27756 alizesealkit

- Role : Alizes de trajectoire : registre canonique signe pour la famille alize, acteur direct du volet 278.
- D : alizeplankkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec signature locale.

### 27757 alizegatekit

- Role : Alizes de trajectoire : porte d acces avec erreurs explicites et reprise a la barre pour la famille alize, acteur direct du volet 278.
- D : alizesealkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec permissions explicites.

### 27758 alizelogkit

- Role : Alizes de trajectoire : journal avec rotation et lecture rejouable pour la famille alize, acteur direct du volet 278.
- D : alizegatekit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec retention parametree.

### 27759 alizepickkit

- Role : Alizes de trajectoire : echantillonneur selectif pondere pour la famille alize, acteur direct du volet 278.
- D : alizelogkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec poids ajustables.

### 27760 alizefoldkit

- Role : Alizes de trajectoire : pliage de cas identiques avec consommation pour la famille alize, acteur direct du volet 278.
- D : alizepickkit, zinniafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alize gagne un mode differentiel avec prises finies.

## Lot 2776 (Amandes de casse) (monolithes 27761 a 27770) —

### 27761 amandeguardkit

- Role : Amandes de casse : sentinelle a seuils avec reprise mesuree pour la famille amande, acteur direct du volet 278.
- D : learningkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec escalation encadree.

### 27762 amandeledgerkit

- Role : Amandes de casse : etat des evenements horodate pour la famille amande, acteur direct du volet 278.
- D : amandeguardkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec export nettoye.

### 27763 amandedrillkit

- Role : Amandes de casse : exercice complet de bout en bout avec rapport pour la famille amande, acteur direct du volet 278.
- D : amandeledgerkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec scenarios tournes.

### 27764 amandeplankkit

- Role : Amandes de casse : cadre de resultats planifies et revus pour la famille amande, acteur direct du volet 278.
- D : amandedrillkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec jalons coches.

### 27765 amandesealkit

- Role : Amandes de casse : registre canonique signe pour la famille amande, acteur direct du volet 278.
- D : amandeplankkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec signature locale.

### 27766 amandegatekit

- Role : Amandes de casse : porte d acces avec erreurs explicites et reprise a la barre pour la famille amande, acteur direct du volet 278.
- D : amandesealkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec permissions explicites.

### 27767 amandelogkit

- Role : Amandes de casse : journal avec rotation et lecture rejouable pour la famille amande, acteur direct du volet 278.
- D : amandegatekit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec retention parametree.

### 27768 amandepickkit

- Role : Amandes de casse : echantillonneur selectif pondere pour la famille amande, acteur direct du volet 278.
- D : amandelogkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec poids ajustables.

### 27769 amandefoldkit

- Role : Amandes de casse : pliage de cas identiques avec consommation pour la famille amande, acteur direct du volet 278.
- D : amandepickkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec prises finies.

### 27770 amandemarkkit

- Role : Amandes de casse : marqueur et recherche rapide par empreinte pour la famille amande, acteur direct du volet 278.
- D : amandefoldkit, zodiacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amande gagne un mode differentiel avec empreintes stables.

## Lot 2777 (Anoraks de gel) (monolithes 27771 a 27780) —

### 27771 anorakledgerkit

- Role : Anoraks de gel : etat des evenements horodate pour la famille anorak, acteur direct du volet 278.
- D : learningkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec export nettoye.

### 27772 anorakdrillkit

- Role : Anoraks de gel : exercice complet de bout en bout avec rapport pour la famille anorak, acteur direct du volet 278.
- D : anorakledgerkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec scenarios tournes.

### 27773 anorakplankkit

- Role : Anoraks de gel : cadre de resultats planifies et revus pour la famille anorak, acteur direct du volet 278.
- D : anorakdrillkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec jalons coches.

### 27774 anoraksealkit

- Role : Anoraks de gel : registre canonique signe pour la famille anorak, acteur direct du volet 278.
- D : anorakplankkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec signature locale.

### 27775 anorakgatekit

- Role : Anoraks de gel : porte d acces avec erreurs explicites et reprise a la barre pour la famille anorak, acteur direct du volet 278.
- D : anoraksealkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec permissions explicites.

### 27776 anoraklogkit

- Role : Anoraks de gel : journal avec rotation et lecture rejouable pour la famille anorak, acteur direct du volet 278.
- D : anorakgatekit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec retention parametree.

### 27777 anorakpickkit

- Role : Anoraks de gel : echantillonneur selectif pondere pour la famille anorak, acteur direct du volet 278.
- D : anoraklogkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec poids ajustables.

### 27778 anorakfoldkit

- Role : Anoraks de gel : pliage de cas identiques avec consommation pour la famille anorak, acteur direct du volet 278.
- D : anorakpickkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec prises finies.

### 27779 anorakmarkkit

- Role : Anoraks de gel : marqueur et recherche rapide par empreinte pour la famille anorak, acteur direct du volet 278.
- D : anorakfoldkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec empreintes stables.

### 27780 anorakguardkit

- Role : Anoraks de gel : sentinelle a seuils avec reprise mesuree pour la famille anorak, acteur direct du volet 278.
- D : anorakmarkkit, zoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille anorak gagne un mode differentiel avec escalation encadree.

## Lot 2778 (Arbaletes de tour de garde) (monolithes 27781 a 27790) —

### 27781 arbaletedrillkit

- Role : Arbaletes de tour de garde : exercice complet de bout en bout avec rapport pour la famille arbalete, acteur direct du volet 278.
- D : learningkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec scenarios tournes.

### 27782 arbaleteplankkit

- Role : Arbaletes de tour de garde : cadre de resultats planifies et revus pour la famille arbalete, acteur direct du volet 278.
- D : arbaletedrillkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec jalons coches.

### 27783 arbaletesealkit

- Role : Arbaletes de tour de garde : registre canonique signe pour la famille arbalete, acteur direct du volet 278.
- D : arbaleteplankkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec signature locale.

### 27784 arbaletegatekit

- Role : Arbaletes de tour de garde : porte d acces avec erreurs explicites et reprise a la barre pour la famille arbalete, acteur direct du volet 278.
- D : arbaletesealkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec permissions explicites.

### 27785 arbaletelogkit

- Role : Arbaletes de tour de garde : journal avec rotation et lecture rejouable pour la famille arbalete, acteur direct du volet 278.
- D : arbaletegatekit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec retention parametree.

### 27786 arbaletepickkit

- Role : Arbaletes de tour de garde : echantillonneur selectif pondere pour la famille arbalete, acteur direct du volet 278.
- D : arbaletelogkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec poids ajustables.

### 27787 arbaletefoldkit

- Role : Arbaletes de tour de garde : pliage de cas identiques avec consommation pour la famille arbalete, acteur direct du volet 278.
- D : arbaletepickkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec prises finies.

### 27788 arbaletemarkkit

- Role : Arbaletes de tour de garde : marqueur et recherche rapide par empreinte pour la famille arbalete, acteur direct du volet 278.
- D : arbaletefoldkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec empreintes stables.

### 27789 arbaleteguardkit

- Role : Arbaletes de tour de garde : sentinelle a seuils avec reprise mesuree pour la famille arbalete, acteur direct du volet 278.
- D : arbaletemarkkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec escalation encadree.

### 27790 arbaleteledgerkit

- Role : Arbaletes de tour de garde : etat des evenements horodate pour la famille arbalete, acteur direct du volet 278.
- D : arbaleteguardkit, zoologieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille arbalete gagne un mode differentiel avec export nettoye.

## Lot 2779 (Archets de violon) (monolithes 27791 a 27800) —

### 27791 archetplankkit

- Role : Archets de violon : cadre de resultats planifies et revus pour la famille archet, acteur direct du volet 278.
- D : learningkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec jalons coches.

### 27792 archetsealkit

- Role : Archets de violon : registre canonique signe pour la famille archet, acteur direct du volet 278.
- D : archetplankkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec signature locale.

### 27793 archetgatekit

- Role : Archets de violon : porte d acces avec erreurs explicites et reprise a la barre pour la famille archet, acteur direct du volet 278.
- D : archetsealkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec permissions explicites.

### 27794 archetlogkit

- Role : Archets de violon : journal avec rotation et lecture rejouable pour la famille archet, acteur direct du volet 278.
- D : archetgatekit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec retention parametree.

### 27795 archetpickkit

- Role : Archets de violon : echantillonneur selectif pondere pour la famille archet, acteur direct du volet 278.
- D : archetlogkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec poids ajustables.

### 27796 archetfoldkit

- Role : Archets de violon : pliage de cas identiques avec consommation pour la famille archet, acteur direct du volet 278.
- D : archetpickkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec prises finies.

### 27797 archetmarkkit

- Role : Archets de violon : marqueur et recherche rapide par empreinte pour la famille archet, acteur direct du volet 278.
- D : archetfoldkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec empreintes stables.

### 27798 archetguardkit

- Role : Archets de violon : sentinelle a seuils avec reprise mesuree pour la famille archet, acteur direct du volet 278.
- D : archetmarkkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec escalation encadree.

### 27799 archetledgerkit

- Role : Archets de violon : etat des evenements horodate pour la famille archet, acteur direct du volet 278.
- D : archetguardkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aimant, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec export nettoye.

### 27800 archetdrillkit

- Role : Archets de violon : exercice complet de bout en bout avec rapport pour la famille archet, acteur direct du volet 278.
- D : archetledgerkit, zouavedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aimant, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille archet gagne un mode differentiel avec scenarios tournes.  
Fin du volet 278 (27701 a 27800).