# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 346 (34501 a 34600)

Volet 346 : 100 monolithes numerotes de 34501 a 34600, dependances et noms verifies mecaniquement contre les volets 1 a 345 (volets 1 a 345), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 345, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 34600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 345 issus des canvases livres, ranges de 3450 a 3460 avec rappel des volets 1 a 345 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

euphraise|Euphraises de halte de randonneur  
euro|Euros de ile de breton  
euryale|Euryales de jardin de cure  
eutepe|Eutepes de kiosque de jardin  
evase|Evases de lanterne de tempete  
evenement|Evenements de moulin de vallon  
evier|Eviers de nave de cathedrale  
evocation|Evocations de orgue de Tribune  
exergue|Exergues de perron de chateau  
exode|Exodes de quai de chargement  

## Lot 3450 (Euphraises de halte de randonneur) (monolithes 34501 a 34510) —

### 34501 euphraisesealkit

- Role : Euphraises de halte de randonneur : registre canonique signe pour la famille euphraise, acteur direct du volet 346.
- D : learningkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec signature locale.

### 34502 euphraisegatekit

- Role : Euphraises de halte de randonneur : porte d acces avec erreurs explicites et reprise a la barre pour la famille euphraise, acteur direct du volet 346.
- D : euphraisesealkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec permissions explicites.

### 34503 euphraiselogkit

- Role : Euphraises de halte de randonneur : journal avec rotation et lecture rejouable pour la famille euphraise, acteur direct du volet 346.
- D : euphraisegatekit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec retention parametree.

### 34504 euphraisepickkit

- Role : Euphraises de halte de randonneur : echantillonneur selectif pondere pour la famille euphraise, acteur direct du volet 346.
- D : euphraiselogkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec poids ajustables.

### 34505 euphraisefoldkit

- Role : Euphraises de halte de randonneur : pliage de cas identiques avec consommation pour la famille euphraise, acteur direct du volet 346.
- D : euphraisepickkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec prises finies.

### 34506 euphraisemarkkit

- Role : Euphraises de halte de randonneur : marqueur et recherche rapide par empreinte pour la famille euphraise, acteur direct du volet 346.
- D : euphraisefoldkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec empreintes stables.

### 34507 euphraiseguardkit

- Role : Euphraises de halte de randonneur : sentinelle a seuils avec reprise mesuree pour la famille euphraise, acteur direct du volet 346.
- D : euphraisemarkkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec escalation encadree.

### 34508 euphraiseledgerkit

- Role : Euphraises de halte de randonneur : etat des evenements horodate pour la famille euphraise, acteur direct du volet 346.
- D : euphraiseguardkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec export nettoye.

### 34509 euphraisedrillkit

- Role : Euphraises de halte de randonneur : exercice complet de bout en bout avec rapport pour la famille euphraise, acteur direct du volet 346.
- D : euphraiseledgerkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec scenarios tournes.

### 34510 euphraiseplankkit

- Role : Euphraises de halte de randonneur : cadre de resultats planifies et revus pour la famille euphraise, acteur direct du volet 346.
- D : euphraisedrillkit, etalonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euphraise gagne un mode differentiel avec jalons coches.

## Lot 3451 (Euros de ile de breton) (monolithes 34511 a 34520) —

### 34511 eurogatekit

- Role : Euros de ile de breton : porte d acces avec erreurs explicites et reprise a la barre pour la famille euro, acteur direct du volet 346.
- D : learningkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec permissions explicites.

### 34512 eurologkit

- Role : Euros de ile de breton : journal avec rotation et lecture rejouable pour la famille euro, acteur direct du volet 346.
- D : eurogatekit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec retention parametree.

### 34513 europickkit

- Role : Euros de ile de breton : echantillonneur selectif pondere pour la famille euro, acteur direct du volet 346.
- D : eurologkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec poids ajustables.

### 34514 eurofoldkit

- Role : Euros de ile de breton : pliage de cas identiques avec consommation pour la famille euro, acteur direct du volet 346.
- D : europickkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec prises finies.

### 34515 euromarkkit

- Role : Euros de ile de breton : marqueur et recherche rapide par empreinte pour la famille euro, acteur direct du volet 346.
- D : eurofoldkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec empreintes stables.

### 34516 euroguardkit

- Role : Euros de ile de breton : sentinelle a seuils avec reprise mesuree pour la famille euro, acteur direct du volet 346.
- D : euromarkkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec escalation encadree.

### 34517 euroledgerkit

- Role : Euros de ile de breton : etat des evenements horodate pour la famille euro, acteur direct du volet 346.
- D : euroguardkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec export nettoye.

### 34518 eurodrillkit

- Role : Euros de ile de breton : exercice complet de bout en bout avec rapport pour la famille euro, acteur direct du volet 346.
- D : euroledgerkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec scenarios tournes.

### 34519 europlankkit

- Role : Euros de ile de breton : cadre de resultats planifies et revus pour la famille euro, acteur direct du volet 346.
- D : eurodrillkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec jalons coches.

### 34520 eurosealkit

- Role : Euros de ile de breton : registre canonique signe pour la famille euro, acteur direct du volet 346.
- D : europlankkit, ethniesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euro gagne un mode differentiel avec signature locale.

## Lot 3452 (Euryales de jardin de cure) (monolithes 34521 a 34530) —

### 34521 euryalelogkit

- Role : Euryales de jardin de cure : journal avec rotation et lecture rejouable pour la famille euryale, acteur direct du volet 346.
- D : learningkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec retention parametree.

### 34522 euryalepickkit

- Role : Euryales de jardin de cure : echantillonneur selectif pondere pour la famille euryale, acteur direct du volet 346.
- D : euryalelogkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec poids ajustables.

### 34523 euryalefoldkit

- Role : Euryales de jardin de cure : pliage de cas identiques avec consommation pour la famille euryale, acteur direct du volet 346.
- D : euryalepickkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec prises finies.

### 34524 euryalemarkkit

- Role : Euryales de jardin de cure : marqueur et recherche rapide par empreinte pour la famille euryale, acteur direct du volet 346.
- D : euryalefoldkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec empreintes stables.

### 34525 euryaleguardkit

- Role : Euryales de jardin de cure : sentinelle a seuils avec reprise mesuree pour la famille euryale, acteur direct du volet 346.
- D : euryalemarkkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec escalation encadree.

### 34526 euryaleledgerkit

- Role : Euryales de jardin de cure : etat des evenements horodate pour la famille euryale, acteur direct du volet 346.
- D : euryaleguardkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec export nettoye.

### 34527 euryaledrillkit

- Role : Euryales de jardin de cure : exercice complet de bout en bout avec rapport pour la famille euryale, acteur direct du volet 346.
- D : euryaleledgerkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec scenarios tournes.

### 34528 euryaleplankkit

- Role : Euryales de jardin de cure : cadre de resultats planifies et revus pour la famille euryale, acteur direct du volet 346.
- D : euryaledrillkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec jalons coches.

### 34529 euryalesealkit

- Role : Euryales de jardin de cure : registre canonique signe pour la famille euryale, acteur direct du volet 346.
- D : euryaleplankkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec signature locale.

### 34530 euryalegatekit

- Role : Euryales de jardin de cure : porte d acces avec erreurs explicites et reprise a la barre pour la famille euryale, acteur direct du volet 346.
- D : euryalesealkit, etirergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille euryale gagne un mode differentiel avec permissions explicites.

## Lot 3453 (Eutepes de kiosque de jardin) (monolithes 34531 a 34540) —

### 34531 eutepepickkit

- Role : Eutepes de kiosque de jardin : echantillonneur selectif pondere pour la famille eutepe, acteur direct du volet 346.
- D : learningkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec poids ajustables.

### 34532 eutepefoldkit

- Role : Eutepes de kiosque de jardin : pliage de cas identiques avec consommation pour la famille eutepe, acteur direct du volet 346.
- D : eutepepickkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec prises finies.

### 34533 eutepemarkkit

- Role : Eutepes de kiosque de jardin : marqueur et recherche rapide par empreinte pour la famille eutepe, acteur direct du volet 346.
- D : eutepefoldkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec empreintes stables.

### 34534 eutepeguardkit

- Role : Eutepes de kiosque de jardin : sentinelle a seuils avec reprise mesuree pour la famille eutepe, acteur direct du volet 346.
- D : eutepemarkkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec escalation encadree.

### 34535 eutepeledgerkit

- Role : Eutepes de kiosque de jardin : etat des evenements horodate pour la famille eutepe, acteur direct du volet 346.
- D : eutepeguardkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec export nettoye.

### 34536 eutepedrillkit

- Role : Eutepes de kiosque de jardin : exercice complet de bout en bout avec rapport pour la famille eutepe, acteur direct du volet 346.
- D : eutepeledgerkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec scenarios tournes.

### 34537 eutepeplankkit

- Role : Eutepes de kiosque de jardin : cadre de resultats planifies et revus pour la famille eutepe, acteur direct du volet 346.
- D : eutepedrillkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec jalons coches.

### 34538 eutepesealkit

- Role : Eutepes de kiosque de jardin : registre canonique signe pour la famille eutepe, acteur direct du volet 346.
- D : eutepeplankkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec signature locale.

### 34539 eutepegatekit

- Role : Eutepes de kiosque de jardin : porte d acces avec erreurs explicites et reprise a la barre pour la famille eutepe, acteur direct du volet 346.
- D : eutepesealkit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec permissions explicites.

### 34540 eutepelogkit

- Role : Eutepes de kiosque de jardin : journal avec rotation et lecture rejouable pour la famille eutepe, acteur direct du volet 346.
- D : eutepegatekit, etnielogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eutepe gagne un mode differentiel avec retention parametree.

## Lot 3454 (Evases de lanterne de tempete) (monolithes 34541 a 34550) —

### 34541 evasefoldkit

- Role : Evases de lanterne de tempete : pliage de cas identiques avec consommation pour la famille evase, acteur direct du volet 346.
- D : learningkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec prises finies.

### 34542 evasemarkkit

- Role : Evases de lanterne de tempete : marqueur et recherche rapide par empreinte pour la famille evase, acteur direct du volet 346.
- D : evasefoldkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec empreintes stables.

### 34543 evaseguardkit

- Role : Evases de lanterne de tempete : sentinelle a seuils avec reprise mesuree pour la famille evase, acteur direct du volet 346.
- D : evasemarkkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec escalation encadree.

### 34544 evaseledgerkit

- Role : Evases de lanterne de tempete : etat des evenements horodate pour la famille evase, acteur direct du volet 346.
- D : evaseguardkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec export nettoye.

### 34545 evasedrillkit

- Role : Evases de lanterne de tempete : exercice complet de bout en bout avec rapport pour la famille evase, acteur direct du volet 346.
- D : evaseledgerkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec scenarios tournes.

### 34546 evaseplankkit

- Role : Evases de lanterne de tempete : cadre de resultats planifies et revus pour la famille evase, acteur direct du volet 346.
- D : evasedrillkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec jalons coches.

### 34547 evasesealkit

- Role : Evases de lanterne de tempete : registre canonique signe pour la famille evase, acteur direct du volet 346.
- D : evaseplankkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec signature locale.

### 34548 evasegatekit

- Role : Evases de lanterne de tempete : porte d acces avec erreurs explicites et reprise a la barre pour la famille evase, acteur direct du volet 346.
- D : evasesealkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec permissions explicites.

### 34549 evaselogkit

- Role : Evases de lanterne de tempete : journal avec rotation et lecture rejouable pour la famille evase, acteur direct du volet 346.
- D : evasegatekit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec retention parametree.

### 34550 evasepickkit

- Role : Evases de lanterne de tempete : echantillonneur selectif pondere pour la famille evase, acteur direct du volet 346.
- D : evaselogkit, etocpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evase gagne un mode differentiel avec poids ajustables.

## Lot 3455 (Evenements de moulin de vallon) (monolithes 34551 a 34560) —

### 34551 evenementmarkkit

- Role : Evenements de moulin de vallon : marqueur et recherche rapide par empreinte pour la famille evenement, acteur direct du volet 346.
- D : learningkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec empreintes stables.

### 34552 evenementguardkit

- Role : Evenements de moulin de vallon : sentinelle a seuils avec reprise mesuree pour la famille evenement, acteur direct du volet 346.
- D : evenementmarkkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec escalation encadree.

### 34553 evenementledgerkit

- Role : Evenements de moulin de vallon : etat des evenements horodate pour la famille evenement, acteur direct du volet 346.
- D : evenementguardkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec export nettoye.

### 34554 evenementdrillkit

- Role : Evenements de moulin de vallon : exercice complet de bout en bout avec rapport pour la famille evenement, acteur direct du volet 346.
- D : evenementledgerkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec scenarios tournes.

### 34555 evenementplankkit

- Role : Evenements de moulin de vallon : cadre de resultats planifies et revus pour la famille evenement, acteur direct du volet 346.
- D : evenementdrillkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec jalons coches.

### 34556 evenementsealkit

- Role : Evenements de moulin de vallon : registre canonique signe pour la famille evenement, acteur direct du volet 346.
- D : evenementplankkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec signature locale.

### 34557 evenementgatekit

- Role : Evenements de moulin de vallon : porte d acces avec erreurs explicites et reprise a la barre pour la famille evenement, acteur direct du volet 346.
- D : evenementsealkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec permissions explicites.

### 34558 evenementlogkit

- Role : Evenements de moulin de vallon : journal avec rotation et lecture rejouable pour la famille evenement, acteur direct du volet 346.
- D : evenementgatekit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec retention parametree.

### 34559 evenementpickkit

- Role : Evenements de moulin de vallon : echantillonneur selectif pondere pour la famille evenement, acteur direct du volet 346.
- D : evenementlogkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec poids ajustables.

### 34560 evenementfoldkit

- Role : Evenements de moulin de vallon : pliage de cas identiques avec consommation pour la famille evenement, acteur direct du volet 346.
- D : evenementpickkit, etoffefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evenement gagne un mode differentiel avec prises finies.

## Lot 3456 (Eviers de nave de cathedrale) (monolithes 34561 a 34570) —

### 34561 evierguardkit

- Role : Eviers de nave de cathedrale : sentinelle a seuils avec reprise mesuree pour la famille evier, acteur direct du volet 346.
- D : learningkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec escalation encadree.

### 34562 evierledgerkit

- Role : Eviers de nave de cathedrale : etat des evenements horodate pour la famille evier, acteur direct du volet 346.
- D : evierguardkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec export nettoye.

### 34563 evierdrillkit

- Role : Eviers de nave de cathedrale : exercice complet de bout en bout avec rapport pour la famille evier, acteur direct du volet 346.
- D : evierledgerkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec scenarios tournes.

### 34564 evierplankkit

- Role : Eviers de nave de cathedrale : cadre de resultats planifies et revus pour la famille evier, acteur direct du volet 346.
- D : evierdrillkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec jalons coches.

### 34565 eviersealkit

- Role : Eviers de nave de cathedrale : registre canonique signe pour la famille evier, acteur direct du volet 346.
- D : evierplankkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec signature locale.

### 34566 eviergatekit

- Role : Eviers de nave de cathedrale : porte d acces avec erreurs explicites et reprise a la barre pour la famille evier, acteur direct du volet 346.
- D : eviersealkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec permissions explicites.

### 34567 evierlogkit

- Role : Eviers de nave de cathedrale : journal avec rotation et lecture rejouable pour la famille evier, acteur direct du volet 346.
- D : eviergatekit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec retention parametree.

### 34568 evierpickkit

- Role : Eviers de nave de cathedrale : echantillonneur selectif pondere pour la famille evier, acteur direct du volet 346.
- D : evierlogkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec poids ajustables.

### 34569 evierfoldkit

- Role : Eviers de nave de cathedrale : pliage de cas identiques avec consommation pour la famille evier, acteur direct du volet 346.
- D : evierpickkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec prises finies.

### 34570 eviermarkkit

- Role : Eviers de nave de cathedrale : marqueur et recherche rapide par empreinte pour la famille evier, acteur direct du volet 346.
- D : evierfoldkit, etolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evier gagne un mode differentiel avec empreintes stables.

## Lot 3457 (Evocations de orgue de Tribune) (monolithes 34571 a 34580) —

### 34571 evocationledgerkit

- Role : Evocations de orgue de Tribune : etat des evenements horodate pour la famille evocation, acteur direct du volet 346.
- D : learningkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec export nettoye.

### 34572 evocationdrillkit

- Role : Evocations de orgue de Tribune : exercice complet de bout en bout avec rapport pour la famille evocation, acteur direct du volet 346.
- D : evocationledgerkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec scenarios tournes.

### 34573 evocationplankkit

- Role : Evocations de orgue de Tribune : cadre de resultats planifies et revus pour la famille evocation, acteur direct du volet 346.
- D : evocationdrillkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec jalons coches.

### 34574 evocationsealkit

- Role : Evocations de orgue de Tribune : registre canonique signe pour la famille evocation, acteur direct du volet 346.
- D : evocationplankkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec signature locale.

### 34575 evocationgatekit

- Role : Evocations de orgue de Tribune : porte d acces avec erreurs explicites et reprise a la barre pour la famille evocation, acteur direct du volet 346.
- D : evocationsealkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec permissions explicites.

### 34576 evocationlogkit

- Role : Evocations de orgue de Tribune : journal avec rotation et lecture rejouable pour la famille evocation, acteur direct du volet 346.
- D : evocationgatekit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec retention parametree.

### 34577 evocationpickkit

- Role : Evocations de orgue de Tribune : echantillonneur selectif pondere pour la famille evocation, acteur direct du volet 346.
- D : evocationlogkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec poids ajustables.

### 34578 evocationfoldkit

- Role : Evocations de orgue de Tribune : pliage de cas identiques avec consommation pour la famille evocation, acteur direct du volet 346.
- D : evocationpickkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec prises finies.

### 34579 evocationmarkkit

- Role : Evocations de orgue de Tribune : marqueur et recherche rapide par empreinte pour la famille evocation, acteur direct du volet 346.
- D : evocationfoldkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec empreintes stables.

### 34580 evocationguardkit

- Role : Evocations de orgue de Tribune : sentinelle a seuils avec reprise mesuree pour la famille evocation, acteur direct du volet 346.
- D : evocationmarkkit, etrierguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille evocation gagne un mode differentiel avec escalation encadree.

## Lot 3458 (Exergues de perron de chateau) (monolithes 34581 a 34590) —

### 34581 exerguedrillkit

- Role : Exergues de perron de chateau : exercice complet de bout en bout avec rapport pour la famille exergue, acteur direct du volet 346.
- D : learningkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec scenarios tournes.

### 34582 exergueplankkit

- Role : Exergues de perron de chateau : cadre de resultats planifies et revus pour la famille exergue, acteur direct du volet 346.
- D : exerguedrillkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec jalons coches.

### 34583 exerguesealkit

- Role : Exergues de perron de chateau : registre canonique signe pour la famille exergue, acteur direct du volet 346.
- D : exergueplankkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec signature locale.

### 34584 exerguegatekit

- Role : Exergues de perron de chateau : porte d acces avec erreurs explicites et reprise a la barre pour la famille exergue, acteur direct du volet 346.
- D : exerguesealkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec permissions explicites.

### 34585 exerguelogkit

- Role : Exergues de perron de chateau : journal avec rotation et lecture rejouable pour la famille exergue, acteur direct du volet 346.
- D : exerguegatekit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec retention parametree.

### 34586 exerguepickkit

- Role : Exergues de perron de chateau : echantillonneur selectif pondere pour la famille exergue, acteur direct du volet 346.
- D : exerguelogkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec poids ajustables.

### 34587 exerguefoldkit

- Role : Exergues de perron de chateau : pliage de cas identiques avec consommation pour la famille exergue, acteur direct du volet 346.
- D : exerguepickkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec prises finies.

### 34588 exerguemarkkit

- Role : Exergues de perron de chateau : marqueur et recherche rapide par empreinte pour la famille exergue, acteur direct du volet 346.
- D : exerguefoldkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec empreintes stables.

### 34589 exergueguardkit

- Role : Exergues de perron de chateau : sentinelle a seuils avec reprise mesuree pour la famille exergue, acteur direct du volet 346.
- D : exerguemarkkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec escalation encadree.

### 34590 exergueledgerkit

- Role : Exergues de perron de chateau : etat des evenements horodate pour la famille exergue, acteur direct du volet 346.
- D : exergueguardkit, eucarpeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exergue gagne un mode differentiel avec export nettoye.

## Lot 3459 (Exodes de quai de chargement) (monolithes 34591 a 34600) —

### 34591 exodeplankkit

- Role : Exodes de quai de chargement : cadre de resultats planifies et revus pour la famille exode, acteur direct du volet 346.
- D : learningkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec jalons coches.

### 34592 exodesealkit

- Role : Exodes de quai de chargement : registre canonique signe pour la famille exode, acteur direct du volet 346.
- D : exodeplankkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec signature locale.

### 34593 exodegatekit

- Role : Exodes de quai de chargement : porte d acces avec erreurs explicites et reprise a la barre pour la famille exode, acteur direct du volet 346.
- D : exodesealkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec permissions explicites.

### 34594 exodelogkit

- Role : Exodes de quai de chargement : journal avec rotation et lecture rejouable pour la famille exode, acteur direct du volet 346.
- D : exodegatekit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec retention parametree.

### 34595 exodepickkit

- Role : Exodes de quai de chargement : echantillonneur selectif pondere pour la famille exode, acteur direct du volet 346.
- D : exodelogkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec poids ajustables.

### 34596 exodefoldkit

- Role : Exodes de quai de chargement : pliage de cas identiques avec consommation pour la famille exode, acteur direct du volet 346.
- D : exodepickkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec prises finies.

### 34597 exodemarkkit

- Role : Exodes de quai de chargement : marqueur et recherche rapide par empreinte pour la famille exode, acteur direct du volet 346.
- D : exodefoldkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec empreintes stables.

### 34598 exodeguardkit

- Role : Exodes de quai de chargement : sentinelle a seuils avec reprise mesuree pour la famille exode, acteur direct du volet 346.
- D : exodemarkkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec escalation encadree.

### 34599 exodeledgerkit

- Role : Exodes de quai de chargement : etat des evenements horodate pour la famille exode, acteur direct du volet 346.
- D : exodeguardkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, evase, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec export nettoye.

### 34600 exodedrillkit

- Role : Exodes de quai de chargement : exercice complet de bout en bout avec rapport pour la famille exode, acteur direct du volet 346.
- D : exodeledgerkit, eucherdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, evase, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille exode gagne un mode differentiel avec scenarios tournes.  
Fin du volet 346 (34501 a 34600).
