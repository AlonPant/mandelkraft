# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 257 (25601 a 25700)

Volet 257 : 100 monolithes numerotes de 25601 a 25700, dependances et noms verifies mecaniquement contre les volets 1 a 256 (volets 1 a 256), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 256, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 256 issus des canvases livres, ranges de 2560 a 2570 avec rappel des volets 1 a 256 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

piton|Pitons de varape  
plomb|Plombs de vitrier  
pointe|Pointes de clocher  
poisson|Poissons de mare  
portage|Portages de canoe  
portail|Portails de ferme  
portique|Portiques de douane  
portrait|Portraits de notable  
potage|Potages de legumier  
poteau|Poteaux de telegraphe

## Lot 2560 (Pitons de varape) (monolithes 25601 a 25610) —

### 25601 pitonsealkit

- Role : Pitons de varape : registre canonique signe pour la famille piton, acteur direct du volet 257.
- D : learningkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec signature locale.

### 25602 pitongatekit

- Role : Pitons de varape : porte d acces avec erreurs explicites et reprise a la barre pour la famille piton, acteur direct du volet 257.
- D : pitonsealkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec permissions explicites.

### 25603 pitonlogkit

- Role : Pitons de varape : journal avec rotation et lecture rejouable pour la famille piton, acteur direct du volet 257.
- D : pitongatekit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec retention parametree.

### 25604 pitonpickkit

- Role : Pitons de varape : echantillonneur selectif pondere pour la famille piton, acteur direct du volet 257.
- D : pitonlogkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec poids ajustables.

### 25605 pitonfoldkit

- Role : Pitons de varape : pliage de cas identiques avec consommation pour la famille piton, acteur direct du volet 257.
- D : pitonpickkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec prises finies.

### 25606 pitonmarkkit

- Role : Pitons de varape : marqueur et recherche rapide par empreinte pour la famille piton, acteur direct du volet 257.
- D : pitonfoldkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec empreintes stables.

### 25607 pitonguardkit

- Role : Pitons de varape : sentinelle a seuils avec reprise mesuree pour la famille piton, acteur direct du volet 257.
- D : pitonmarkkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec escalation encadree.

### 25608 pitonledgerkit

- Role : Pitons de varape : etat des evenements horodate pour la famille piton, acteur direct du volet 257.
- D : pitonguardkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec export nettoye.

### 25609 pitondrillkit

- Role : Pitons de varape : exercice complet de bout en bout avec rapport pour la famille piton, acteur direct du volet 257.
- D : pitonledgerkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec scenarios tournes.

### 25610 pitonplankkit

- Role : Pitons de varape : cadre de resultats planifies et revus pour la famille piton, acteur direct du volet 257.
- D : pitondrillkit, menhirplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piton gagne un mode differentiel avec jalons coches.

## Lot 2561 (Plombs de vitrier) (monolithes 25611 a 25620) —

### 25611 plombgatekit

- Role : Plombs de vitrier : porte d acces avec erreurs explicites et reprise a la barre pour la famille plomb, acteur direct du volet 257.
- D : learningkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec permissions explicites.

### 25612 plomblogkit

- Role : Plombs de vitrier : journal avec rotation et lecture rejouable pour la famille plomb, acteur direct du volet 257.
- D : plombgatekit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec retention parametree.

### 25613 plombpickkit

- Role : Plombs de vitrier : echantillonneur selectif pondere pour la famille plomb, acteur direct du volet 257.
- D : plomblogkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec poids ajustables.

### 25614 plombfoldkit

- Role : Plombs de vitrier : pliage de cas identiques avec consommation pour la famille plomb, acteur direct du volet 257.
- D : plombpickkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec prises finies.

### 25615 plombmarkkit

- Role : Plombs de vitrier : marqueur et recherche rapide par empreinte pour la famille plomb, acteur direct du volet 257.
- D : plombfoldkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec empreintes stables.

### 25616 plombguardkit

- Role : Plombs de vitrier : sentinelle a seuils avec reprise mesuree pour la famille plomb, acteur direct du volet 257.
- D : plombmarkkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec escalation encadree.

### 25617 plombledgerkit

- Role : Plombs de vitrier : etat des evenements horodate pour la famille plomb, acteur direct du volet 257.
- D : plombguardkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec export nettoye.

### 25618 plombdrillkit

- Role : Plombs de vitrier : exercice complet de bout en bout avec rapport pour la famille plomb, acteur direct du volet 257.
- D : plombledgerkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec scenarios tournes.

### 25619 plombplankkit

- Role : Plombs de vitrier : cadre de resultats planifies et revus pour la famille plomb, acteur direct du volet 257.
- D : plombdrillkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec jalons coches.

### 25620 plombsealkit

- Role : Plombs de vitrier : registre canonique signe pour la famille plomb, acteur direct du volet 257.
- D : plombplankkit, moiresealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plomb gagne un mode differentiel avec signature locale.

## Lot 2562 (Pointes de clocher) (monolithes 25621 a 25630) —

### 25621 pointelogkit

- Role : Pointes de clocher : journal avec rotation et lecture rejouable pour la famille pointe, acteur direct du volet 257.
- D : learningkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec retention parametree.

### 25622 pointepickkit

- Role : Pointes de clocher : echantillonneur selectif pondere pour la famille pointe, acteur direct du volet 257.
- D : pointelogkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec poids ajustables.

### 25623 pointefoldkit

- Role : Pointes de clocher : pliage de cas identiques avec consommation pour la famille pointe, acteur direct du volet 257.
- D : pointepickkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec prises finies.

### 25624 pointemarkkit

- Role : Pointes de clocher : marqueur et recherche rapide par empreinte pour la famille pointe, acteur direct du volet 257.
- D : pointefoldkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec empreintes stables.

### 25625 pointeguardkit

- Role : Pointes de clocher : sentinelle a seuils avec reprise mesuree pour la famille pointe, acteur direct du volet 257.
- D : pointemarkkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec escalation encadree.

### 25626 pointeledgerkit

- Role : Pointes de clocher : etat des evenements horodate pour la famille pointe, acteur direct du volet 257.
- D : pointeguardkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec export nettoye.

### 25627 pointedrillkit

- Role : Pointes de clocher : exercice complet de bout en bout avec rapport pour la famille pointe, acteur direct du volet 257.
- D : pointeledgerkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec scenarios tournes.

### 25628 pointeplankkit

- Role : Pointes de clocher : cadre de resultats planifies et revus pour la famille pointe, acteur direct du volet 257.
- D : pointedrillkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec jalons coches.

### 25629 pointesealkit

- Role : Pointes de clocher : registre canonique signe pour la famille pointe, acteur direct du volet 257.
- D : pointeplankkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec signature locale.

### 25630 pointegatekit

- Role : Pointes de clocher : porte d acces avec erreurs explicites et reprise a la barre pour la famille pointe, acteur direct du volet 257.
- D : pointesealkit, omblegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pointe gagne un mode differentiel avec permissions explicites.

## Lot 2563 (Poissons de mare) (monolithes 25631 a 25640) —

### 25631 poissonpickkit

- Role : Poissons de mare : echantillonneur selectif pondere pour la famille poisson, acteur direct du volet 257.
- D : learningkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec poids ajustables.

### 25632 poissonfoldkit

- Role : Poissons de mare : pliage de cas identiques avec consommation pour la famille poisson, acteur direct du volet 257.
- D : poissonpickkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec prises finies.

### 25633 poissonmarkkit

- Role : Poissons de mare : marqueur et recherche rapide par empreinte pour la famille poisson, acteur direct du volet 257.
- D : poissonfoldkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec empreintes stables.

### 25634 poissonguardkit

- Role : Poissons de mare : sentinelle a seuils avec reprise mesuree pour la famille poisson, acteur direct du volet 257.
- D : poissonmarkkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec escalation encadree.

### 25635 poissonledgerkit

- Role : Poissons de mare : etat des evenements horodate pour la famille poisson, acteur direct du volet 257.
- D : poissonguardkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec export nettoye.

### 25636 poissondrillkit

- Role : Poissons de mare : exercice complet de bout en bout avec rapport pour la famille poisson, acteur direct du volet 257.
- D : poissonledgerkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec scenarios tournes.

### 25637 poissonplankkit

- Role : Poissons de mare : cadre de resultats planifies et revus pour la famille poisson, acteur direct du volet 257.
- D : poissondrillkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec jalons coches.

### 25638 poissonsealkit

- Role : Poissons de mare : registre canonique signe pour la famille poisson, acteur direct du volet 257.
- D : poissonplankkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec signature locale.

### 25639 poissongatekit

- Role : Poissons de mare : porte d acces avec erreurs explicites et reprise a la barre pour la famille poisson, acteur direct du volet 257.
- D : poissonsealkit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec permissions explicites.

### 25640 poissonlogkit

- Role : Poissons de mare : journal avec rotation et lecture rejouable pour la famille poisson, acteur direct du volet 257.
- D : poissongatekit, palierlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poisson gagne un mode differentiel avec retention parametree.

## Lot 2564 (Portages de canoe) (monolithes 25641 a 25650) —

### 25641 portagefoldkit

- Role : Portages de canoe : pliage de cas identiques avec consommation pour la famille portage, acteur direct du volet 257.
- D : learningkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec prises finies.

### 25642 portagemarkkit

- Role : Portages de canoe : marqueur et recherche rapide par empreinte pour la famille portage, acteur direct du volet 257.
- D : portagefoldkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec empreintes stables.

### 25643 portageguardkit

- Role : Portages de canoe : sentinelle a seuils avec reprise mesuree pour la famille portage, acteur direct du volet 257.
- D : portagemarkkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec escalation encadree.

### 25644 portageledgerkit

- Role : Portages de canoe : etat des evenements horodate pour la famille portage, acteur direct du volet 257.
- D : portageguardkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec export nettoye.

### 25645 portagedrillkit

- Role : Portages de canoe : exercice complet de bout en bout avec rapport pour la famille portage, acteur direct du volet 257.
- D : portageledgerkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec scenarios tournes.

### 25646 portageplankkit

- Role : Portages de canoe : cadre de resultats planifies et revus pour la famille portage, acteur direct du volet 257.
- D : portagedrillkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec jalons coches.

### 25647 portagesealkit

- Role : Portages de canoe : registre canonique signe pour la famille portage, acteur direct du volet 257.
- D : portageplankkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec signature locale.

### 25648 portagegatekit

- Role : Portages de canoe : porte d acces avec erreurs explicites et reprise a la barre pour la famille portage, acteur direct du volet 257.
- D : portagesealkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec permissions explicites.

### 25649 portagelogkit

- Role : Portages de canoe : journal avec rotation et lecture rejouable pour la famille portage, acteur direct du volet 257.
- D : portagegatekit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec retention parametree.

### 25650 portagepickkit

- Role : Portages de canoe : echantillonneur selectif pondere pour la famille portage, acteur direct du volet 257.
- D : portagelogkit, patiopickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portage gagne un mode differentiel avec poids ajustables.

## Lot 2565 (Portails de ferme) (monolithes 25651 a 25660) —

### 25651 portailmarkkit

- Role : Portails de ferme : marqueur et recherche rapide par empreinte pour la famille portail, acteur direct du volet 257.
- D : learningkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec empreintes stables.

### 25652 portailguardkit

- Role : Portails de ferme : sentinelle a seuils avec reprise mesuree pour la famille portail, acteur direct du volet 257.
- D : portailmarkkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec escalation encadree.

### 25653 portailledgerkit

- Role : Portails de ferme : etat des evenements horodate pour la famille portail, acteur direct du volet 257.
- D : portailguardkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec export nettoye.

### 25654 portaildrillkit

- Role : Portails de ferme : exercice complet de bout en bout avec rapport pour la famille portail, acteur direct du volet 257.
- D : portailledgerkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec scenarios tournes.

### 25655 portailplankkit

- Role : Portails de ferme : cadre de resultats planifies et revus pour la famille portail, acteur direct du volet 257.
- D : portaildrillkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec jalons coches.

### 25656 portailsealkit

- Role : Portails de ferme : registre canonique signe pour la famille portail, acteur direct du volet 257.
- D : portailplankkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec signature locale.

### 25657 portailgatekit

- Role : Portails de ferme : porte d acces avec erreurs explicites et reprise a la barre pour la famille portail, acteur direct du volet 257.
- D : portailsealkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec permissions explicites.

### 25658 portaillogkit

- Role : Portails de ferme : journal avec rotation et lecture rejouable pour la famille portail, acteur direct du volet 257.
- D : portailgatekit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec retention parametree.

### 25659 portailpickkit

- Role : Portails de ferme : echantillonneur selectif pondere pour la famille portail, acteur direct du volet 257.
- D : portaillogkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec poids ajustables.

### 25660 portailfoldkit

- Role : Portails de ferme : pliage de cas identiques avec consommation pour la famille portail, acteur direct du volet 257.
- D : portailpickkit, pechefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portail gagne un mode differentiel avec prises finies.

## Lot 2566 (Portiques de douane) (monolithes 25661 a 25670) —

### 25661 portiqueguardkit

- Role : Portiques de douane : sentinelle a seuils avec reprise mesuree pour la famille portique, acteur direct du volet 257.
- D : learningkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec escalation encadree.

### 25662 portiqueledgerkit

- Role : Portiques de douane : etat des evenements horodate pour la famille portique, acteur direct du volet 257.
- D : portiqueguardkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec export nettoye.

### 25663 portiquedrillkit

- Role : Portiques de douane : exercice complet de bout en bout avec rapport pour la famille portique, acteur direct du volet 257.
- D : portiqueledgerkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec scenarios tournes.

### 25664 portiqueplankkit

- Role : Portiques de douane : cadre de resultats planifies et revus pour la famille portique, acteur direct du volet 257.
- D : portiquedrillkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec jalons coches.

### 25665 portiquesealkit

- Role : Portiques de douane : registre canonique signe pour la famille portique, acteur direct du volet 257.
- D : portiqueplankkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec signature locale.

### 25666 portiquegatekit

- Role : Portiques de douane : porte d acces avec erreurs explicites et reprise a la barre pour la famille portique, acteur direct du volet 257.
- D : portiquesealkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec permissions explicites.

### 25667 portiquelogkit

- Role : Portiques de douane : journal avec rotation et lecture rejouable pour la famille portique, acteur direct du volet 257.
- D : portiquegatekit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec retention parametree.

### 25668 portiquepickkit

- Role : Portiques de douane : echantillonneur selectif pondere pour la famille portique, acteur direct du volet 257.
- D : portiquelogkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec poids ajustables.

### 25669 portiquefoldkit

- Role : Portiques de douane : pliage de cas identiques avec consommation pour la famille portique, acteur direct du volet 257.
- D : portiquepickkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec prises finies.

### 25670 portiquemarkkit

- Role : Portiques de douane : marqueur et recherche rapide par empreinte pour la famille portique, acteur direct du volet 257.
- D : portiquefoldkit, pentemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portique gagne un mode differentiel avec empreintes stables.

## Lot 2567 (Portraits de notable) (monolithes 25671 a 25680) —

### 25671 portraitledgerkit

- Role : Portraits de notable : etat des evenements horodate pour la famille portrait, acteur direct du volet 257.
- D : learningkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec export nettoye.

### 25672 portraitdrillkit

- Role : Portraits de notable : exercice complet de bout en bout avec rapport pour la famille portrait, acteur direct du volet 257.
- D : portraitledgerkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec scenarios tournes.

### 25673 portraitplankkit

- Role : Portraits de notable : cadre de resultats planifies et revus pour la famille portrait, acteur direct du volet 257.
- D : portraitdrillkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec jalons coches.

### 25674 portraitsealkit

- Role : Portraits de notable : registre canonique signe pour la famille portrait, acteur direct du volet 257.
- D : portraitplankkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec signature locale.

### 25675 portraitgatekit

- Role : Portraits de notable : porte d acces avec erreurs explicites et reprise a la barre pour la famille portrait, acteur direct du volet 257.
- D : portraitsealkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec permissions explicites.

### 25676 portraitlogkit

- Role : Portraits de notable : journal avec rotation et lecture rejouable pour la famille portrait, acteur direct du volet 257.
- D : portraitgatekit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec retention parametree.

### 25677 portraitpickkit

- Role : Portraits de notable : echantillonneur selectif pondere pour la famille portrait, acteur direct du volet 257.
- D : portraitlogkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec poids ajustables.

### 25678 portraitfoldkit

- Role : Portraits de notable : pliage de cas identiques avec consommation pour la famille portrait, acteur direct du volet 257.
- D : portraitpickkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec prises finies.

### 25679 portraitmarkkit

- Role : Portraits de notable : marqueur et recherche rapide par empreinte pour la famille portrait, acteur direct du volet 257.
- D : portraitfoldkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec empreintes stables.

### 25680 portraitguardkit

- Role : Portraits de notable : sentinelle a seuils avec reprise mesuree pour la famille portrait, acteur direct du volet 257.
- D : portraitmarkkit, pertuisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille portrait gagne un mode differentiel avec escalation encadree.

## Lot 2568 (Potages de legumier) (monolithes 25681 a 25690) —

### 25681 potagedrillkit

- Role : Potages de legumier : exercice complet de bout en bout avec rapport pour la famille potage, acteur direct du volet 257.
- D : learningkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec scenarios tournes.

### 25682 potageplankkit

- Role : Potages de legumier : cadre de resultats planifies et revus pour la famille potage, acteur direct du volet 257.
- D : potagedrillkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec jalons coches.

### 25683 potagesealkit

- Role : Potages de legumier : registre canonique signe pour la famille potage, acteur direct du volet 257.
- D : potageplankkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec signature locale.

### 25684 potagegatekit

- Role : Potages de legumier : porte d acces avec erreurs explicites et reprise a la barre pour la famille potage, acteur direct du volet 257.
- D : potagesealkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec permissions explicites.

### 25685 potagelogkit

- Role : Potages de legumier : journal avec rotation et lecture rejouable pour la famille potage, acteur direct du volet 257.
- D : potagegatekit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec retention parametree.

### 25686 potagepickkit

- Role : Potages de legumier : echantillonneur selectif pondere pour la famille potage, acteur direct du volet 257.
- D : potagelogkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec poids ajustables.

### 25687 potagefoldkit

- Role : Potages de legumier : pliage de cas identiques avec consommation pour la famille potage, acteur direct du volet 257.
- D : potagepickkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec prises finies.

### 25688 potagemarkkit

- Role : Potages de legumier : marqueur et recherche rapide par empreinte pour la famille potage, acteur direct du volet 257.
- D : potagefoldkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec empreintes stables.

### 25689 potageguardkit

- Role : Potages de legumier : sentinelle a seuils avec reprise mesuree pour la famille potage, acteur direct du volet 257.
- D : potagemarkkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec escalation encadree.

### 25690 potageledgerkit

- Role : Potages de legumier : etat des evenements horodate pour la famille potage, acteur direct du volet 257.
- D : potageguardkit, phareledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille potage gagne un mode differentiel avec export nettoye.

## Lot 2569 (Poteaux de telegraphe) (monolithes 25691 a 25700) —

### 25691 poteauplankkit

- Role : Poteaux de telegraphe : cadre de resultats planifies et revus pour la famille poteau, acteur direct du volet 257.
- D : learningkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec jalons coches.

### 25692 poteausealkit

- Role : Poteaux de telegraphe : registre canonique signe pour la famille poteau, acteur direct du volet 257.
- D : poteauplankkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec signature locale.

### 25693 poteaugatekit

- Role : Poteaux de telegraphe : porte d acces avec erreurs explicites et reprise a la barre pour la famille poteau, acteur direct du volet 257.
- D : poteausealkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec permissions explicites.

### 25694 poteaulogkit

- Role : Poteaux de telegraphe : journal avec rotation et lecture rejouable pour la famille poteau, acteur direct du volet 257.
- D : poteaugatekit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec retention parametree.

### 25695 poteaupickkit

- Role : Poteaux de telegraphe : echantillonneur selectif pondere pour la famille poteau, acteur direct du volet 257.
- D : poteaulogkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec poids ajustables.

### 25696 poteaufoldkit

- Role : Poteaux de telegraphe : pliage de cas identiques avec consommation pour la famille poteau, acteur direct du volet 257.
- D : poteaupickkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec prises finies.

### 25697 poteaumarkkit

- Role : Poteaux de telegraphe : marqueur et recherche rapide par empreinte pour la famille poteau, acteur direct du volet 257.
- D : poteaufoldkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec empreintes stables.

### 25698 poteauguardkit

- Role : Poteaux de telegraphe : sentinelle a seuils avec reprise mesuree pour la famille poteau, acteur direct du volet 257.
- D : poteaumarkkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec escalation encadree.

### 25699 poteauledgerkit

- Role : Poteaux de telegraphe : etat des evenements horodate pour la famille poteau, acteur direct du volet 257.
- D : poteauguardkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec export nettoye.

### 25700 poteaudrillkit

- Role : Poteaux de telegraphe : exercice complet de bout en bout avec rapport pour la famille poteau, acteur direct du volet 257.
- D : poteauledgerkit, pistedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poteau gagne un mode differentiel avec scenarios tournes.  
Fin du volet 257 (25601 a 25700).