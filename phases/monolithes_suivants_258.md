# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 258 (25701 a 25800)

Volet 258 : 100 monolithes numerotes de 25701 a 25800, dependances et noms verifies mecaniquement contre les volets 1 a 257 (volets 1 a 257), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 257, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25800.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 257 issus des canvases livres, ranges de 2570 a 2580 avec rappel des volets 1 a 257 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

potence|Potences de bras  
poterie|Poteries de tour  
poulailler|Poulaillers de cour  
poulie|Poulies de puits  
poupe|Poupes de chaloupe  
poupon|Poupons de figurine  
pourpre|Pourpres de cardinal  
prairie|Prairies de fauche  
pralin|Pralins de chocolaterie  
prieure|Prieures de chapitre

## Lot 2570 (Potences de bras) (monolithes 25701 a 25710) —

### 25701 potencesealkit

- Role : Potences de bras : registre canonique signe pour la famille potence, acteur direct du volet 258.
- D : learningkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec signature locale.

### 25702 potencegatekit

- Role : Potences de bras : porte d acces avec erreurs explicites et reprise a la barre pour la famille potence, acteur direct du volet 258.
- D : potencesealkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec permissions explicites.

### 25703 potencelogkit

- Role : Potences de bras : journal avec rotation et lecture rejouable pour la famille potence, acteur direct du volet 258.
- D : potencegatekit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec retention parametree.

### 25704 potencepickkit

- Role : Potences de bras : echantillonneur selectif pondere pour la famille potence, acteur direct du volet 258.
- D : potencelogkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec poids ajustables.

### 25705 potencefoldkit

- Role : Potences de bras : pliage de cas identiques avec consommation pour la famille potence, acteur direct du volet 258.
- D : potencepickkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec prises finies.

### 25706 potencemarkkit

- Role : Potences de bras : marqueur et recherche rapide par empreinte pour la famille potence, acteur direct du volet 258.
- D : potencefoldkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec empreintes stables.

### 25707 potenceguardkit

- Role : Potences de bras : sentinelle a seuils avec reprise mesuree pour la famille potence, acteur direct du volet 258.
- D : potencemarkkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec escalation encadree.

### 25708 potenceledgerkit

- Role : Potences de bras : etat des evenements horodate pour la famille potence, acteur direct du volet 258.
- D : potenceguardkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec export nettoye.

### 25709 potencedrillkit

- Role : Potences de bras : exercice complet de bout en bout avec rapport pour la famille potence, acteur direct du volet 258.
- D : potenceledgerkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec scenarios tournes.

### 25710 potenceplankkit

- Role : Potences de bras : cadre de resultats planifies et revus pour la famille potence, acteur direct du volet 258.
- D : potencedrillkit, pitonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potence gagne un mode differentiel avec jalons coches.

## Lot 2571 (Poteries de tour) (monolithes 25711 a 25720) —

### 25711 poteriegatekit

- Role : Poteries de tour : porte d acces avec erreurs explicites et reprise a la barre pour la famille poterie, acteur direct du volet 258.
- D : learningkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec permissions explicites.

### 25712 poterielogkit

- Role : Poteries de tour : journal avec rotation et lecture rejouable pour la famille poterie, acteur direct du volet 258.
- D : poteriegatekit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec retention parametree.

### 25713 poteriepickkit

- Role : Poteries de tour : echantillonneur selectif pondere pour la famille poterie, acteur direct du volet 258.
- D : poterielogkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec poids ajustables.

### 25714 poteriefoldkit

- Role : Poteries de tour : pliage de cas identiques avec consommation pour la famille poterie, acteur direct du volet 258.
- D : poteriepickkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec prises finies.

### 25715 poteriemarkkit

- Role : Poteries de tour : marqueur et recherche rapide par empreinte pour la famille poterie, acteur direct du volet 258.
- D : poteriefoldkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec empreintes stables.

### 25716 poterieguardkit

- Role : Poteries de tour : sentinelle a seuils avec reprise mesuree pour la famille poterie, acteur direct du volet 258.
- D : poteriemarkkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec escalation encadree.

### 25717 poterieledgerkit

- Role : Poteries de tour : etat des evenements horodate pour la famille poterie, acteur direct du volet 258.
- D : poterieguardkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec export nettoye.

### 25718 poteriedrillkit

- Role : Poteries de tour : exercice complet de bout en bout avec rapport pour la famille poterie, acteur direct du volet 258.
- D : poterieledgerkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec scenarios tournes.

### 25719 poterieplankkit

- Role : Poteries de tour : cadre de resultats planifies et revus pour la famille poterie, acteur direct du volet 258.
- D : poteriedrillkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec jalons coches.

### 25720 poteriesealkit

- Role : Poteries de tour : registre canonique signe pour la famille poterie, acteur direct du volet 258.
- D : poterieplankkit, plombsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poterie gagne un mode differentiel avec signature locale.

## Lot 2572 (Poulaillers de cour) (monolithes 25721 a 25730) —

### 25721 poulaillerlogkit

- Role : Poulaillers de cour : journal avec rotation et lecture rejouable pour la famille poulailler, acteur direct du volet 258.
- D : learningkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec retention parametree.

### 25722 poulaillerpickkit

- Role : Poulaillers de cour : echantillonneur selectif pondere pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerlogkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec poids ajustables.

### 25723 poulaillerfoldkit

- Role : Poulaillers de cour : pliage de cas identiques avec consommation pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerpickkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec prises finies.

### 25724 poulaillermarkkit

- Role : Poulaillers de cour : marqueur et recherche rapide par empreinte pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerfoldkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec empreintes stables.

### 25725 poulaillerguardkit

- Role : Poulaillers de cour : sentinelle a seuils avec reprise mesuree pour la famille poulailler, acteur direct du volet 258.
- D : poulaillermarkkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec escalation encadree.

### 25726 poulaillerledgerkit

- Role : Poulaillers de cour : etat des evenements horodate pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerguardkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec export nettoye.

### 25727 poulaillerdrillkit

- Role : Poulaillers de cour : exercice complet de bout en bout avec rapport pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerledgerkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec scenarios tournes.

### 25728 poulaillerplankkit

- Role : Poulaillers de cour : cadre de resultats planifies et revus pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerdrillkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec jalons coches.

### 25729 poulaillersealkit

- Role : Poulaillers de cour : registre canonique signe pour la famille poulailler, acteur direct du volet 258.
- D : poulaillerplankkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec signature locale.

### 25730 poulaillergatekit

- Role : Poulaillers de cour : porte d acces avec erreurs explicites et reprise a la barre pour la famille poulailler, acteur direct du volet 258.
- D : poulaillersealkit, pointegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulailler gagne un mode differentiel avec permissions explicites.

## Lot 2573 (Poulies de puits) (monolithes 25731 a 25740) —

### 25731 pouliepickkit

- Role : Poulies de puits : echantillonneur selectif pondere pour la famille poulie, acteur direct du volet 258.
- D : learningkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec poids ajustables.

### 25732 pouliefoldkit

- Role : Poulies de puits : pliage de cas identiques avec consommation pour la famille poulie, acteur direct du volet 258.
- D : pouliepickkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec prises finies.

### 25733 pouliemarkkit

- Role : Poulies de puits : marqueur et recherche rapide par empreinte pour la famille poulie, acteur direct du volet 258.
- D : pouliefoldkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec empreintes stables.

### 25734 poulieguardkit

- Role : Poulies de puits : sentinelle a seuils avec reprise mesuree pour la famille poulie, acteur direct du volet 258.
- D : pouliemarkkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec escalation encadree.

### 25735 poulieledgerkit

- Role : Poulies de puits : etat des evenements horodate pour la famille poulie, acteur direct du volet 258.
- D : poulieguardkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec export nettoye.

### 25736 pouliedrillkit

- Role : Poulies de puits : exercice complet de bout en bout avec rapport pour la famille poulie, acteur direct du volet 258.
- D : poulieledgerkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec scenarios tournes.

### 25737 poulieplankkit

- Role : Poulies de puits : cadre de resultats planifies et revus pour la famille poulie, acteur direct du volet 258.
- D : pouliedrillkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec jalons coches.

### 25738 pouliesealkit

- Role : Poulies de puits : registre canonique signe pour la famille poulie, acteur direct du volet 258.
- D : poulieplankkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec signature locale.

### 25739 pouliegatekit

- Role : Poulies de puits : porte d acces avec erreurs explicites et reprise a la barre pour la famille poulie, acteur direct du volet 258.
- D : pouliesealkit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec permissions explicites.

### 25740 poulielogkit

- Role : Poulies de puits : journal avec rotation et lecture rejouable pour la famille poulie, acteur direct du volet 258.
- D : pouliegatekit, poissonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poulie gagne un mode differentiel avec retention parametree.

## Lot 2574 (Poupes de chaloupe) (monolithes 25741 a 25750) —

### 25741 poupefoldkit

- Role : Poupes de chaloupe : pliage de cas identiques avec consommation pour la famille poupe, acteur direct du volet 258.
- D : learningkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec prises finies.

### 25742 poupemarkkit

- Role : Poupes de chaloupe : marqueur et recherche rapide par empreinte pour la famille poupe, acteur direct du volet 258.
- D : poupefoldkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec empreintes stables.

### 25743 poupeguardkit

- Role : Poupes de chaloupe : sentinelle a seuils avec reprise mesuree pour la famille poupe, acteur direct du volet 258.
- D : poupemarkkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec escalation encadree.

### 25744 poupeledgerkit

- Role : Poupes de chaloupe : etat des evenements horodate pour la famille poupe, acteur direct du volet 258.
- D : poupeguardkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec export nettoye.

### 25745 poupedrillkit

- Role : Poupes de chaloupe : exercice complet de bout en bout avec rapport pour la famille poupe, acteur direct du volet 258.
- D : poupeledgerkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec scenarios tournes.

### 25746 poupeplankkit

- Role : Poupes de chaloupe : cadre de resultats planifies et revus pour la famille poupe, acteur direct du volet 258.
- D : poupedrillkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec jalons coches.

### 25747 poupesealkit

- Role : Poupes de chaloupe : registre canonique signe pour la famille poupe, acteur direct du volet 258.
- D : poupeplankkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec signature locale.

### 25748 poupegatekit

- Role : Poupes de chaloupe : porte d acces avec erreurs explicites et reprise a la barre pour la famille poupe, acteur direct du volet 258.
- D : poupesealkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec permissions explicites.

### 25749 poupelogkit

- Role : Poupes de chaloupe : journal avec rotation et lecture rejouable pour la famille poupe, acteur direct du volet 258.
- D : poupegatekit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec retention parametree.

### 25750 poupepickkit

- Role : Poupes de chaloupe : echantillonneur selectif pondere pour la famille poupe, acteur direct du volet 258.
- D : poupelogkit, portagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupe gagne un mode differentiel avec poids ajustables.

## Lot 2575 (Poupons de figurine) (monolithes 25751 a 25760) —

### 25751 pouponmarkkit

- Role : Poupons de figurine : marqueur et recherche rapide par empreinte pour la famille poupon, acteur direct du volet 258.
- D : learningkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec empreintes stables.

### 25752 pouponguardkit

- Role : Poupons de figurine : sentinelle a seuils avec reprise mesuree pour la famille poupon, acteur direct du volet 258.
- D : pouponmarkkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec escalation encadree.

### 25753 pouponledgerkit

- Role : Poupons de figurine : etat des evenements horodate pour la famille poupon, acteur direct du volet 258.
- D : pouponguardkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec export nettoye.

### 25754 poupondrillkit

- Role : Poupons de figurine : exercice complet de bout en bout avec rapport pour la famille poupon, acteur direct du volet 258.
- D : pouponledgerkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec scenarios tournes.

### 25755 pouponplankkit

- Role : Poupons de figurine : cadre de resultats planifies et revus pour la famille poupon, acteur direct du volet 258.
- D : poupondrillkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec jalons coches.

### 25756 pouponsealkit

- Role : Poupons de figurine : registre canonique signe pour la famille poupon, acteur direct du volet 258.
- D : pouponplankkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec signature locale.

### 25757 poupongatekit

- Role : Poupons de figurine : porte d acces avec erreurs explicites et reprise a la barre pour la famille poupon, acteur direct du volet 258.
- D : pouponsealkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec permissions explicites.

### 25758 pouponlogkit

- Role : Poupons de figurine : journal avec rotation et lecture rejouable pour la famille poupon, acteur direct du volet 258.
- D : poupongatekit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec retention parametree.

### 25759 pouponpickkit

- Role : Poupons de figurine : echantillonneur selectif pondere pour la famille poupon, acteur direct du volet 258.
- D : pouponlogkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec poids ajustables.

### 25760 pouponfoldkit

- Role : Poupons de figurine : pliage de cas identiques avec consommation pour la famille poupon, acteur direct du volet 258.
- D : pouponpickkit, portailfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poupon gagne un mode differentiel avec prises finies.

## Lot 2576 (Pourpres de cardinal) (monolithes 25761 a 25770) —

### 25761 pourpreguardkit

- Role : Pourpres de cardinal : sentinelle a seuils avec reprise mesuree pour la famille pourpre, acteur direct du volet 258.
- D : learningkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec escalation encadree.

### 25762 pourpreledgerkit

- Role : Pourpres de cardinal : etat des evenements horodate pour la famille pourpre, acteur direct du volet 258.
- D : pourpreguardkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec export nettoye.

### 25763 pourpredrillkit

- Role : Pourpres de cardinal : exercice complet de bout en bout avec rapport pour la famille pourpre, acteur direct du volet 258.
- D : pourpreledgerkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec scenarios tournes.

### 25764 pourpreplankkit

- Role : Pourpres de cardinal : cadre de resultats planifies et revus pour la famille pourpre, acteur direct du volet 258.
- D : pourpredrillkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec jalons coches.

### 25765 pourpresealkit

- Role : Pourpres de cardinal : registre canonique signe pour la famille pourpre, acteur direct du volet 258.
- D : pourpreplankkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec signature locale.

### 25766 pourpregatekit

- Role : Pourpres de cardinal : porte d acces avec erreurs explicites et reprise a la barre pour la famille pourpre, acteur direct du volet 258.
- D : pourpresealkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec permissions explicites.

### 25767 pourprelogkit

- Role : Pourpres de cardinal : journal avec rotation et lecture rejouable pour la famille pourpre, acteur direct du volet 258.
- D : pourpregatekit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec retention parametree.

### 25768 pourprepickkit

- Role : Pourpres de cardinal : echantillonneur selectif pondere pour la famille pourpre, acteur direct du volet 258.
- D : pourprelogkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec poids ajustables.

### 25769 pourprefoldkit

- Role : Pourpres de cardinal : pliage de cas identiques avec consommation pour la famille pourpre, acteur direct du volet 258.
- D : pourprepickkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec prises finies.

### 25770 pourpremarkkit

- Role : Pourpres de cardinal : marqueur et recherche rapide par empreinte pour la famille pourpre, acteur direct du volet 258.
- D : pourprefoldkit, portiquemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pourpre gagne un mode differentiel avec empreintes stables.

## Lot 2577 (Prairies de fauche) (monolithes 25771 a 25780) —

### 25771 prairieledgerkit

- Role : Prairies de fauche : etat des evenements horodate pour la famille prairie, acteur direct du volet 258.
- D : learningkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec export nettoye.

### 25772 prairiedrillkit

- Role : Prairies de fauche : exercice complet de bout en bout avec rapport pour la famille prairie, acteur direct du volet 258.
- D : prairieledgerkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec scenarios tournes.

### 25773 prairieplankkit

- Role : Prairies de fauche : cadre de resultats planifies et revus pour la famille prairie, acteur direct du volet 258.
- D : prairiedrillkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec jalons coches.

### 25774 prairiesealkit

- Role : Prairies de fauche : registre canonique signe pour la famille prairie, acteur direct du volet 258.
- D : prairieplankkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec signature locale.

### 25775 prairiegatekit

- Role : Prairies de fauche : porte d acces avec erreurs explicites et reprise a la barre pour la famille prairie, acteur direct du volet 258.
- D : prairiesealkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec permissions explicites.

### 25776 prairielogkit

- Role : Prairies de fauche : journal avec rotation et lecture rejouable pour la famille prairie, acteur direct du volet 258.
- D : prairiegatekit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec retention parametree.

### 25777 prairiepickkit

- Role : Prairies de fauche : echantillonneur selectif pondere pour la famille prairie, acteur direct du volet 258.
- D : prairielogkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec poids ajustables.

### 25778 prairiefoldkit

- Role : Prairies de fauche : pliage de cas identiques avec consommation pour la famille prairie, acteur direct du volet 258.
- D : prairiepickkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec prises finies.

### 25779 prairiemarkkit

- Role : Prairies de fauche : marqueur et recherche rapide par empreinte pour la famille prairie, acteur direct du volet 258.
- D : prairiefoldkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec empreintes stables.

### 25780 prairieguardkit

- Role : Prairies de fauche : sentinelle a seuils avec reprise mesuree pour la famille prairie, acteur direct du volet 258.
- D : prairiemarkkit, portraitguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prairie gagne un mode differentiel avec escalation encadree.

## Lot 2578 (Pralins de chocolaterie) (monolithes 25781 a 25790) —

### 25781 pralindrillkit

- Role : Pralins de chocolaterie : exercice complet de bout en bout avec rapport pour la famille pralin, acteur direct du volet 258.
- D : learningkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec scenarios tournes.

### 25782 pralinplankkit

- Role : Pralins de chocolaterie : cadre de resultats planifies et revus pour la famille pralin, acteur direct du volet 258.
- D : pralindrillkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec jalons coches.

### 25783 pralinsealkit

- Role : Pralins de chocolaterie : registre canonique signe pour la famille pralin, acteur direct du volet 258.
- D : pralinplankkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec signature locale.

### 25784 pralingatekit

- Role : Pralins de chocolaterie : porte d acces avec erreurs explicites et reprise a la barre pour la famille pralin, acteur direct du volet 258.
- D : pralinsealkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec permissions explicites.

### 25785 pralinlogkit

- Role : Pralins de chocolaterie : journal avec rotation et lecture rejouable pour la famille pralin, acteur direct du volet 258.
- D : pralingatekit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec retention parametree.

### 25786 pralinpickkit

- Role : Pralins de chocolaterie : echantillonneur selectif pondere pour la famille pralin, acteur direct du volet 258.
- D : pralinlogkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec poids ajustables.

### 25787 pralinfoldkit

- Role : Pralins de chocolaterie : pliage de cas identiques avec consommation pour la famille pralin, acteur direct du volet 258.
- D : pralinpickkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec prises finies.

### 25788 pralinmarkkit

- Role : Pralins de chocolaterie : marqueur et recherche rapide par empreinte pour la famille pralin, acteur direct du volet 258.
- D : pralinfoldkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec empreintes stables.

### 25789 pralinguardkit

- Role : Pralins de chocolaterie : sentinelle a seuils avec reprise mesuree pour la famille pralin, acteur direct du volet 258.
- D : pralinmarkkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec escalation encadree.

### 25790 pralinledgerkit

- Role : Pralins de chocolaterie : etat des evenements horodate pour la famille pralin, acteur direct du volet 258.
- D : pralinguardkit, potageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pralin gagne un mode differentiel avec export nettoye.

## Lot 2579 (Prieures de chapitre) (monolithes 25791 a 25800) —

### 25791 prieureplankkit

- Role : Prieures de chapitre : cadre de resultats planifies et revus pour la famille prieure, acteur direct du volet 258.
- D : learningkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec jalons coches.

### 25792 prieuresealkit

- Role : Prieures de chapitre : registre canonique signe pour la famille prieure, acteur direct du volet 258.
- D : prieureplankkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec signature locale.

### 25793 prieuregatekit

- Role : Prieures de chapitre : porte d acces avec erreurs explicites et reprise a la barre pour la famille prieure, acteur direct du volet 258.
- D : prieuresealkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec permissions explicites.

### 25794 prieurelogkit

- Role : Prieures de chapitre : journal avec rotation et lecture rejouable pour la famille prieure, acteur direct du volet 258.
- D : prieuregatekit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec retention parametree.

### 25795 prieurepickkit

- Role : Prieures de chapitre : echantillonneur selectif pondere pour la famille prieure, acteur direct du volet 258.
- D : prieurelogkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec poids ajustables.

### 25796 prieurefoldkit

- Role : Prieures de chapitre : pliage de cas identiques avec consommation pour la famille prieure, acteur direct du volet 258.
- D : prieurepickkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec prises finies.

### 25797 prieuremarkkit

- Role : Prieures de chapitre : marqueur et recherche rapide par empreinte pour la famille prieure, acteur direct du volet 258.
- D : prieurefoldkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec empreintes stables.

### 25798 prieureguardkit

- Role : Prieures de chapitre : sentinelle a seuils avec reprise mesuree pour la famille prieure, acteur direct du volet 258.
- D : prieuremarkkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec escalation encadree.

### 25799 prieureledgerkit

- Role : Prieures de chapitre : etat des evenements horodate pour la famille prieure, acteur direct du volet 258.
- D : prieureguardkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec export nettoye.

### 25800 prieuredrillkit

- Role : Prieures de chapitre : exercice complet de bout en bout avec rapport pour la famille prieure, acteur direct du volet 258.
- D : prieureledgerkit, poteaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille prieure gagne un mode differentiel avec scenarios tournes.  
Fin du volet 258 (25701 a 25800).