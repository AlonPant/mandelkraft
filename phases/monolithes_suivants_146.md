# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 146 (14501 a 14600)

Volet 146 : 100 monolithes numerotes de 14501 a 14600, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 14600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 1451 a 1460 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

chondrille|Chondrilles de veston  
cochlaria|Cochlarias de zinc  
consoude|Consoudes de brouet  
cornouille|Cornouilles de cadran  
couleuvre|Couleuvres de damier  
courbaril|Courbarils de fumoir  
crapaudine|Crapaudines de goudron  
cressonnette|Cressonnettes de harnais  
crocus|Crocus de jargon  
cumin|Cumins de kayak

## Lot 1451 (Chondrilles de veston) (monolithes 14501 a 14510) —

### 14501 chondrillesealkit

- Role : Chondrilles de veston : registre canonique signe pour la famille chondrille, acteur direct du volet 146.
- D : learningkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec signature locale.

### 14502 chondrillegatekit

- Role : Chondrilles de veston : porte d acces avec erreurs explicites et reprise a la barre pour la famille chondrille, acteur direct du volet 146.
- D : chondrillesealkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec permissions explicites.

### 14503 chondrillelogkit

- Role : Chondrilles de veston : journal avec rotation et lecture rejouable pour la famille chondrille, acteur direct du volet 146.
- D : chondrillegatekit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec retention parametree.

### 14504 chondrillepickkit

- Role : Chondrilles de veston : echantillonneur selectif pondere pour la famille chondrille, acteur direct du volet 146.
- D : chondrillelogkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec poids ajustables.

### 14505 chondrillefoldkit

- Role : Chondrilles de veston : pliage de cas identiques avec consommation pour la famille chondrille, acteur direct du volet 146.
- D : chondrillepickkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec prises finies.

### 14506 chondrillemarkkit

- Role : Chondrilles de veston : marqueur et recherche rapide par empreinte pour la famille chondrille, acteur direct du volet 146.
- D : chondrillefoldkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec empreintes stables.

### 14507 chondrilleguardkit

- Role : Chondrilles de veston : sentinelle a seuils avec reprise mesuree pour la famille chondrille, acteur direct du volet 146.
- D : chondrillemarkkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec escalation encadree.

### 14508 chondrilleledgerkit

- Role : Chondrilles de veston : etat des evenements horodate pour la famille chondrille, acteur direct du volet 146.
- D : chondrilleguardkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec export nettoye.

### 14509 chondrilledrillkit

- Role : Chondrilles de veston : exercice complet de bout en bout avec rapport pour la famille chondrille, acteur direct du volet 146.
- D : chondrilleledgerkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec scenarios tournes.

### 14510 chondrilleplankkit

- Role : Chondrilles de veston : cadre de resultats planifies et revus pour la famille chondrille, acteur direct du volet 146.
- D : chondrilledrillkit, caroubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille chondrille gagne un mode differentiel avec jalons coches.

## Lot 1452 (Cochlarias de zinc) (monolithes 14511 a 14520) —

### 14511 cochlariagatekit

- Role : Cochlarias de zinc : porte d acces avec erreurs explicites et reprise a la barre pour la famille cochlaria, acteur direct du volet 146.
- D : learningkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec permissions explicites.

### 14512 cochlarialogkit

- Role : Cochlarias de zinc : journal avec rotation et lecture rejouable pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariagatekit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec retention parametree.

### 14513 cochlariapickkit

- Role : Cochlarias de zinc : echantillonneur selectif pondere pour la famille cochlaria, acteur direct du volet 146.
- D : cochlarialogkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec poids ajustables.

### 14514 cochlariafoldkit

- Role : Cochlarias de zinc : pliage de cas identiques avec consommation pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariapickkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec prises finies.

### 14515 cochlariamarkkit

- Role : Cochlarias de zinc : marqueur et recherche rapide par empreinte pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariafoldkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec empreintes stables.

### 14516 cochlariaguardkit

- Role : Cochlarias de zinc : sentinelle a seuils avec reprise mesuree pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariamarkkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec escalation encadree.

### 14517 cochlarialedgerkit

- Role : Cochlarias de zinc : etat des evenements horodate pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariaguardkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec export nettoye.

### 14518 cochlariadrillkit

- Role : Cochlarias de zinc : exercice complet de bout en bout avec rapport pour la famille cochlaria, acteur direct du volet 146.
- D : cochlarialedgerkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec scenarios tournes.

### 14519 cochlariaplankkit

- Role : Cochlarias de zinc : cadre de resultats planifies et revus pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariadrillkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec jalons coches.

### 14520 cochlariasealkit

- Role : Cochlarias de zinc : registre canonique signe pour la famille cochlaria, acteur direct du volet 146.
- D : cochlariaplankkit, carvisealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cochlaria gagne un mode differentiel avec signature locale.

## Lot 1453 (Consoudes de brouet) (monolithes 14521 a 14530) —

### 14521 consoudelogkit

- Role : Consoudes de brouet : journal avec rotation et lecture rejouable pour la famille consoude, acteur direct du volet 146.
- D : learningkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec retention parametree.

### 14522 consoudepickkit

- Role : Consoudes de brouet : echantillonneur selectif pondere pour la famille consoude, acteur direct du volet 146.
- D : consoudelogkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec poids ajustables.

### 14523 consoudefoldkit

- Role : Consoudes de brouet : pliage de cas identiques avec consommation pour la famille consoude, acteur direct du volet 146.
- D : consoudepickkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec prises finies.

### 14524 consoudemarkkit

- Role : Consoudes de brouet : marqueur et recherche rapide par empreinte pour la famille consoude, acteur direct du volet 146.
- D : consoudefoldkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec empreintes stables.

### 14525 consoudeguardkit

- Role : Consoudes de brouet : sentinelle a seuils avec reprise mesuree pour la famille consoude, acteur direct du volet 146.
- D : consoudemarkkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec escalation encadree.

### 14526 consoudeledgerkit

- Role : Consoudes de brouet : etat des evenements horodate pour la famille consoude, acteur direct du volet 146.
- D : consoudeguardkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec export nettoye.

### 14527 consoudedrillkit

- Role : Consoudes de brouet : exercice complet de bout en bout avec rapport pour la famille consoude, acteur direct du volet 146.
- D : consoudeledgerkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec scenarios tournes.

### 14528 consoudeplankkit

- Role : Consoudes de brouet : cadre de resultats planifies et revus pour la famille consoude, acteur direct du volet 146.
- D : consoudedrillkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec jalons coches.

### 14529 consoudesealkit

- Role : Consoudes de brouet : registre canonique signe pour la famille consoude, acteur direct du volet 146.
- D : consoudeplankkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec signature locale.

### 14530 consoudegatekit

- Role : Consoudes de brouet : porte d acces avec erreurs explicites et reprise a la barre pour la famille consoude, acteur direct du volet 146.
- D : consoudesealkit, catairegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille consoude gagne un mode differentiel avec permissions explicites.

## Lot 1454 (Cornouilles de cadran) (monolithes 14531 a 14540) —

### 14531 cornouillepickkit

- Role : Cornouilles de cadran : echantillonneur selectif pondere pour la famille cornouille, acteur direct du volet 146.
- D : learningkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec poids ajustables.

### 14532 cornouillefoldkit

- Role : Cornouilles de cadran : pliage de cas identiques avec consommation pour la famille cornouille, acteur direct du volet 146.
- D : cornouillepickkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec prises finies.

### 14533 cornouillemarkkit

- Role : Cornouilles de cadran : marqueur et recherche rapide par empreinte pour la famille cornouille, acteur direct du volet 146.
- D : cornouillefoldkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec empreintes stables.

### 14534 cornouilleguardkit

- Role : Cornouilles de cadran : sentinelle a seuils avec reprise mesuree pour la famille cornouille, acteur direct du volet 146.
- D : cornouillemarkkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec escalation encadree.

### 14535 cornouilleledgerkit

- Role : Cornouilles de cadran : etat des evenements horodate pour la famille cornouille, acteur direct du volet 146.
- D : cornouilleguardkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec export nettoye.

### 14536 cornouilledrillkit

- Role : Cornouilles de cadran : exercice complet de bout en bout avec rapport pour la famille cornouille, acteur direct du volet 146.
- D : cornouilleledgerkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec scenarios tournes.

### 14537 cornouilleplankkit

- Role : Cornouilles de cadran : cadre de resultats planifies et revus pour la famille cornouille, acteur direct du volet 146.
- D : cornouilledrillkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec jalons coches.

### 14538 cornouillesealkit

- Role : Cornouilles de cadran : registre canonique signe pour la famille cornouille, acteur direct du volet 146.
- D : cornouilleplankkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec signature locale.

### 14539 cornouillegatekit

- Role : Cornouilles de cadran : porte d acces avec erreurs explicites et reprise a la barre pour la famille cornouille, acteur direct du volet 146.
- D : cornouillesealkit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec permissions explicites.

### 14540 cornouillelogkit

- Role : Cornouilles de cadran : journal avec rotation et lecture rejouable pour la famille cornouille, acteur direct du volet 146.
- D : cornouillegatekit, cedrelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cornouille gagne un mode differentiel avec retention parametree.

## Lot 1455 (Couleuvres de damier) (monolithes 14541 a 14550) —

### 14541 couleuvrefoldkit

- Role : Couleuvres de damier : pliage de cas identiques avec consommation pour la famille couleuvre, acteur direct du volet 146.
- D : learningkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec prises finies.

### 14542 couleuvremarkkit

- Role : Couleuvres de damier : marqueur et recherche rapide par empreinte pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvrefoldkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec empreintes stables.

### 14543 couleuvreguardkit

- Role : Couleuvres de damier : sentinelle a seuils avec reprise mesuree pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvremarkkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec escalation encadree.

### 14544 couleuvreledgerkit

- Role : Couleuvres de damier : etat des evenements horodate pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvreguardkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec export nettoye.

### 14545 couleuvredrillkit

- Role : Couleuvres de damier : exercice complet de bout en bout avec rapport pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvreledgerkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec scenarios tournes.

### 14546 couleuvreplankkit

- Role : Couleuvres de damier : cadre de resultats planifies et revus pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvredrillkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec jalons coches.

### 14547 couleuvresealkit

- Role : Couleuvres de damier : registre canonique signe pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvreplankkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec signature locale.

### 14548 couleuvregatekit

- Role : Couleuvres de damier : porte d acces avec erreurs explicites et reprise a la barre pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvresealkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec permissions explicites.

### 14549 couleuvrelogkit

- Role : Couleuvres de damier : journal avec rotation et lecture rejouable pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvregatekit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec retention parametree.

### 14550 couleuvrepickkit

- Role : Couleuvres de damier : echantillonneur selectif pondere pour la famille couleuvre, acteur direct du volet 146.
- D : couleuvrelogkit, centellepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille couleuvre gagne un mode differentiel avec poids ajustables.

## Lot 1456 (Courbarils de fumoir) (monolithes 14551 a 14560) —

### 14551 courbarilmarkkit

- Role : Courbarils de fumoir : marqueur et recherche rapide par empreinte pour la famille courbaril, acteur direct du volet 146.
- D : learningkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec empreintes stables.

### 14552 courbarilguardkit

- Role : Courbarils de fumoir : sentinelle a seuils avec reprise mesuree pour la famille courbaril, acteur direct du volet 146.
- D : courbarilmarkkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec escalation encadree.

### 14553 courbarilledgerkit

- Role : Courbarils de fumoir : etat des evenements horodate pour la famille courbaril, acteur direct du volet 146.
- D : courbarilguardkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec export nettoye.

### 14554 courbarildrillkit

- Role : Courbarils de fumoir : exercice complet de bout en bout avec rapport pour la famille courbaril, acteur direct du volet 146.
- D : courbarilledgerkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec scenarios tournes.

### 14555 courbarilplankkit

- Role : Courbarils de fumoir : cadre de resultats planifies et revus pour la famille courbaril, acteur direct du volet 146.
- D : courbarildrillkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec jalons coches.

### 14556 courbarilsealkit

- Role : Courbarils de fumoir : registre canonique signe pour la famille courbaril, acteur direct du volet 146.
- D : courbarilplankkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec signature locale.

### 14557 courbarilgatekit

- Role : Courbarils de fumoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille courbaril, acteur direct du volet 146.
- D : courbarilsealkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec permissions explicites.

### 14558 courbarillogkit

- Role : Courbarils de fumoir : journal avec rotation et lecture rejouable pour la famille courbaril, acteur direct du volet 146.
- D : courbarilgatekit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec retention parametree.

### 14559 courbarilpickkit

- Role : Courbarils de fumoir : echantillonneur selectif pondere pour la famille courbaril, acteur direct du volet 146.
- D : courbarillogkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec poids ajustables.

### 14560 courbarilfoldkit

- Role : Courbarils de fumoir : pliage de cas identiques avec consommation pour la famille courbaril, acteur direct du volet 146.
- D : courbarilpickkit, chapelurefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille courbaril gagne un mode differentiel avec prises finies.

## Lot 1457 (Crapaudines de goudron) (monolithes 14561 a 14570) —

### 14561 crapaudineguardkit

- Role : Crapaudines de goudron : sentinelle a seuils avec reprise mesuree pour la famille crapaudine, acteur direct du volet 146.
- D : learningkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec escalation encadree.

### 14562 crapaudineledgerkit

- Role : Crapaudines de goudron : etat des evenements horodate pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudineguardkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec export nettoye.

### 14563 crapaudinedrillkit

- Role : Crapaudines de goudron : exercice complet de bout en bout avec rapport pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudineledgerkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec scenarios tournes.

### 14564 crapaudineplankkit

- Role : Crapaudines de goudron : cadre de resultats planifies et revus pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudinedrillkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec jalons coches.

### 14565 crapaudinesealkit

- Role : Crapaudines de goudron : registre canonique signe pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudineplankkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec signature locale.

### 14566 crapaudinegatekit

- Role : Crapaudines de goudron : porte d acces avec erreurs explicites et reprise a la barre pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudinesealkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec permissions explicites.

### 14567 crapaudinelogkit

- Role : Crapaudines de goudron : journal avec rotation et lecture rejouable pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudinegatekit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec retention parametree.

### 14568 crapaudinepickkit

- Role : Crapaudines de goudron : echantillonneur selectif pondere pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudinelogkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec poids ajustables.

### 14569 crapaudinefoldkit

- Role : Crapaudines de goudron : pliage de cas identiques avec consommation pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudinepickkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec prises finies.

### 14570 crapaudinemarkkit

- Role : Crapaudines de goudron : marqueur et recherche rapide par empreinte pour la famille crapaudine, acteur direct du volet 146.
- D : crapaudinefoldkit, chataignemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crapaudine gagne un mode differentiel avec empreintes stables.

## Lot 1458 (Cressonnettes de harnais) (monolithes 14571 a 14580) —

### 14571 cressonnetteledgerkit

- Role : Cressonnettes de harnais : etat des evenements horodate pour la famille cressonnette, acteur direct du volet 146.
- D : learningkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec export nettoye.

### 14572 cressonnettedrillkit

- Role : Cressonnettes de harnais : exercice complet de bout en bout avec rapport pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnetteledgerkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec scenarios tournes.

### 14573 cressonnetteplankkit

- Role : Cressonnettes de harnais : cadre de resultats planifies et revus pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettedrillkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec jalons coches.

### 14574 cressonnettesealkit

- Role : Cressonnettes de harnais : registre canonique signe pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnetteplankkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec signature locale.

### 14575 cressonnettegatekit

- Role : Cressonnettes de harnais : porte d acces avec erreurs explicites et reprise a la barre pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettesealkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec permissions explicites.

### 14576 cressonnettelogkit

- Role : Cressonnettes de harnais : journal avec rotation et lecture rejouable pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettegatekit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec retention parametree.

### 14577 cressonnettepickkit

- Role : Cressonnettes de harnais : echantillonneur selectif pondere pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettelogkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec poids ajustables.

### 14578 cressonnettefoldkit

- Role : Cressonnettes de harnais : pliage de cas identiques avec consommation pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettepickkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec prises finies.

### 14579 cressonnettemarkkit

- Role : Cressonnettes de harnais : marqueur et recherche rapide par empreinte pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettefoldkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec empreintes stables.

### 14580 cressonnetteguardkit

- Role : Cressonnettes de harnais : sentinelle a seuils avec reprise mesuree pour la famille cressonnette, acteur direct du volet 146.
- D : cressonnettemarkkit, chervisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cressonnette gagne un mode differentiel avec escalation encadree.

## Lot 1459 (Crocus de jargon) (monolithes 14581 a 14590) —

### 14581 crocusdrillkit

- Role : Crocus de jargon : exercice complet de bout en bout avec rapport pour la famille crocus, acteur direct du volet 146.
- D : learningkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec scenarios tournes.

### 14582 crocusplankkit

- Role : Crocus de jargon : cadre de resultats planifies et revus pour la famille crocus, acteur direct du volet 146.
- D : crocusdrillkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec jalons coches.

### 14583 crocussealkit

- Role : Crocus de jargon : registre canonique signe pour la famille crocus, acteur direct du volet 146.
- D : crocusplankkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec signature locale.

### 14584 crocusgatekit

- Role : Crocus de jargon : porte d acces avec erreurs explicites et reprise a la barre pour la famille crocus, acteur direct du volet 146.
- D : crocussealkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec permissions explicites.

### 14585 crocuslogkit

- Role : Crocus de jargon : journal avec rotation et lecture rejouable pour la famille crocus, acteur direct du volet 146.
- D : crocusgatekit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec retention parametree.

### 14586 crocuspickkit

- Role : Crocus de jargon : echantillonneur selectif pondere pour la famille crocus, acteur direct du volet 146.
- D : crocuslogkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec poids ajustables.

### 14587 crocusfoldkit

- Role : Crocus de jargon : pliage de cas identiques avec consommation pour la famille crocus, acteur direct du volet 146.
- D : crocuspickkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec prises finies.

### 14588 crocusmarkkit

- Role : Crocus de jargon : marqueur et recherche rapide par empreinte pour la famille crocus, acteur direct du volet 146.
- D : crocusfoldkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec empreintes stables.

### 14589 crocusguardkit

- Role : Crocus de jargon : sentinelle a seuils avec reprise mesuree pour la famille crocus, acteur direct du volet 146.
- D : crocusmarkkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec escalation encadree.

### 14590 crocusledgerkit

- Role : Crocus de jargon : etat des evenements horodate pour la famille crocus, acteur direct du volet 146.
- D : crocusguardkit, chevecheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille crocus gagne un mode differentiel avec export nettoye.

## Lot 1460 (gouvernance bilan des 14600) (monolithes 14591 a 14600) —

### 14591 cuminplankkit

- Role : gouvernance bilan des 14600 : cadre de resultats planifies et revus pour la famille cumin, acteur direct du volet 146.
- D : learningkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec jalons coches.

### 14592 cuminsealkit

- Role : gouvernance bilan des 14600 : registre canonique signe pour la famille cumin, acteur direct du volet 146.
- D : cuminplankkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec signature locale.

### 14593 cumingatekit

- Role : gouvernance bilan des 14600 : porte d acces avec erreurs explicites et reprise a la barre pour la famille cumin, acteur direct du volet 146.
- D : cuminsealkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec permissions explicites.

### 14594 cuminlogkit

- Role : gouvernance bilan des 14600 : journal avec rotation et lecture rejouable pour la famille cumin, acteur direct du volet 146.
- D : cumingatekit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec retention parametree.

### 14595 cuminpickkit

- Role : gouvernance bilan des 14600 : echantillonneur selectif pondere pour la famille cumin, acteur direct du volet 146.
- D : cuminlogkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec poids ajustables.

### 14596 cuminfoldkit

- Role : gouvernance bilan des 14600 : pliage de cas identiques avec consommation pour la famille cumin, acteur direct du volet 146.
- D : cuminpickkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec prises finies.

### 14597 cuminmarkkit

- Role : gouvernance bilan des 14600 : marqueur et recherche rapide par empreinte pour la famille cumin, acteur direct du volet 146.
- D : cuminfoldkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec empreintes stables.

### 14598 cuminguardkit

- Role : gouvernance bilan des 14600 : sentinelle a seuils avec reprise mesuree pour la famille cumin, acteur direct du volet 146.
- D : cuminmarkkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec escalation encadree.

### 14599 cuminledgerkit

- Role : gouvernance bilan des 14600 : etat des evenements horodate pour la famille cumin, acteur direct du volet 146.
- D : cuminguardkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec export nettoye.

### 14600 cumindrillkit

- Role : gouvernance bilan des 14600 : exercice complet de bout en bout avec rapport pour la famille cumin, acteur direct du volet 146.
- D : cuminledgerkit, chiendentdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cumin gagne un mode differentiel avec scenarios tournes.  
Fin du volet 146 (14501 a 14600).