# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 145 (14401 a 14500)

Volet 145 : 100 monolithes numerotes de 14401 a 14500, dependances et noms verifies mecaniquement contre les volets 1 a 144 (volets 1 a 144), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 144, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 14500.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 144 issus des canvases livres, ranges de 1441 a 1450 avec rappel des volets 1 a 144 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

caroube|Caroubes de kiosque  
carvi|Carvis de lambris  
cataire|Cataires de marchand  
cedre|Cedres de niche  
centelle|Centelles de poteau  
chapelure|Chapelures de parquet  
chataigne|Chataignes de quartz  
chervis|Chervis de rivage  
cheveche|Cheveches de sablier  
chiendent|Chiendents de tunnel

## Lot 1441 (Caroubes de kiosque) (monolithes 14401 a 14410) —

### 14401 caroubesealkit

- Role : Caroubes de kiosque : registre canonique signe pour la famille caroube, acteur direct du volet 145.
- D : learningkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec signature locale.

### 14402 caroubegatekit

- Role : Caroubes de kiosque : porte d acces avec erreurs explicites et reprise a la barre pour la famille caroube, acteur direct du volet 145.
- D : caroubesealkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec permissions explicites.

### 14403 caroubelogkit

- Role : Caroubes de kiosque : journal avec rotation et lecture rejouable pour la famille caroube, acteur direct du volet 145.
- D : caroubegatekit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec retention parametree.

### 14404 caroubepickkit

- Role : Caroubes de kiosque : echantillonneur selectif pondere pour la famille caroube, acteur direct du volet 145.
- D : caroubelogkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec poids ajustables.

### 14405 caroubefoldkit

- Role : Caroubes de kiosque : pliage de cas identiques avec consommation pour la famille caroube, acteur direct du volet 145.
- D : caroubepickkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec prises finies.

### 14406 caroubemarkkit

- Role : Caroubes de kiosque : marqueur et recherche rapide par empreinte pour la famille caroube, acteur direct du volet 145.
- D : caroubefoldkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec empreintes stables.

### 14407 caroubeguardkit

- Role : Caroubes de kiosque : sentinelle a seuils avec reprise mesuree pour la famille caroube, acteur direct du volet 145.
- D : caroubemarkkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec escalation encadree.

### 14408 caroubeledgerkit

- Role : Caroubes de kiosque : etat des evenements horodate pour la famille caroube, acteur direct du volet 145.
- D : caroubeguardkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec export nettoye.

### 14409 caroubedrillkit

- Role : Caroubes de kiosque : exercice complet de bout en bout avec rapport pour la famille caroube, acteur direct du volet 145.
- D : caroubeledgerkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec scenarios tournes.

### 14410 caroubeplankkit

- Role : Caroubes de kiosque : cadre de resultats planifies et revus pour la famille caroube, acteur direct du volet 145.
- D : caroubedrillkit, bergamoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caroube gagne un mode differentiel avec jalons coches.

## Lot 1442 (Carvis de lambris) (monolithes 14411 a 14420) —

### 14411 carvigatekit

- Role : Carvis de lambris : porte d acces avec erreurs explicites et reprise a la barre pour la famille carvi, acteur direct du volet 145.
- D : learningkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec permissions explicites.

### 14412 carvilogkit

- Role : Carvis de lambris : journal avec rotation et lecture rejouable pour la famille carvi, acteur direct du volet 145.
- D : carvigatekit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec retention parametree.

### 14413 carvipickkit

- Role : Carvis de lambris : echantillonneur selectif pondere pour la famille carvi, acteur direct du volet 145.
- D : carvilogkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec poids ajustables.

### 14414 carvifoldkit

- Role : Carvis de lambris : pliage de cas identiques avec consommation pour la famille carvi, acteur direct du volet 145.
- D : carvipickkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec prises finies.

### 14415 carvimarkkit

- Role : Carvis de lambris : marqueur et recherche rapide par empreinte pour la famille carvi, acteur direct du volet 145.
- D : carvifoldkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec empreintes stables.

### 14416 carviguardkit

- Role : Carvis de lambris : sentinelle a seuils avec reprise mesuree pour la famille carvi, acteur direct du volet 145.
- D : carvimarkkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec escalation encadree.

### 14417 carviledgerkit

- Role : Carvis de lambris : etat des evenements horodate pour la famille carvi, acteur direct du volet 145.
- D : carviguardkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec export nettoye.

### 14418 carvidrillkit

- Role : Carvis de lambris : exercice complet de bout en bout avec rapport pour la famille carvi, acteur direct du volet 145.
- D : carviledgerkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec scenarios tournes.

### 14419 carviplankkit

- Role : Carvis de lambris : cadre de resultats planifies et revus pour la famille carvi, acteur direct du volet 145.
- D : carvidrillkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec jalons coches.

### 14420 carvisealkit

- Role : Carvis de lambris : registre canonique signe pour la famille carvi, acteur direct du volet 145.
- D : carviplankkit, bissapsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carvi gagne un mode differentiel avec signature locale.

## Lot 1443 (Cataires de marchand) (monolithes 14421 a 14430) —

### 14421 catairelogkit

- Role : Cataires de marchand : journal avec rotation et lecture rejouable pour la famille cataire, acteur direct du volet 145.
- D : learningkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec retention parametree.

### 14422 catairepickkit

- Role : Cataires de marchand : echantillonneur selectif pondere pour la famille cataire, acteur direct du volet 145.
- D : catairelogkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec poids ajustables.

### 14423 catairefoldkit

- Role : Cataires de marchand : pliage de cas identiques avec consommation pour la famille cataire, acteur direct du volet 145.
- D : catairepickkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec prises finies.

### 14424 catairemarkkit

- Role : Cataires de marchand : marqueur et recherche rapide par empreinte pour la famille cataire, acteur direct du volet 145.
- D : catairefoldkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec empreintes stables.

### 14425 cataireguardkit

- Role : Cataires de marchand : sentinelle a seuils avec reprise mesuree pour la famille cataire, acteur direct du volet 145.
- D : catairemarkkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec escalation encadree.

### 14426 cataireledgerkit

- Role : Cataires de marchand : etat des evenements horodate pour la famille cataire, acteur direct du volet 145.
- D : cataireguardkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec export nettoye.

### 14427 catairedrillkit

- Role : Cataires de marchand : exercice complet de bout en bout avec rapport pour la famille cataire, acteur direct du volet 145.
- D : cataireledgerkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec scenarios tournes.

### 14428 cataireplankkit

- Role : Cataires de marchand : cadre de resultats planifies et revus pour la famille cataire, acteur direct du volet 145.
- D : catairedrillkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec jalons coches.

### 14429 catairesealkit

- Role : Cataires de marchand : registre canonique signe pour la famille cataire, acteur direct du volet 145.
- D : cataireplankkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec signature locale.

### 14430 catairegatekit

- Role : Cataires de marchand : porte d acces avec erreurs explicites et reprise a la barre pour la famille cataire, acteur direct du volet 145.
- D : catairesealkit, boucagegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cataire gagne un mode differentiel avec permissions explicites.

## Lot 1444 (Cedres de niche) (monolithes 14431 a 14440) —

### 14431 cedrepickkit

- Role : Cedres de niche : echantillonneur selectif pondere pour la famille cedre, acteur direct du volet 145.
- D : learningkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec poids ajustables.

### 14432 cedrefoldkit

- Role : Cedres de niche : pliage de cas identiques avec consommation pour la famille cedre, acteur direct du volet 145.
- D : cedrepickkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec prises finies.

### 14433 cedremarkkit

- Role : Cedres de niche : marqueur et recherche rapide par empreinte pour la famille cedre, acteur direct du volet 145.
- D : cedrefoldkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec empreintes stables.

### 14434 cedreguardkit

- Role : Cedres de niche : sentinelle a seuils avec reprise mesuree pour la famille cedre, acteur direct du volet 145.
- D : cedremarkkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec escalation encadree.

### 14435 cedreledgerkit

- Role : Cedres de niche : etat des evenements horodate pour la famille cedre, acteur direct du volet 145.
- D : cedreguardkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec export nettoye.

### 14436 cedredrillkit

- Role : Cedres de niche : exercice complet de bout en bout avec rapport pour la famille cedre, acteur direct du volet 145.
- D : cedreledgerkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec scenarios tournes.

### 14437 cedreplankkit

- Role : Cedres de niche : cadre de resultats planifies et revus pour la famille cedre, acteur direct du volet 145.
- D : cedredrillkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec jalons coches.

### 14438 cedresealkit

- Role : Cedres de niche : registre canonique signe pour la famille cedre, acteur direct du volet 145.
- D : cedreplankkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec signature locale.

### 14439 cedregatekit

- Role : Cedres de niche : porte d acces avec erreurs explicites et reprise a la barre pour la famille cedre, acteur direct du volet 145.
- D : cedresealkit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec permissions explicites.

### 14440 cedrelogkit

- Role : Cedres de niche : journal avec rotation et lecture rejouable pour la famille cedre, acteur direct du volet 145.
- D : cedregatekit, bouleaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cedre gagne un mode differentiel avec retention parametree.

## Lot 1445 (Centelles de poteau) (monolithes 14441 a 14450) —

### 14441 centellefoldkit

- Role : Centelles de poteau : pliage de cas identiques avec consommation pour la famille centelle, acteur direct du volet 145.
- D : learningkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec prises finies.

### 14442 centellemarkkit

- Role : Centelles de poteau : marqueur et recherche rapide par empreinte pour la famille centelle, acteur direct du volet 145.
- D : centellefoldkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec empreintes stables.

### 14443 centelleguardkit

- Role : Centelles de poteau : sentinelle a seuils avec reprise mesuree pour la famille centelle, acteur direct du volet 145.
- D : centellemarkkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec escalation encadree.

### 14444 centelleledgerkit

- Role : Centelles de poteau : etat des evenements horodate pour la famille centelle, acteur direct du volet 145.
- D : centelleguardkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec export nettoye.

### 14445 centelledrillkit

- Role : Centelles de poteau : exercice complet de bout en bout avec rapport pour la famille centelle, acteur direct du volet 145.
- D : centelleledgerkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec scenarios tournes.

### 14446 centelleplankkit

- Role : Centelles de poteau : cadre de resultats planifies et revus pour la famille centelle, acteur direct du volet 145.
- D : centelledrillkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec jalons coches.

### 14447 centellesealkit

- Role : Centelles de poteau : registre canonique signe pour la famille centelle, acteur direct du volet 145.
- D : centelleplankkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec signature locale.

### 14448 centellegatekit

- Role : Centelles de poteau : porte d acces avec erreurs explicites et reprise a la barre pour la famille centelle, acteur direct du volet 145.
- D : centellesealkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec permissions explicites.

### 14449 centellelogkit

- Role : Centelles de poteau : journal avec rotation et lecture rejouable pour la famille centelle, acteur direct du volet 145.
- D : centellegatekit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec retention parametree.

### 14450 centellepickkit

- Role : Centelles de poteau : echantillonneur selectif pondere pour la famille centelle, acteur direct du volet 145.
- D : centellelogkit, bousierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille centelle gagne un mode differentiel avec poids ajustables.

## Lot 1446 (Chapelures de parquet) (monolithes 14451 a 14460) —

### 14451 chapeluremarkkit

- Role : Chapelures de parquet : marqueur et recherche rapide par empreinte pour la famille chapelure, acteur direct du volet 145.
- D : learningkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec empreintes stables.

### 14452 chapelureguardkit

- Role : Chapelures de parquet : sentinelle a seuils avec reprise mesuree pour la famille chapelure, acteur direct du volet 145.
- D : chapeluremarkkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec escalation encadree.

### 14453 chapelureledgerkit

- Role : Chapelures de parquet : etat des evenements horodate pour la famille chapelure, acteur direct du volet 145.
- D : chapelureguardkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec export nettoye.

### 14454 chapeluredrillkit

- Role : Chapelures de parquet : exercice complet de bout en bout avec rapport pour la famille chapelure, acteur direct du volet 145.
- D : chapelureledgerkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec scenarios tournes.

### 14455 chapelureplankkit

- Role : Chapelures de parquet : cadre de resultats planifies et revus pour la famille chapelure, acteur direct du volet 145.
- D : chapeluredrillkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec jalons coches.

### 14456 chapeluresealkit

- Role : Chapelures de parquet : registre canonique signe pour la famille chapelure, acteur direct du volet 145.
- D : chapelureplankkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec signature locale.

### 14457 chapeluregatekit

- Role : Chapelures de parquet : porte d acces avec erreurs explicites et reprise a la barre pour la famille chapelure, acteur direct du volet 145.
- D : chapeluresealkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec permissions explicites.

### 14458 chapelurelogkit

- Role : Chapelures de parquet : journal avec rotation et lecture rejouable pour la famille chapelure, acteur direct du volet 145.
- D : chapeluregatekit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec retention parametree.

### 14459 chapelurepickkit

- Role : Chapelures de parquet : echantillonneur selectif pondere pour la famille chapelure, acteur direct du volet 145.
- D : chapelurelogkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec poids ajustables.

### 14460 chapelurefoldkit

- Role : Chapelures de parquet : pliage de cas identiques avec consommation pour la famille chapelure, acteur direct du volet 145.
- D : chapelurepickkit, buglossefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chapelure gagne un mode differentiel avec prises finies.

## Lot 1447 (Chataignes de quartz) (monolithes 14461 a 14470) —

### 14461 chataigneguardkit

- Role : Chataignes de quartz : sentinelle a seuils avec reprise mesuree pour la famille chataigne, acteur direct du volet 145.
- D : learningkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec escalation encadree.

### 14462 chataigneledgerkit

- Role : Chataignes de quartz : etat des evenements horodate pour la famille chataigne, acteur direct du volet 145.
- D : chataigneguardkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec export nettoye.

### 14463 chataignedrillkit

- Role : Chataignes de quartz : exercice complet de bout en bout avec rapport pour la famille chataigne, acteur direct du volet 145.
- D : chataigneledgerkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec scenarios tournes.

### 14464 chataigneplankkit

- Role : Chataignes de quartz : cadre de resultats planifies et revus pour la famille chataigne, acteur direct du volet 145.
- D : chataignedrillkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec jalons coches.

### 14465 chataignesealkit

- Role : Chataignes de quartz : registre canonique signe pour la famille chataigne, acteur direct du volet 145.
- D : chataigneplankkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec signature locale.

### 14466 chataignegatekit

- Role : Chataignes de quartz : porte d acces avec erreurs explicites et reprise a la barre pour la famille chataigne, acteur direct du volet 145.
- D : chataignesealkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec permissions explicites.

### 14467 chataignelogkit

- Role : Chataignes de quartz : journal avec rotation et lecture rejouable pour la famille chataigne, acteur direct du volet 145.
- D : chataignegatekit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec retention parametree.

### 14468 chataignepickkit

- Role : Chataignes de quartz : echantillonneur selectif pondere pour la famille chataigne, acteur direct du volet 145.
- D : chataignelogkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec poids ajustables.

### 14469 chataignefoldkit

- Role : Chataignes de quartz : pliage de cas identiques avec consommation pour la famille chataigne, acteur direct du volet 145.
- D : chataignepickkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec prises finies.

### 14470 chataignemarkkit

- Role : Chataignes de quartz : marqueur et recherche rapide par empreinte pour la famille chataigne, acteur direct du volet 145.
- D : chataignefoldkit, cacaomarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chataigne gagne un mode differentiel avec empreintes stables.

## Lot 1448 (Chervis de rivage) (monolithes 14471 a 14480) —

### 14471 chervisledgerkit

- Role : Chervis de rivage : etat des evenements horodate pour la famille chervis, acteur direct du volet 145.
- D : learningkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec export nettoye.

### 14472 chervisdrillkit

- Role : Chervis de rivage : exercice complet de bout en bout avec rapport pour la famille chervis, acteur direct du volet 145.
- D : chervisledgerkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec scenarios tournes.

### 14473 chervisplankkit

- Role : Chervis de rivage : cadre de resultats planifies et revus pour la famille chervis, acteur direct du volet 145.
- D : chervisdrillkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec jalons coches.

### 14474 chervissealkit

- Role : Chervis de rivage : registre canonique signe pour la famille chervis, acteur direct du volet 145.
- D : chervisplankkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec signature locale.

### 14475 chervisgatekit

- Role : Chervis de rivage : porte d acces avec erreurs explicites et reprise a la barre pour la famille chervis, acteur direct du volet 145.
- D : chervissealkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec permissions explicites.

### 14476 chervislogkit

- Role : Chervis de rivage : journal avec rotation et lecture rejouable pour la famille chervis, acteur direct du volet 145.
- D : chervisgatekit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec retention parametree.

### 14477 chervispickkit

- Role : Chervis de rivage : echantillonneur selectif pondere pour la famille chervis, acteur direct du volet 145.
- D : chervislogkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec poids ajustables.

### 14478 chervisfoldkit

- Role : Chervis de rivage : pliage de cas identiques avec consommation pour la famille chervis, acteur direct du volet 145.
- D : chervispickkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec prises finies.

### 14479 chervismarkkit

- Role : Chervis de rivage : marqueur et recherche rapide par empreinte pour la famille chervis, acteur direct du volet 145.
- D : chervisfoldkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec empreintes stables.

### 14480 chervisguardkit

- Role : Chervis de rivage : sentinelle a seuils avec reprise mesuree pour la famille chervis, acteur direct du volet 145.
- D : chervismarkkit, calamentguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chervis gagne un mode differentiel avec escalation encadree.

## Lot 1449 (Cheveches de sablier) (monolithes 14481 a 14490) —

### 14481 chevechedrillkit

- Role : Cheveches de sablier : exercice complet de bout en bout avec rapport pour la famille cheveche, acteur direct du volet 145.
- D : learningkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec scenarios tournes.

### 14482 chevecheplankkit

- Role : Cheveches de sablier : cadre de resultats planifies et revus pour la famille cheveche, acteur direct du volet 145.
- D : chevechedrillkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec jalons coches.

### 14483 chevechesealkit

- Role : Cheveches de sablier : registre canonique signe pour la famille cheveche, acteur direct du volet 145.
- D : chevecheplankkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec signature locale.

### 14484 chevechegatekit

- Role : Cheveches de sablier : porte d acces avec erreurs explicites et reprise a la barre pour la famille cheveche, acteur direct du volet 145.
- D : chevechesealkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec permissions explicites.

### 14485 chevechelogkit

- Role : Cheveches de sablier : journal avec rotation et lecture rejouable pour la famille cheveche, acteur direct du volet 145.
- D : chevechegatekit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec retention parametree.

### 14486 chevechepickkit

- Role : Cheveches de sablier : echantillonneur selectif pondere pour la famille cheveche, acteur direct du volet 145.
- D : chevechelogkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec poids ajustables.

### 14487 chevechefoldkit

- Role : Cheveches de sablier : pliage de cas identiques avec consommation pour la famille cheveche, acteur direct du volet 145.
- D : chevechepickkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec prises finies.

### 14488 chevechemarkkit

- Role : Cheveches de sablier : marqueur et recherche rapide par empreinte pour la famille cheveche, acteur direct du volet 145.
- D : chevechefoldkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec empreintes stables.

### 14489 chevecheguardkit

- Role : Cheveches de sablier : sentinelle a seuils avec reprise mesuree pour la famille cheveche, acteur direct du volet 145.
- D : chevechemarkkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec escalation encadree.

### 14490 chevecheledgerkit

- Role : Cheveches de sablier : etat des evenements horodate pour la famille cheveche, acteur direct du volet 145.
- D : chevecheguardkit, camelineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cheveche gagne un mode differentiel avec export nettoye.

## Lot 1450 (gouvernance bilan des 14500) (monolithes 14491 a 14500) —

### 14491 chiendentplankkit

- Role : gouvernance bilan des 14500 : cadre de resultats planifies et revus pour la famille chiendent, acteur direct du volet 145.
- D : learningkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec jalons coches.

### 14492 chiendentsealkit

- Role : gouvernance bilan des 14500 : registre canonique signe pour la famille chiendent, acteur direct du volet 145.
- D : chiendentplankkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec signature locale.

### 14493 chiendentgatekit

- Role : gouvernance bilan des 14500 : porte d acces avec erreurs explicites et reprise a la barre pour la famille chiendent, acteur direct du volet 145.
- D : chiendentsealkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec permissions explicites.

### 14494 chiendentlogkit

- Role : gouvernance bilan des 14500 : journal avec rotation et lecture rejouable pour la famille chiendent, acteur direct du volet 145.
- D : chiendentgatekit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec retention parametree.

### 14495 chiendentpickkit

- Role : gouvernance bilan des 14500 : echantillonneur selectif pondere pour la famille chiendent, acteur direct du volet 145.
- D : chiendentlogkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec poids ajustables.

### 14496 chiendentfoldkit

- Role : gouvernance bilan des 14500 : pliage de cas identiques avec consommation pour la famille chiendent, acteur direct du volet 145.
- D : chiendentpickkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec prises finies.

### 14497 chiendentmarkkit

- Role : gouvernance bilan des 14500 : marqueur et recherche rapide par empreinte pour la famille chiendent, acteur direct du volet 145.
- D : chiendentfoldkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec empreintes stables.

### 14498 chiendentguardkit

- Role : gouvernance bilan des 14500 : sentinelle a seuils avec reprise mesuree pour la famille chiendent, acteur direct du volet 145.
- D : chiendentmarkkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec escalation encadree.

### 14499 chiendentledgerkit

- Role : gouvernance bilan des 14500 : etat des evenements horodate pour la famille chiendent, acteur direct du volet 145.
- D : chiendentguardkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec export nettoye.

### 14500 chiendentdrillkit

- Role : gouvernance bilan des 14500 : exercice complet de bout en bout avec rapport pour la famille chiendent, acteur direct du volet 145.
- D : chiendentledgerkit, capillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille chiendent gagne un mode differentiel avec scenarios tournes.  
Fin du volet 145 (14401 a 14500).