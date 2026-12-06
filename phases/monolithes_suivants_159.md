# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 159 (15801 a 15900)

Volet 159 : 100 monolithes numerotes de 15801 a 15900, dependances et noms verifies mecaniquement contre les volets 1 a 158 (volets 1 a 158), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 158, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 15900.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 158 issus des canvases livres, ranges de 1581 a 1590 avec rappel des volets 1 a 158 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

reglisse|Reglisses de mas  
renouee|Renouees de fosse  
resine|Resines de terebenthine  
rhapontique|Rhapontiques de capitule  
rondin|Rondins de scierie  
rooibos|Rooibos de brousse  
roseau|Roseaux de roseliere  
sagou|Sagous de paletuvier  
santal|Santals de pagode  
sapajou|Sapajous de ficus

## Lot 1581 (Reglisses de mas) (monolithes 15801 a 15810) —

### 15801 reglissesealkit

- Role : Reglisses de mas : registre canonique signe pour la famille reglisse, acteur direct du volet 159.
- D : learningkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec signature locale.

### 15802 reglissegatekit

- Role : Reglisses de mas : porte d acces avec erreurs explicites et reprise a la barre pour la famille reglisse, acteur direct du volet 159.
- D : reglissesealkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec permissions explicites.

### 15803 reglisselogkit

- Role : Reglisses de mas : journal avec rotation et lecture rejouable pour la famille reglisse, acteur direct du volet 159.
- D : reglissegatekit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec retention parametree.

### 15804 reglissepickkit

- Role : Reglisses de mas : echantillonneur selectif pondere pour la famille reglisse, acteur direct du volet 159.
- D : reglisselogkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec poids ajustables.

### 15805 reglissefoldkit

- Role : Reglisses de mas : pliage de cas identiques avec consommation pour la famille reglisse, acteur direct du volet 159.
- D : reglissepickkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec prises finies.

### 15806 reglissemarkkit

- Role : Reglisses de mas : marqueur et recherche rapide par empreinte pour la famille reglisse, acteur direct du volet 159.
- D : reglissefoldkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec empreintes stables.

### 15807 reglisseguardkit

- Role : Reglisses de mas : sentinelle a seuils avec reprise mesuree pour la famille reglisse, acteur direct du volet 159.
- D : reglissemarkkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec escalation encadree.

### 15808 reglisseledgerkit

- Role : Reglisses de mas : etat des evenements horodate pour la famille reglisse, acteur direct du volet 159.
- D : reglisseguardkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec export nettoye.

### 15809 reglissedrillkit

- Role : Reglisses de mas : exercice complet de bout en bout avec rapport pour la famille reglisse, acteur direct du volet 159.
- D : reglisseledgerkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec scenarios tournes.

### 15810 reglisseplankkit

- Role : Reglisses de mas : cadre de resultats planifies et revus pour la famille reglisse, acteur direct du volet 159.
- D : reglissedrillkit, pochonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reglisse gagne un mode differentiel avec jalons coches.

## Lot 1582 (Renouees de fosse) (monolithes 15811 a 15820) —

### 15811 renoueegatekit

- Role : Renouees de fosse : porte d acces avec erreurs explicites et reprise a la barre pour la famille renouee, acteur direct du volet 159.
- D : learningkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec permissions explicites.

### 15812 renoueelogkit

- Role : Renouees de fosse : journal avec rotation et lecture rejouable pour la famille renouee, acteur direct du volet 159.
- D : renoueegatekit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec retention parametree.

### 15813 renoueepickkit

- Role : Renouees de fosse : echantillonneur selectif pondere pour la famille renouee, acteur direct du volet 159.
- D : renoueelogkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec poids ajustables.

### 15814 renoueefoldkit

- Role : Renouees de fosse : pliage de cas identiques avec consommation pour la famille renouee, acteur direct du volet 159.
- D : renoueepickkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec prises finies.

### 15815 renoueemarkkit

- Role : Renouees de fosse : marqueur et recherche rapide par empreinte pour la famille renouee, acteur direct du volet 159.
- D : renoueefoldkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec empreintes stables.

### 15816 renoueeguardkit

- Role : Renouees de fosse : sentinelle a seuils avec reprise mesuree pour la famille renouee, acteur direct du volet 159.
- D : renoueemarkkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec escalation encadree.

### 15817 renoueeledgerkit

- Role : Renouees de fosse : etat des evenements horodate pour la famille renouee, acteur direct du volet 159.
- D : renoueeguardkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec export nettoye.

### 15818 renoueedrillkit

- Role : Renouees de fosse : exercice complet de bout en bout avec rapport pour la famille renouee, acteur direct du volet 159.
- D : renoueeledgerkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec scenarios tournes.

### 15819 renoueeplankkit

- Role : Renouees de fosse : cadre de resultats planifies et revus pour la famille renouee, acteur direct du volet 159.
- D : renoueedrillkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec jalons coches.

### 15820 renoueesealkit

- Role : Renouees de fosse : registre canonique signe pour la famille renouee, acteur direct du volet 159.
- D : renoueeplankkit, poivronsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille renouee gagne un mode differentiel avec signature locale.

## Lot 1583 (Resines de terebenthine) (monolithes 15821 a 15830) —

### 15821 resinelogkit

- Role : Resines de terebenthine : journal avec rotation et lecture rejouable pour la famille resine, acteur direct du volet 159.
- D : learningkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec retention parametree.

### 15822 resinepickkit

- Role : Resines de terebenthine : echantillonneur selectif pondere pour la famille resine, acteur direct du volet 159.
- D : resinelogkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec poids ajustables.

### 15823 resinefoldkit

- Role : Resines de terebenthine : pliage de cas identiques avec consommation pour la famille resine, acteur direct du volet 159.
- D : resinepickkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec prises finies.

### 15824 resinemarkkit

- Role : Resines de terebenthine : marqueur et recherche rapide par empreinte pour la famille resine, acteur direct du volet 159.
- D : resinefoldkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec empreintes stables.

### 15825 resineguardkit

- Role : Resines de terebenthine : sentinelle a seuils avec reprise mesuree pour la famille resine, acteur direct du volet 159.
- D : resinemarkkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec escalation encadree.

### 15826 resineledgerkit

- Role : Resines de terebenthine : etat des evenements horodate pour la famille resine, acteur direct du volet 159.
- D : resineguardkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec export nettoye.

### 15827 resinedrillkit

- Role : Resines de terebenthine : exercice complet de bout en bout avec rapport pour la famille resine, acteur direct du volet 159.
- D : resineledgerkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec scenarios tournes.

### 15828 resineplankkit

- Role : Resines de terebenthine : cadre de resultats planifies et revus pour la famille resine, acteur direct du volet 159.
- D : resinedrillkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec jalons coches.

### 15829 resinesealkit

- Role : Resines de terebenthine : registre canonique signe pour la famille resine, acteur direct du volet 159.
- D : resineplankkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec signature locale.

### 15830 resinegatekit

- Role : Resines de terebenthine : porte d acces avec erreurs explicites et reprise a la barre pour la famille resine, acteur direct du volet 159.
- D : resinesealkit, polkagatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille resine gagne un mode differentiel avec permissions explicites.

## Lot 1584 (Rhapontiques de capitule) (monolithes 15831 a 15840) —

### 15831 rhapontiquepickkit

- Role : Rhapontiques de capitule : echantillonneur selectif pondere pour la famille rhapontique, acteur direct du volet 159.
- D : learningkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec poids ajustables.

### 15832 rhapontiquefoldkit

- Role : Rhapontiques de capitule : pliage de cas identiques avec consommation pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiquepickkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec prises finies.

### 15833 rhapontiquemarkkit

- Role : Rhapontiques de capitule : marqueur et recherche rapide par empreinte pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiquefoldkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec empreintes stables.

### 15834 rhapontiqueguardkit

- Role : Rhapontiques de capitule : sentinelle a seuils avec reprise mesuree pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiquemarkkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec escalation encadree.

### 15835 rhapontiqueledgerkit

- Role : Rhapontiques de capitule : etat des evenements horodate pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiqueguardkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec export nettoye.

### 15836 rhapontiquedrillkit

- Role : Rhapontiques de capitule : exercice complet de bout en bout avec rapport pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiqueledgerkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec scenarios tournes.

### 15837 rhapontiqueplankkit

- Role : Rhapontiques de capitule : cadre de resultats planifies et revus pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiquedrillkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec jalons coches.

### 15838 rhapontiquesealkit

- Role : Rhapontiques de capitule : registre canonique signe pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiqueplankkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec signature locale.

### 15839 rhapontiquegatekit

- Role : Rhapontiques de capitule : porte d acces avec erreurs explicites et reprise a la barre pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiquesealkit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec permissions explicites.

### 15840 rhapontiquelogkit

- Role : Rhapontiques de capitule : journal avec rotation et lecture rejouable pour la famille rhapontique, acteur direct du volet 159.
- D : rhapontiquegatekit, pouliotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhapontique gagne un mode differentiel avec retention parametree.

## Lot 1585 (Rondins de scierie) (monolithes 15841 a 15850) —

### 15841 rondinfoldkit

- Role : Rondins de scierie : pliage de cas identiques avec consommation pour la famille rondin, acteur direct du volet 159.
- D : learningkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec prises finies.

### 15842 rondinmarkkit

- Role : Rondins de scierie : marqueur et recherche rapide par empreinte pour la famille rondin, acteur direct du volet 159.
- D : rondinfoldkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec empreintes stables.

### 15843 rondinguardkit

- Role : Rondins de scierie : sentinelle a seuils avec reprise mesuree pour la famille rondin, acteur direct du volet 159.
- D : rondinmarkkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec escalation encadree.

### 15844 rondinledgerkit

- Role : Rondins de scierie : etat des evenements horodate pour la famille rondin, acteur direct du volet 159.
- D : rondinguardkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec export nettoye.

### 15845 rondindrillkit

- Role : Rondins de scierie : exercice complet de bout en bout avec rapport pour la famille rondin, acteur direct du volet 159.
- D : rondinledgerkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec scenarios tournes.

### 15846 rondinplankkit

- Role : Rondins de scierie : cadre de resultats planifies et revus pour la famille rondin, acteur direct du volet 159.
- D : rondindrillkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec jalons coches.

### 15847 rondinsealkit

- Role : Rondins de scierie : registre canonique signe pour la famille rondin, acteur direct du volet 159.
- D : rondinplankkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec signature locale.

### 15848 rondingatekit

- Role : Rondins de scierie : porte d acces avec erreurs explicites et reprise a la barre pour la famille rondin, acteur direct du volet 159.
- D : rondinsealkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec permissions explicites.

### 15849 rondinlogkit

- Role : Rondins de scierie : journal avec rotation et lecture rejouable pour la famille rondin, acteur direct du volet 159.
- D : rondingatekit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec retention parametree.

### 15850 rondinpickkit

- Role : Rondins de scierie : echantillonneur selectif pondere pour la famille rondin, acteur direct du volet 159.
- D : rondinlogkit, prunellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rondin gagne un mode differentiel avec poids ajustables.

## Lot 1586 (Rooibos de brousse) (monolithes 15851 a 15860) —

### 15851 rooibosmarkkit

- Role : Rooibos de brousse : marqueur et recherche rapide par empreinte pour la famille rooibos, acteur direct du volet 159.
- D : learningkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec empreintes stables.

### 15852 rooibosguardkit

- Role : Rooibos de brousse : sentinelle a seuils avec reprise mesuree pour la famille rooibos, acteur direct du volet 159.
- D : rooibosmarkkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec escalation encadree.

### 15853 rooibosledgerkit

- Role : Rooibos de brousse : etat des evenements horodate pour la famille rooibos, acteur direct du volet 159.
- D : rooibosguardkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec export nettoye.

### 15854 rooibosdrillkit

- Role : Rooibos de brousse : exercice complet de bout en bout avec rapport pour la famille rooibos, acteur direct du volet 159.
- D : rooibosledgerkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec scenarios tournes.

### 15855 rooibosplankkit

- Role : Rooibos de brousse : cadre de resultats planifies et revus pour la famille rooibos, acteur direct du volet 159.
- D : rooibosdrillkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec jalons coches.

### 15856 rooibossealkit

- Role : Rooibos de brousse : registre canonique signe pour la famille rooibos, acteur direct du volet 159.
- D : rooibosplankkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec signature locale.

### 15857 rooibosgatekit

- Role : Rooibos de brousse : porte d acces avec erreurs explicites et reprise a la barre pour la famille rooibos, acteur direct du volet 159.
- D : rooibossealkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec permissions explicites.

### 15858 rooiboslogkit

- Role : Rooibos de brousse : journal avec rotation et lecture rejouable pour la famille rooibos, acteur direct du volet 159.
- D : rooibosgatekit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec retention parametree.

### 15859 rooibospickkit

- Role : Rooibos de brousse : echantillonneur selectif pondere pour la famille rooibos, acteur direct du volet 159.
- D : rooiboslogkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec poids ajustables.

### 15860 rooibosfoldkit

- Role : Rooibos de brousse : pliage de cas identiques avec consommation pour la famille rooibos, acteur direct du volet 159.
- D : rooibospickkit, pulicairefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rooibos gagne un mode differentiel avec prises finies.

## Lot 1587 (Roseaux de roseliere) (monolithes 15861 a 15870) —

### 15861 roseauguardkit

- Role : Roseaux de roseliere : sentinelle a seuils avec reprise mesuree pour la famille roseau, acteur direct du volet 159.
- D : learningkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec escalation encadree.

### 15862 roseauledgerkit

- Role : Roseaux de roseliere : etat des evenements horodate pour la famille roseau, acteur direct du volet 159.
- D : roseauguardkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec export nettoye.

### 15863 roseaudrillkit

- Role : Roseaux de roseliere : exercice complet de bout en bout avec rapport pour la famille roseau, acteur direct du volet 159.
- D : roseauledgerkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec scenarios tournes.

### 15864 roseauplankkit

- Role : Roseaux de roseliere : cadre de resultats planifies et revus pour la famille roseau, acteur direct du volet 159.
- D : roseaudrillkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec jalons coches.

### 15865 roseausealkit

- Role : Roseaux de roseliere : registre canonique signe pour la famille roseau, acteur direct du volet 159.
- D : roseauplankkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec signature locale.

### 15866 roseaugatekit

- Role : Roseaux de roseliere : porte d acces avec erreurs explicites et reprise a la barre pour la famille roseau, acteur direct du volet 159.
- D : roseausealkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec permissions explicites.

### 15867 roseaulogkit

- Role : Roseaux de roseliere : journal avec rotation et lecture rejouable pour la famille roseau, acteur direct du volet 159.
- D : roseaugatekit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec retention parametree.

### 15868 roseaupickkit

- Role : Roseaux de roseliere : echantillonneur selectif pondere pour la famille roseau, acteur direct du volet 159.
- D : roseaulogkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec poids ajustables.

### 15869 roseaufoldkit

- Role : Roseaux de roseliere : pliage de cas identiques avec consommation pour la famille roseau, acteur direct du volet 159.
- D : roseaupickkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec prises finies.

### 15870 roseaumarkkit

- Role : Roseaux de roseliere : marqueur et recherche rapide par empreinte pour la famille roseau, acteur direct du volet 159.
- D : roseaufoldkit, purinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille roseau gagne un mode differentiel avec empreintes stables.

## Lot 1588 (Sagous de paletuvier) (monolithes 15871 a 15880) —

### 15871 sagouledgerkit

- Role : Sagous de paletuvier : etat des evenements horodate pour la famille sagou, acteur direct du volet 159.
- D : learningkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec export nettoye.

### 15872 sagoudrillkit

- Role : Sagous de paletuvier : exercice complet de bout en bout avec rapport pour la famille sagou, acteur direct du volet 159.
- D : sagouledgerkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec scenarios tournes.

### 15873 sagouplankkit

- Role : Sagous de paletuvier : cadre de resultats planifies et revus pour la famille sagou, acteur direct du volet 159.
- D : sagoudrillkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec jalons coches.

### 15874 sagousealkit

- Role : Sagous de paletuvier : registre canonique signe pour la famille sagou, acteur direct du volet 159.
- D : sagouplankkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec signature locale.

### 15875 sagougatekit

- Role : Sagous de paletuvier : porte d acces avec erreurs explicites et reprise a la barre pour la famille sagou, acteur direct du volet 159.
- D : sagousealkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec permissions explicites.

### 15876 sagoulogkit

- Role : Sagous de paletuvier : journal avec rotation et lecture rejouable pour la famille sagou, acteur direct du volet 159.
- D : sagougatekit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec retention parametree.

### 15877 sagoupickkit

- Role : Sagous de paletuvier : echantillonneur selectif pondere pour la famille sagou, acteur direct du volet 159.
- D : sagoulogkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec poids ajustables.

### 15878 sagoufoldkit

- Role : Sagous de paletuvier : pliage de cas identiques avec consommation pour la famille sagou, acteur direct du volet 159.
- D : sagoupickkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec prises finies.

### 15879 sagoumarkkit

- Role : Sagous de paletuvier : marqueur et recherche rapide par empreinte pour la famille sagou, acteur direct du volet 159.
- D : sagoufoldkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec empreintes stables.

### 15880 sagouguardkit

- Role : Sagous de paletuvier : sentinelle a seuils avec reprise mesuree pour la famille sagou, acteur direct du volet 159.
- D : sagoumarkkit, pyroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sagou gagne un mode differentiel avec escalation encadree.

## Lot 1589 (Santals de pagode) (monolithes 15881 a 15890) —

### 15881 santaldrillkit

- Role : Santals de pagode : exercice complet de bout en bout avec rapport pour la famille santal, acteur direct du volet 159.
- D : learningkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec scenarios tournes.

### 15882 santalplankkit

- Role : Santals de pagode : cadre de resultats planifies et revus pour la famille santal, acteur direct du volet 159.
- D : santaldrillkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec jalons coches.

### 15883 santalsealkit

- Role : Santals de pagode : registre canonique signe pour la famille santal, acteur direct du volet 159.
- D : santalplankkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec signature locale.

### 15884 santalgatekit

- Role : Santals de pagode : porte d acces avec erreurs explicites et reprise a la barre pour la famille santal, acteur direct du volet 159.
- D : santalsealkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec permissions explicites.

### 15885 santallogkit

- Role : Santals de pagode : journal avec rotation et lecture rejouable pour la famille santal, acteur direct du volet 159.
- D : santalgatekit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec retention parametree.

### 15886 santalpickkit

- Role : Santals de pagode : echantillonneur selectif pondere pour la famille santal, acteur direct du volet 159.
- D : santallogkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec poids ajustables.

### 15887 santalfoldkit

- Role : Santals de pagode : pliage de cas identiques avec consommation pour la famille santal, acteur direct du volet 159.
- D : santalpickkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec prises finies.

### 15888 santalmarkkit

- Role : Santals de pagode : marqueur et recherche rapide par empreinte pour la famille santal, acteur direct du volet 159.
- D : santalfoldkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec empreintes stables.

### 15889 santalguardkit

- Role : Santals de pagode : sentinelle a seuils avec reprise mesuree pour la famille santal, acteur direct du volet 159.
- D : santalmarkkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec escalation encadree.

### 15890 santalledgerkit

- Role : Santals de pagode : etat des evenements horodate pour la famille santal, acteur direct du volet 159.
- D : santalguardkit, quetzalledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille santal gagne un mode differentiel avec export nettoye.

## Lot 1590 (gouvernance bilan des 15900) (monolithes 15891 a 15900) —

### 15891 sapajouplankkit

- Role : gouvernance bilan des 15900 : cadre de resultats planifies et revus pour la famille sapajou, acteur direct du volet 159.
- D : learningkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec jalons coches.

### 15892 sapajousealkit

- Role : gouvernance bilan des 15900 : registre canonique signe pour la famille sapajou, acteur direct du volet 159.
- D : sapajouplankkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec signature locale.

### 15893 sapajougatekit

- Role : gouvernance bilan des 15900 : porte d acces avec erreurs explicites et reprise a la barre pour la famille sapajou, acteur direct du volet 159.
- D : sapajousealkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec permissions explicites.

### 15894 sapajoulogkit

- Role : gouvernance bilan des 15900 : journal avec rotation et lecture rejouable pour la famille sapajou, acteur direct du volet 159.
- D : sapajougatekit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec retention parametree.

### 15895 sapajoupickkit

- Role : gouvernance bilan des 15900 : echantillonneur selectif pondere pour la famille sapajou, acteur direct du volet 159.
- D : sapajoulogkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec poids ajustables.

### 15896 sapajoufoldkit

- Role : gouvernance bilan des 15900 : pliage de cas identiques avec consommation pour la famille sapajou, acteur direct du volet 159.
- D : sapajoupickkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec prises finies.

### 15897 sapajoumarkkit

- Role : gouvernance bilan des 15900 : marqueur et recherche rapide par empreinte pour la famille sapajou, acteur direct du volet 159.
- D : sapajoufoldkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec empreintes stables.

### 15898 sapajouguardkit

- Role : gouvernance bilan des 15900 : sentinelle a seuils avec reprise mesuree pour la famille sapajou, acteur direct du volet 159.
- D : sapajoumarkkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec escalation encadree.

### 15899 sapajouledgerkit

- Role : gouvernance bilan des 15900 : etat des evenements horodate pour la famille sapajou, acteur direct du volet 159.
- D : sapajouguardkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec export nettoye.

### 15900 sapajoudrillkit

- Role : gouvernance bilan des 15900 : exercice complet de bout en bout avec rapport pour la famille sapajou, acteur direct du volet 159.
- D : sapajouledgerkit, raphanusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapajou gagne un mode differentiel avec scenarios tournes.  
Fin du volet 159 (15801 a 15900).