# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 285 (28401 a 28500)

Volet 285 : 100 monolithes numerotes de 28401 a 28500, dependances et noms verifies mecaniquement contre les volets 1 a 284 (volets 1 a 284), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 284, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 28500.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 284 issus des canvases livres, ranges de 2840 a 2850 avec rappel des volets 1 a 284 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

galop|Galops de manege  
gambade|Gambades de pre  
gargouille|Gargouilles de chevet  
garnement|Garnements de ruelle  
gaufre|Gaufres de foire  
gelinotte|Gelinottes de taillis  
gemmage|Gemmages de pineraie  
genette|Genettes de maquis  
girafe|Girafes de mangeoire de parc  
gui|Guis de rameau de foret

## Lot 2840 (Galops de manege) (monolithes 28401 a 28410) —

### 28401 galopsealkit

- Role : Galops de manege : registre canonique signe pour la famille galop, acteur direct du volet 285.
- D : learningkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec signature locale.

### 28402 galopgatekit

- Role : Galops de manege : porte d acces avec erreurs explicites et reprise a la barre pour la famille galop, acteur direct du volet 285.
- D : galopsealkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec permissions explicites.

### 28403 galoplogkit

- Role : Galops de manege : journal avec rotation et lecture rejouable pour la famille galop, acteur direct du volet 285.
- D : galopgatekit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec retention parametree.

### 28404 galoppickkit

- Role : Galops de manege : echantillonneur selectif pondere pour la famille galop, acteur direct du volet 285.
- D : galoplogkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec poids ajustables.

### 28405 galopfoldkit

- Role : Galops de manege : pliage de cas identiques avec consommation pour la famille galop, acteur direct du volet 285.
- D : galoppickkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec prises finies.

### 28406 galopmarkkit

- Role : Galops de manege : marqueur et recherche rapide par empreinte pour la famille galop, acteur direct du volet 285.
- D : galopfoldkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec empreintes stables.

### 28407 galopguardkit

- Role : Galops de manege : sentinelle a seuils avec reprise mesuree pour la famille galop, acteur direct du volet 285.
- D : galopmarkkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec escalation encadree.

### 28408 galopledgerkit

- Role : Galops de manege : etat des evenements horodate pour la famille galop, acteur direct du volet 285.
- D : galopguardkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec export nettoye.

### 28409 galopdrillkit

- Role : Galops de manege : exercice complet de bout en bout avec rapport pour la famille galop, acteur direct du volet 285.
- D : galopledgerkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec scenarios tournes.

### 28410 galopplankkit

- Role : Galops de manege : cadre de resultats planifies et revus pour la famille galop, acteur direct du volet 285.
- D : galopdrillkit, fanfareplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galop gagne un mode differentiel avec jalons coches.

## Lot 2841 (Gambades de pre) (monolithes 28411 a 28420) —

### 28411 gambadegatekit

- Role : Gambades de pre : porte d acces avec erreurs explicites et reprise a la barre pour la famille gambade, acteur direct du volet 285.
- D : learningkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec permissions explicites.

### 28412 gambadelogkit

- Role : Gambades de pre : journal avec rotation et lecture rejouable pour la famille gambade, acteur direct du volet 285.
- D : gambadegatekit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec retention parametree.

### 28413 gambadepickkit

- Role : Gambades de pre : echantillonneur selectif pondere pour la famille gambade, acteur direct du volet 285.
- D : gambadelogkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec poids ajustables.

### 28414 gambadefoldkit

- Role : Gambades de pre : pliage de cas identiques avec consommation pour la famille gambade, acteur direct du volet 285.
- D : gambadepickkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec prises finies.

### 28415 gambademarkkit

- Role : Gambades de pre : marqueur et recherche rapide par empreinte pour la famille gambade, acteur direct du volet 285.
- D : gambadefoldkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec empreintes stables.

### 28416 gambadeguardkit

- Role : Gambades de pre : sentinelle a seuils avec reprise mesuree pour la famille gambade, acteur direct du volet 285.
- D : gambademarkkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec escalation encadree.

### 28417 gambadeledgerkit

- Role : Gambades de pre : etat des evenements horodate pour la famille gambade, acteur direct du volet 285.
- D : gambadeguardkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec export nettoye.

### 28418 gambadedrillkit

- Role : Gambades de pre : exercice complet de bout en bout avec rapport pour la famille gambade, acteur direct du volet 285.
- D : gambadeledgerkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec scenarios tournes.

### 28419 gambadeplankkit

- Role : Gambades de pre : cadre de resultats planifies et revus pour la famille gambade, acteur direct du volet 285.
- D : gambadedrillkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec jalons coches.

### 28420 gambadesealkit

- Role : Gambades de pre : registre canonique signe pour la famille gambade, acteur direct du volet 285.
- D : gambadeplankkit, farinesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gambade gagne un mode differentiel avec signature locale.

## Lot 2842 (Gargouilles de chevet) (monolithes 28421 a 28430) —

### 28421 gargouillelogkit

- Role : Gargouilles de chevet : journal avec rotation et lecture rejouable pour la famille gargouille, acteur direct du volet 285.
- D : learningkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec retention parametree.

### 28422 gargouillepickkit

- Role : Gargouilles de chevet : echantillonneur selectif pondere pour la famille gargouille, acteur direct du volet 285.
- D : gargouillelogkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec poids ajustables.

### 28423 gargouillefoldkit

- Role : Gargouilles de chevet : pliage de cas identiques avec consommation pour la famille gargouille, acteur direct du volet 285.
- D : gargouillepickkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec prises finies.

### 28424 gargouillemarkkit

- Role : Gargouilles de chevet : marqueur et recherche rapide par empreinte pour la famille gargouille, acteur direct du volet 285.
- D : gargouillefoldkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec empreintes stables.

### 28425 gargouilleguardkit

- Role : Gargouilles de chevet : sentinelle a seuils avec reprise mesuree pour la famille gargouille, acteur direct du volet 285.
- D : gargouillemarkkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec escalation encadree.

### 28426 gargouilleledgerkit

- Role : Gargouilles de chevet : etat des evenements horodate pour la famille gargouille, acteur direct du volet 285.
- D : gargouilleguardkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec export nettoye.

### 28427 gargouilledrillkit

- Role : Gargouilles de chevet : exercice complet de bout en bout avec rapport pour la famille gargouille, acteur direct du volet 285.
- D : gargouilleledgerkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec scenarios tournes.

### 28428 gargouilleplankkit

- Role : Gargouilles de chevet : cadre de resultats planifies et revus pour la famille gargouille, acteur direct du volet 285.
- D : gargouilledrillkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec jalons coches.

### 28429 gargouillesealkit

- Role : Gargouilles de chevet : registre canonique signe pour la famille gargouille, acteur direct du volet 285.
- D : gargouilleplankkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec signature locale.

### 28430 gargouillegatekit

- Role : Gargouilles de chevet : porte d acces avec erreurs explicites et reprise a la barre pour la famille gargouille, acteur direct du volet 285.
- D : gargouillesealkit, faucongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gargouille gagne un mode differentiel avec permissions explicites.

## Lot 2843 (Garnements de ruelle) (monolithes 28431 a 28440) —

### 28431 garnementpickkit

- Role : Garnements de ruelle : echantillonneur selectif pondere pour la famille garnement, acteur direct du volet 285.
- D : learningkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec poids ajustables.

### 28432 garnementfoldkit

- Role : Garnements de ruelle : pliage de cas identiques avec consommation pour la famille garnement, acteur direct du volet 285.
- D : garnementpickkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec prises finies.

### 28433 garnementmarkkit

- Role : Garnements de ruelle : marqueur et recherche rapide par empreinte pour la famille garnement, acteur direct du volet 285.
- D : garnementfoldkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec empreintes stables.

### 28434 garnementguardkit

- Role : Garnements de ruelle : sentinelle a seuils avec reprise mesuree pour la famille garnement, acteur direct du volet 285.
- D : garnementmarkkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec escalation encadree.

### 28435 garnementledgerkit

- Role : Garnements de ruelle : etat des evenements horodate pour la famille garnement, acteur direct du volet 285.
- D : garnementguardkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec export nettoye.

### 28436 garnementdrillkit

- Role : Garnements de ruelle : exercice complet de bout en bout avec rapport pour la famille garnement, acteur direct du volet 285.
- D : garnementledgerkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec scenarios tournes.

### 28437 garnementplankkit

- Role : Garnements de ruelle : cadre de resultats planifies et revus pour la famille garnement, acteur direct du volet 285.
- D : garnementdrillkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec jalons coches.

### 28438 garnementsealkit

- Role : Garnements de ruelle : registre canonique signe pour la famille garnement, acteur direct du volet 285.
- D : garnementplankkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec signature locale.

### 28439 garnementgatekit

- Role : Garnements de ruelle : porte d acces avec erreurs explicites et reprise a la barre pour la famille garnement, acteur direct du volet 285.
- D : garnementsealkit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec permissions explicites.

### 28440 garnementlogkit

- Role : Garnements de ruelle : journal avec rotation et lecture rejouable pour la famille garnement, acteur direct du volet 285.
- D : garnementgatekit, faveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille garnement gagne un mode differentiel avec retention parametree.

## Lot 2844 (Gaufres de foire) (monolithes 28441 a 28450) —

### 28441 gaufrefoldkit

- Role : Gaufres de foire : pliage de cas identiques avec consommation pour la famille gaufre, acteur direct du volet 285.
- D : learningkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec prises finies.

### 28442 gaufremarkkit

- Role : Gaufres de foire : marqueur et recherche rapide par empreinte pour la famille gaufre, acteur direct du volet 285.
- D : gaufrefoldkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec empreintes stables.

### 28443 gaufreguardkit

- Role : Gaufres de foire : sentinelle a seuils avec reprise mesuree pour la famille gaufre, acteur direct du volet 285.
- D : gaufremarkkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec escalation encadree.

### 28444 gaufreledgerkit

- Role : Gaufres de foire : etat des evenements horodate pour la famille gaufre, acteur direct du volet 285.
- D : gaufreguardkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec export nettoye.

### 28445 gaufredrillkit

- Role : Gaufres de foire : exercice complet de bout en bout avec rapport pour la famille gaufre, acteur direct du volet 285.
- D : gaufreledgerkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec scenarios tournes.

### 28446 gaufreplankkit

- Role : Gaufres de foire : cadre de resultats planifies et revus pour la famille gaufre, acteur direct du volet 285.
- D : gaufredrillkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec jalons coches.

### 28447 gaufresealkit

- Role : Gaufres de foire : registre canonique signe pour la famille gaufre, acteur direct du volet 285.
- D : gaufreplankkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec signature locale.

### 28448 gaufregatekit

- Role : Gaufres de foire : porte d acces avec erreurs explicites et reprise a la barre pour la famille gaufre, acteur direct du volet 285.
- D : gaufresealkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec permissions explicites.

### 28449 gaufrelogkit

- Role : Gaufres de foire : journal avec rotation et lecture rejouable pour la famille gaufre, acteur direct du volet 285.
- D : gaufregatekit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec retention parametree.

### 28450 gaufrepickkit

- Role : Gaufres de foire : echantillonneur selectif pondere pour la famille gaufre, acteur direct du volet 285.
- D : gaufrelogkit, ferblantierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaufre gagne un mode differentiel avec poids ajustables.

## Lot 2845 (Gelinottes de taillis) (monolithes 28451 a 28460) —

### 28451 gelinottemarkkit

- Role : Gelinottes de taillis : marqueur et recherche rapide par empreinte pour la famille gelinotte, acteur direct du volet 285.
- D : learningkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec empreintes stables.

### 28452 gelinotteguardkit

- Role : Gelinottes de taillis : sentinelle a seuils avec reprise mesuree pour la famille gelinotte, acteur direct du volet 285.
- D : gelinottemarkkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec escalation encadree.

### 28453 gelinotteledgerkit

- Role : Gelinottes de taillis : etat des evenements horodate pour la famille gelinotte, acteur direct du volet 285.
- D : gelinotteguardkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec export nettoye.

### 28454 gelinottedrillkit

- Role : Gelinottes de taillis : exercice complet de bout en bout avec rapport pour la famille gelinotte, acteur direct du volet 285.
- D : gelinotteledgerkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec scenarios tournes.

### 28455 gelinotteplankkit

- Role : Gelinottes de taillis : cadre de resultats planifies et revus pour la famille gelinotte, acteur direct du volet 285.
- D : gelinottedrillkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec jalons coches.

### 28456 gelinottesealkit

- Role : Gelinottes de taillis : registre canonique signe pour la famille gelinotte, acteur direct du volet 285.
- D : gelinotteplankkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec signature locale.

### 28457 gelinottegatekit

- Role : Gelinottes de taillis : porte d acces avec erreurs explicites et reprise a la barre pour la famille gelinotte, acteur direct du volet 285.
- D : gelinottesealkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec permissions explicites.

### 28458 gelinottelogkit

- Role : Gelinottes de taillis : journal avec rotation et lecture rejouable pour la famille gelinotte, acteur direct du volet 285.
- D : gelinottegatekit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec retention parametree.

### 28459 gelinottepickkit

- Role : Gelinottes de taillis : echantillonneur selectif pondere pour la famille gelinotte, acteur direct du volet 285.
- D : gelinottelogkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec poids ajustables.

### 28460 gelinottefoldkit

- Role : Gelinottes de taillis : pliage de cas identiques avec consommation pour la famille gelinotte, acteur direct du volet 285.
- D : gelinottepickkit, figuefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gelinotte gagne un mode differentiel avec prises finies.

## Lot 2846 (Gemmages de pineraie) (monolithes 28461 a 28470) —

### 28461 gemmageguardkit

- Role : Gemmages de pineraie : sentinelle a seuils avec reprise mesuree pour la famille gemmage, acteur direct du volet 285.
- D : learningkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec escalation encadree.

### 28462 gemmageledgerkit

- Role : Gemmages de pineraie : etat des evenements horodate pour la famille gemmage, acteur direct du volet 285.
- D : gemmageguardkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec export nettoye.

### 28463 gemmagedrillkit

- Role : Gemmages de pineraie : exercice complet de bout en bout avec rapport pour la famille gemmage, acteur direct du volet 285.
- D : gemmageledgerkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec scenarios tournes.

### 28464 gemmageplankkit

- Role : Gemmages de pineraie : cadre de resultats planifies et revus pour la famille gemmage, acteur direct du volet 285.
- D : gemmagedrillkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec jalons coches.

### 28465 gemmagesealkit

- Role : Gemmages de pineraie : registre canonique signe pour la famille gemmage, acteur direct du volet 285.
- D : gemmageplankkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec signature locale.

### 28466 gemmagegatekit

- Role : Gemmages de pineraie : porte d acces avec erreurs explicites et reprise a la barre pour la famille gemmage, acteur direct du volet 285.
- D : gemmagesealkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec permissions explicites.

### 28467 gemmagelogkit

- Role : Gemmages de pineraie : journal avec rotation et lecture rejouable pour la famille gemmage, acteur direct du volet 285.
- D : gemmagegatekit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec retention parametree.

### 28468 gemmagepickkit

- Role : Gemmages de pineraie : echantillonneur selectif pondere pour la famille gemmage, acteur direct du volet 285.
- D : gemmagelogkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec poids ajustables.

### 28469 gemmagefoldkit

- Role : Gemmages de pineraie : pliage de cas identiques avec consommation pour la famille gemmage, acteur direct du volet 285.
- D : gemmagepickkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec prises finies.

### 28470 gemmagemarkkit

- Role : Gemmages de pineraie : marqueur et recherche rapide par empreinte pour la famille gemmage, acteur direct du volet 285.
- D : gemmagefoldkit, filaturemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gemmage gagne un mode differentiel avec empreintes stables.

## Lot 2847 (Genettes de maquis) (monolithes 28471 a 28480) —

### 28471 genetteledgerkit

- Role : Genettes de maquis : etat des evenements horodate pour la famille genette, acteur direct du volet 285.
- D : learningkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec export nettoye.

### 28472 genettedrillkit

- Role : Genettes de maquis : exercice complet de bout en bout avec rapport pour la famille genette, acteur direct du volet 285.
- D : genetteledgerkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec scenarios tournes.

### 28473 genetteplankkit

- Role : Genettes de maquis : cadre de resultats planifies et revus pour la famille genette, acteur direct du volet 285.
- D : genettedrillkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec jalons coches.

### 28474 genettesealkit

- Role : Genettes de maquis : registre canonique signe pour la famille genette, acteur direct du volet 285.
- D : genetteplankkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec signature locale.

### 28475 genettegatekit

- Role : Genettes de maquis : porte d acces avec erreurs explicites et reprise a la barre pour la famille genette, acteur direct du volet 285.
- D : genettesealkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec permissions explicites.

### 28476 genettelogkit

- Role : Genettes de maquis : journal avec rotation et lecture rejouable pour la famille genette, acteur direct du volet 285.
- D : genettegatekit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec retention parametree.

### 28477 genettepickkit

- Role : Genettes de maquis : echantillonneur selectif pondere pour la famille genette, acteur direct du volet 285.
- D : genettelogkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec poids ajustables.

### 28478 genettefoldkit

- Role : Genettes de maquis : pliage de cas identiques avec consommation pour la famille genette, acteur direct du volet 285.
- D : genettepickkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec prises finies.

### 28479 genettemarkkit

- Role : Genettes de maquis : marqueur et recherche rapide par empreinte pour la famille genette, acteur direct du volet 285.
- D : genettefoldkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec empreintes stables.

### 28480 genetteguardkit

- Role : Genettes de maquis : sentinelle a seuils avec reprise mesuree pour la famille genette, acteur direct du volet 285.
- D : genettemarkkit, flammeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille genette gagne un mode differentiel avec escalation encadree.

## Lot 2848 (Girafes de mangeoire de parc) (monolithes 28481 a 28490) —

### 28481 girafedrillkit

- Role : Girafes de mangeoire de parc : exercice complet de bout en bout avec rapport pour la famille girafe, acteur direct du volet 285.
- D : learningkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec scenarios tournes.

### 28482 girafeplankkit

- Role : Girafes de mangeoire de parc : cadre de resultats planifies et revus pour la famille girafe, acteur direct du volet 285.
- D : girafedrillkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec jalons coches.

### 28483 girafesealkit

- Role : Girafes de mangeoire de parc : registre canonique signe pour la famille girafe, acteur direct du volet 285.
- D : girafeplankkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec signature locale.

### 28484 girafegatekit

- Role : Girafes de mangeoire de parc : porte d acces avec erreurs explicites et reprise a la barre pour la famille girafe, acteur direct du volet 285.
- D : girafesealkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec permissions explicites.

### 28485 girafelogkit

- Role : Girafes de mangeoire de parc : journal avec rotation et lecture rejouable pour la famille girafe, acteur direct du volet 285.
- D : girafegatekit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec retention parametree.

### 28486 girafepickkit

- Role : Girafes de mangeoire de parc : echantillonneur selectif pondere pour la famille girafe, acteur direct du volet 285.
- D : girafelogkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec poids ajustables.

### 28487 girafefoldkit

- Role : Girafes de mangeoire de parc : pliage de cas identiques avec consommation pour la famille girafe, acteur direct du volet 285.
- D : girafepickkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec prises finies.

### 28488 girafemarkkit

- Role : Girafes de mangeoire de parc : marqueur et recherche rapide par empreinte pour la famille girafe, acteur direct du volet 285.
- D : girafefoldkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec empreintes stables.

### 28489 girafeguardkit

- Role : Girafes de mangeoire de parc : sentinelle a seuils avec reprise mesuree pour la famille girafe, acteur direct du volet 285.
- D : girafemarkkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec escalation encadree.

### 28490 girafeledgerkit

- Role : Girafes de mangeoire de parc : etat des evenements horodate pour la famille girafe, acteur direct du volet 285.
- D : girafeguardkit, forgeronledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girafe gagne un mode differentiel avec export nettoye.

## Lot 2849 (Guis de rameau de foret) (monolithes 28491 a 28500) —

### 28491 guiplankkit

- Role : Guis de rameau de foret : cadre de resultats planifies et revus pour la famille gui, acteur direct du volet 285.
- D : learningkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec jalons coches.

### 28492 guisealkit

- Role : Guis de rameau de foret : registre canonique signe pour la famille gui, acteur direct du volet 285.
- D : guiplankkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec signature locale.

### 28493 guigatekit

- Role : Guis de rameau de foret : porte d acces avec erreurs explicites et reprise a la barre pour la famille gui, acteur direct du volet 285.
- D : guisealkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec permissions explicites.

### 28494 guilogkit

- Role : Guis de rameau de foret : journal avec rotation et lecture rejouable pour la famille gui, acteur direct du volet 285.
- D : guigatekit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec retention parametree.

### 28495 guipickkit

- Role : Guis de rameau de foret : echantillonneur selectif pondere pour la famille gui, acteur direct du volet 285.
- D : guilogkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec poids ajustables.

### 28496 guifoldkit

- Role : Guis de rameau de foret : pliage de cas identiques avec consommation pour la famille gui, acteur direct du volet 285.
- D : guipickkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec prises finies.

### 28497 guimarkkit

- Role : Guis de rameau de foret : marqueur et recherche rapide par empreinte pour la famille gui, acteur direct du volet 285.
- D : guifoldkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec empreintes stables.

### 28498 guiguardkit

- Role : Guis de rameau de foret : sentinelle a seuils avec reprise mesuree pour la famille gui, acteur direct du volet 285.
- D : guimarkkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec escalation encadree.

### 28499 guiledgerkit

- Role : Guis de rameau de foret : etat des evenements horodate pour la famille gui, acteur direct du volet 285.
- D : guiguardkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, gaufre, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec export nettoye.

### 28500 guidrillkit

- Role : Guis de rameau de foret : exercice complet de bout en bout avec rapport pour la famille gui, acteur direct du volet 285.
- D : guiledgerkit, fougeraiedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, gaufre, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gui gagne un mode differentiel avec scenarios tournes.  
Fin du volet 285 (28401 a 28500).