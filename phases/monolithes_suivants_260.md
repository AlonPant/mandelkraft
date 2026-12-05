# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 260 (25901 a 26000)

Volet 260 : 100 monolithes numerotes de 25901 a 26000, dependances et noms verifies mecaniquement contre les volets 1 a 259 (volets 1 a 259), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 259, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26000.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 259 issus des canvases livres, ranges de 2590 a 2600 avec rappel des volets 1 a 259 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

quignon|Quignons de croute  
quille|Quilles de guindeau  
rabot|Rabots de menuisier  
raccord|Raccords de tuyauterie  
radeau|Radeaux de traverse  
rasoir|Rasoirs de barbier  
rosee|Rosees de matin  
ravin|Ravins de causse  
rayon|Rayons de miel  
recif|Recifs de corail

## Lot 2590 (Quignons de croute) (monolithes 25901 a 25910) —

### 25901 quignonsealkit

- Role : Quignons de croute : registre canonique signe pour la famille quignon, acteur direct du volet 260.
- D : learningkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec signature locale.

### 25902 quignongatekit

- Role : Quignons de croute : porte d acces avec erreurs explicites et reprise a la barre pour la famille quignon, acteur direct du volet 260.
- D : quignonsealkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec permissions explicites.

### 25903 quignonlogkit

- Role : Quignons de croute : journal avec rotation et lecture rejouable pour la famille quignon, acteur direct du volet 260.
- D : quignongatekit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec retention parametree.

### 25904 quignonpickkit

- Role : Quignons de croute : echantillonneur selectif pondere pour la famille quignon, acteur direct du volet 260.
- D : quignonlogkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec poids ajustables.

### 25905 quignonfoldkit

- Role : Quignons de croute : pliage de cas identiques avec consommation pour la famille quignon, acteur direct du volet 260.
- D : quignonpickkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec prises finies.

### 25906 quignonmarkkit

- Role : Quignons de croute : marqueur et recherche rapide par empreinte pour la famille quignon, acteur direct du volet 260.
- D : quignonfoldkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec empreintes stables.

### 25907 quignonguardkit

- Role : Quignons de croute : sentinelle a seuils avec reprise mesuree pour la famille quignon, acteur direct du volet 260.
- D : quignonmarkkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec escalation encadree.

### 25908 quignonledgerkit

- Role : Quignons de croute : etat des evenements horodate pour la famille quignon, acteur direct du volet 260.
- D : quignonguardkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec export nettoye.

### 25909 quignondrillkit

- Role : Quignons de croute : exercice complet de bout en bout avec rapport pour la famille quignon, acteur direct du volet 260.
- D : quignonledgerkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec scenarios tournes.

### 25910 quignonplankkit

- Role : Quignons de croute : cadre de resultats planifies et revus pour la famille quignon, acteur direct du volet 260.
- D : quignondrillkit, primeursplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quignon gagne un mode differentiel avec jalons coches.

## Lot 2591 (Quilles de guindeau) (monolithes 25911 a 25920) —

### 25911 quillegatekit

- Role : Quilles de guindeau : porte d acces avec erreurs explicites et reprise a la barre pour la famille quille, acteur direct du volet 260.
- D : learningkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec permissions explicites.

### 25912 quillelogkit

- Role : Quilles de guindeau : journal avec rotation et lecture rejouable pour la famille quille, acteur direct du volet 260.
- D : quillegatekit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec retention parametree.

### 25913 quillepickkit

- Role : Quilles de guindeau : echantillonneur selectif pondere pour la famille quille, acteur direct du volet 260.
- D : quillelogkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec poids ajustables.

### 25914 quillefoldkit

- Role : Quilles de guindeau : pliage de cas identiques avec consommation pour la famille quille, acteur direct du volet 260.
- D : quillepickkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec prises finies.

### 25915 quillemarkkit

- Role : Quilles de guindeau : marqueur et recherche rapide par empreinte pour la famille quille, acteur direct du volet 260.
- D : quillefoldkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec empreintes stables.

### 25916 quilleguardkit

- Role : Quilles de guindeau : sentinelle a seuils avec reprise mesuree pour la famille quille, acteur direct du volet 260.
- D : quillemarkkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec escalation encadree.

### 25917 quilleledgerkit

- Role : Quilles de guindeau : etat des evenements horodate pour la famille quille, acteur direct du volet 260.
- D : quilleguardkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec export nettoye.

### 25918 quilledrillkit

- Role : Quilles de guindeau : exercice complet de bout en bout avec rapport pour la famille quille, acteur direct du volet 260.
- D : quilleledgerkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec scenarios tournes.

### 25919 quilleplankkit

- Role : Quilles de guindeau : cadre de resultats planifies et revus pour la famille quille, acteur direct du volet 260.
- D : quilledrillkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec jalons coches.

### 25920 quillesealkit

- Role : Quilles de guindeau : registre canonique signe pour la famille quille, acteur direct du volet 260.
- D : quilleplankkit, prismesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quille gagne un mode differentiel avec signature locale.

## Lot 2592 (Rabots de menuisier) (monolithes 25921 a 25930) —

### 25921 rabotlogkit

- Role : Rabots de menuisier : journal avec rotation et lecture rejouable pour la famille rabot, acteur direct du volet 260.
- D : learningkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec retention parametree.

### 25922 rabotpickkit

- Role : Rabots de menuisier : echantillonneur selectif pondere pour la famille rabot, acteur direct du volet 260.
- D : rabotlogkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec poids ajustables.

### 25923 rabotfoldkit

- Role : Rabots de menuisier : pliage de cas identiques avec consommation pour la famille rabot, acteur direct du volet 260.
- D : rabotpickkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec prises finies.

### 25924 rabotmarkkit

- Role : Rabots de menuisier : marqueur et recherche rapide par empreinte pour la famille rabot, acteur direct du volet 260.
- D : rabotfoldkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec empreintes stables.

### 25925 rabotguardkit

- Role : Rabots de menuisier : sentinelle a seuils avec reprise mesuree pour la famille rabot, acteur direct du volet 260.
- D : rabotmarkkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec escalation encadree.

### 25926 rabotledgerkit

- Role : Rabots de menuisier : etat des evenements horodate pour la famille rabot, acteur direct du volet 260.
- D : rabotguardkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec export nettoye.

### 25927 rabotdrillkit

- Role : Rabots de menuisier : exercice complet de bout en bout avec rapport pour la famille rabot, acteur direct du volet 260.
- D : rabotledgerkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec scenarios tournes.

### 25928 rabotplankkit

- Role : Rabots de menuisier : cadre de resultats planifies et revus pour la famille rabot, acteur direct du volet 260.
- D : rabotdrillkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec jalons coches.

### 25929 rabotsealkit

- Role : Rabots de menuisier : registre canonique signe pour la famille rabot, acteur direct du volet 260.
- D : rabotplankkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec signature locale.

### 25930 rabotgatekit

- Role : Rabots de menuisier : porte d acces avec erreurs explicites et reprise a la barre pour la famille rabot, acteur direct du volet 260.
- D : rabotsealkit, promenoirgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rabot gagne un mode differentiel avec permissions explicites.

## Lot 2593 (Raccords de tuyauterie) (monolithes 25931 a 25940) —

### 25931 raccordpickkit

- Role : Raccords de tuyauterie : echantillonneur selectif pondere pour la famille raccord, acteur direct du volet 260.
- D : learningkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec poids ajustables.

### 25932 raccordfoldkit

- Role : Raccords de tuyauterie : pliage de cas identiques avec consommation pour la famille raccord, acteur direct du volet 260.
- D : raccordpickkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec prises finies.

### 25933 raccordmarkkit

- Role : Raccords de tuyauterie : marqueur et recherche rapide par empreinte pour la famille raccord, acteur direct du volet 260.
- D : raccordfoldkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec empreintes stables.

### 25934 raccordguardkit

- Role : Raccords de tuyauterie : sentinelle a seuils avec reprise mesuree pour la famille raccord, acteur direct du volet 260.
- D : raccordmarkkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec escalation encadree.

### 25935 raccordledgerkit

- Role : Raccords de tuyauterie : etat des evenements horodate pour la famille raccord, acteur direct du volet 260.
- D : raccordguardkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec export nettoye.

### 25936 raccorddrillkit

- Role : Raccords de tuyauterie : exercice complet de bout en bout avec rapport pour la famille raccord, acteur direct du volet 260.
- D : raccordledgerkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec scenarios tournes.

### 25937 raccordplankkit

- Role : Raccords de tuyauterie : cadre de resultats planifies et revus pour la famille raccord, acteur direct du volet 260.
- D : raccorddrillkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec jalons coches.

### 25938 raccordsealkit

- Role : Raccords de tuyauterie : registre canonique signe pour la famille raccord, acteur direct du volet 260.
- D : raccordplankkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec signature locale.

### 25939 raccordgatekit

- Role : Raccords de tuyauterie : porte d acces avec erreurs explicites et reprise a la barre pour la famille raccord, acteur direct du volet 260.
- D : raccordsealkit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec permissions explicites.

### 25940 raccordlogkit

- Role : Raccords de tuyauterie : journal avec rotation et lecture rejouable pour la famille raccord, acteur direct du volet 260.
- D : raccordgatekit, pulpelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raccord gagne un mode differentiel avec retention parametree.

## Lot 2594 (Radeaux de traverse) (monolithes 25941 a 25950) —

### 25941 radeaufoldkit

- Role : Radeaux de traverse : pliage de cas identiques avec consommation pour la famille radeau, acteur direct du volet 260.
- D : learningkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec prises finies.

### 25942 radeaumarkkit

- Role : Radeaux de traverse : marqueur et recherche rapide par empreinte pour la famille radeau, acteur direct du volet 260.
- D : radeaufoldkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec empreintes stables.

### 25943 radeauguardkit

- Role : Radeaux de traverse : sentinelle a seuils avec reprise mesuree pour la famille radeau, acteur direct du volet 260.
- D : radeaumarkkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec escalation encadree.

### 25944 radeauledgerkit

- Role : Radeaux de traverse : etat des evenements horodate pour la famille radeau, acteur direct du volet 260.
- D : radeauguardkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec export nettoye.

### 25945 radeaudrillkit

- Role : Radeaux de traverse : exercice complet de bout en bout avec rapport pour la famille radeau, acteur direct du volet 260.
- D : radeauledgerkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec scenarios tournes.

### 25946 radeauplankkit

- Role : Radeaux de traverse : cadre de resultats planifies et revus pour la famille radeau, acteur direct du volet 260.
- D : radeaudrillkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec jalons coches.

### 25947 radeausealkit

- Role : Radeaux de traverse : registre canonique signe pour la famille radeau, acteur direct du volet 260.
- D : radeauplankkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec signature locale.

### 25948 radeaugatekit

- Role : Radeaux de traverse : porte d acces avec erreurs explicites et reprise a la barre pour la famille radeau, acteur direct du volet 260.
- D : radeausealkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec permissions explicites.

### 25949 radeaulogkit

- Role : Radeaux de traverse : journal avec rotation et lecture rejouable pour la famille radeau, acteur direct du volet 260.
- D : radeaugatekit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec retention parametree.

### 25950 radeaupickkit

- Role : Radeaux de traverse : echantillonneur selectif pondere pour la famille radeau, acteur direct du volet 260.
- D : radeaulogkit, purgepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille radeau gagne un mode differentiel avec poids ajustables.

## Lot 2595 (Rasoirs de barbier) (monolithes 25951 a 25960) —

### 25951 rasoirmarkkit

- Role : Rasoirs de barbier : marqueur et recherche rapide par empreinte pour la famille rasoir, acteur direct du volet 260.
- D : learningkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec empreintes stables.

### 25952 rasoirguardkit

- Role : Rasoirs de barbier : sentinelle a seuils avec reprise mesuree pour la famille rasoir, acteur direct du volet 260.
- D : rasoirmarkkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec escalation encadree.

### 25953 rasoirledgerkit

- Role : Rasoirs de barbier : etat des evenements horodate pour la famille rasoir, acteur direct du volet 260.
- D : rasoirguardkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec export nettoye.

### 25954 rasoirdrillkit

- Role : Rasoirs de barbier : exercice complet de bout en bout avec rapport pour la famille rasoir, acteur direct du volet 260.
- D : rasoirledgerkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec scenarios tournes.

### 25955 rasoirplankkit

- Role : Rasoirs de barbier : cadre de resultats planifies et revus pour la famille rasoir, acteur direct du volet 260.
- D : rasoirdrillkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec jalons coches.

### 25956 rasoirsealkit

- Role : Rasoirs de barbier : registre canonique signe pour la famille rasoir, acteur direct du volet 260.
- D : rasoirplankkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec signature locale.

### 25957 rasoirgatekit

- Role : Rasoirs de barbier : porte d acces avec erreurs explicites et reprise a la barre pour la famille rasoir, acteur direct du volet 260.
- D : rasoirsealkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec permissions explicites.

### 25958 rasoirlogkit

- Role : Rasoirs de barbier : journal avec rotation et lecture rejouable pour la famille rasoir, acteur direct du volet 260.
- D : rasoirgatekit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec retention parametree.

### 25959 rasoirpickkit

- Role : Rasoirs de barbier : echantillonneur selectif pondere pour la famille rasoir, acteur direct du volet 260.
- D : rasoirlogkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec poids ajustables.

### 25960 rasoirfoldkit

- Role : Rasoirs de barbier : pliage de cas identiques avec consommation pour la famille rasoir, acteur direct du volet 260.
- D : rasoirpickkit, quadrillagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rasoir gagne un mode differentiel avec prises finies.

## Lot 2596 (Rosees de matin) (monolithes 25961 a 25970) —

### 25961 roseeguardkit

- Role : Rosees de matin : sentinelle a seuils avec reprise mesuree pour la famille rosee, acteur direct du volet 260.
- D : learningkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec escalation encadree.

### 25962 roseeledgerkit

- Role : Rosees de matin : etat des evenements horodate pour la famille rosee, acteur direct du volet 260.
- D : roseeguardkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec export nettoye.

### 25963 roseedrillkit

- Role : Rosees de matin : exercice complet de bout en bout avec rapport pour la famille rosee, acteur direct du volet 260.
- D : roseeledgerkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec scenarios tournes.

### 25964 roseeplankkit

- Role : Rosees de matin : cadre de resultats planifies et revus pour la famille rosee, acteur direct du volet 260.
- D : roseedrillkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec jalons coches.

### 25965 roseesealkit

- Role : Rosees de matin : registre canonique signe pour la famille rosee, acteur direct du volet 260.
- D : roseeplankkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec signature locale.

### 25966 roseegatekit

- Role : Rosees de matin : porte d acces avec erreurs explicites et reprise a la barre pour la famille rosee, acteur direct du volet 260.
- D : roseesealkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec permissions explicites.

### 25967 roseelogkit

- Role : Rosees de matin : journal avec rotation et lecture rejouable pour la famille rosee, acteur direct du volet 260.
- D : roseegatekit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec retention parametree.

### 25968 roseepickkit

- Role : Rosees de matin : echantillonneur selectif pondere pour la famille rosee, acteur direct du volet 260.
- D : roseelogkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec poids ajustables.

### 25969 roseefoldkit

- Role : Rosees de matin : pliage de cas identiques avec consommation pour la famille rosee, acteur direct du volet 260.
- D : roseepickkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec prises finies.

### 25970 roseemarkkit

- Role : Rosees de matin : marqueur et recherche rapide par empreinte pour la famille rosee, acteur direct du volet 260.
- D : roseefoldkit, quartiermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rosee gagne un mode differentiel avec empreintes stables.

## Lot 2597 (Ravins de causse) (monolithes 25971 a 25980) —

### 25971 ravinledgerkit

- Role : Ravins de causse : etat des evenements horodate pour la famille ravin, acteur direct du volet 260.
- D : learningkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec export nettoye.

### 25972 ravindrillkit

- Role : Ravins de causse : exercice complet de bout en bout avec rapport pour la famille ravin, acteur direct du volet 260.
- D : ravinledgerkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec scenarios tournes.

### 25973 ravinplankkit

- Role : Ravins de causse : cadre de resultats planifies et revus pour la famille ravin, acteur direct du volet 260.
- D : ravindrillkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec jalons coches.

### 25974 ravinsealkit

- Role : Ravins de causse : registre canonique signe pour la famille ravin, acteur direct du volet 260.
- D : ravinplankkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec signature locale.

### 25975 ravingatekit

- Role : Ravins de causse : porte d acces avec erreurs explicites et reprise a la barre pour la famille ravin, acteur direct du volet 260.
- D : ravinsealkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec permissions explicites.

### 25976 ravinlogkit

- Role : Ravins de causse : journal avec rotation et lecture rejouable pour la famille ravin, acteur direct du volet 260.
- D : ravingatekit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec retention parametree.

### 25977 ravinpickkit

- Role : Ravins de causse : echantillonneur selectif pondere pour la famille ravin, acteur direct du volet 260.
- D : ravinlogkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec poids ajustables.

### 25978 ravinfoldkit

- Role : Ravins de causse : pliage de cas identiques avec consommation pour la famille ravin, acteur direct du volet 260.
- D : ravinpickkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec prises finies.

### 25979 ravinmarkkit

- Role : Ravins de causse : marqueur et recherche rapide par empreinte pour la famille ravin, acteur direct du volet 260.
- D : ravinfoldkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec empreintes stables.

### 25980 ravinguardkit

- Role : Ravins de causse : sentinelle a seuils avec reprise mesuree pour la famille ravin, acteur direct du volet 260.
- D : ravinmarkkit, quartzguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ravin gagne un mode differentiel avec escalation encadree.

## Lot 2598 (Rayons de miel) (monolithes 25981 a 25990) —

### 25981 rayondrillkit

- Role : Rayons de miel : exercice complet de bout en bout avec rapport pour la famille rayon, acteur direct du volet 260.
- D : learningkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec scenarios tournes.

### 25982 rayonplankkit

- Role : Rayons de miel : cadre de resultats planifies et revus pour la famille rayon, acteur direct du volet 260.
- D : rayondrillkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec jalons coches.

### 25983 rayonsealkit

- Role : Rayons de miel : registre canonique signe pour la famille rayon, acteur direct du volet 260.
- D : rayonplankkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec signature locale.

### 25984 rayongatekit

- Role : Rayons de miel : porte d acces avec erreurs explicites et reprise a la barre pour la famille rayon, acteur direct du volet 260.
- D : rayonsealkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec permissions explicites.

### 25985 rayonlogkit

- Role : Rayons de miel : journal avec rotation et lecture rejouable pour la famille rayon, acteur direct du volet 260.
- D : rayongatekit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec retention parametree.

### 25986 rayonpickkit

- Role : Rayons de miel : echantillonneur selectif pondere pour la famille rayon, acteur direct du volet 260.
- D : rayonlogkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec poids ajustables.

### 25987 rayonfoldkit

- Role : Rayons de miel : pliage de cas identiques avec consommation pour la famille rayon, acteur direct du volet 260.
- D : rayonpickkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec prises finies.

### 25988 rayonmarkkit

- Role : Rayons de miel : marqueur et recherche rapide par empreinte pour la famille rayon, acteur direct du volet 260.
- D : rayonfoldkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec empreintes stables.

### 25989 rayonguardkit

- Role : Rayons de miel : sentinelle a seuils avec reprise mesuree pour la famille rayon, acteur direct du volet 260.
- D : rayonmarkkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec escalation encadree.

### 25990 rayonledgerkit

- Role : Rayons de miel : etat des evenements horodate pour la famille rayon, acteur direct du volet 260.
- D : rayonguardkit, quenouilleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rayon gagne un mode differentiel avec export nettoye.

## Lot 2599 (Recifs de corail) (monolithes 25991 a 26000) —

### 25991 recifplankkit

- Role : Recifs de corail : cadre de resultats planifies et revus pour la famille recif, acteur direct du volet 260.
- D : learningkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec jalons coches.

### 25992 recifsealkit

- Role : Recifs de corail : registre canonique signe pour la famille recif, acteur direct du volet 260.
- D : recifplankkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec signature locale.

### 25993 recifgatekit

- Role : Recifs de corail : porte d acces avec erreurs explicites et reprise a la barre pour la famille recif, acteur direct du volet 260.
- D : recifsealkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec permissions explicites.

### 25994 reciflogkit

- Role : Recifs de corail : journal avec rotation et lecture rejouable pour la famille recif, acteur direct du volet 260.
- D : recifgatekit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec retention parametree.

### 25995 recifpickkit

- Role : Recifs de corail : echantillonneur selectif pondere pour la famille recif, acteur direct du volet 260.
- D : reciflogkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec poids ajustables.

### 25996 reciffoldkit

- Role : Recifs de corail : pliage de cas identiques avec consommation pour la famille recif, acteur direct du volet 260.
- D : recifpickkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec prises finies.

### 25997 recifmarkkit

- Role : Recifs de corail : marqueur et recherche rapide par empreinte pour la famille recif, acteur direct du volet 260.
- D : reciffoldkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec empreintes stables.

### 25998 recifguardkit

- Role : Recifs de corail : sentinelle a seuils avec reprise mesuree pour la famille recif, acteur direct du volet 260.
- D : recifmarkkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec escalation encadree.

### 25999 recifledgerkit

- Role : Recifs de corail : etat des evenements horodate pour la famille recif, acteur direct du volet 260.
- D : recifguardkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec export nettoye.

### 26000 recifdrillkit

- Role : Recifs de corail : exercice complet de bout en bout avec rapport pour la famille recif, acteur direct du volet 260.
- D : recifledgerkit, quetschedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille recif gagne un mode differentiel avec scenarios tournes.  
Fin du volet 260 (25901 a 26000).