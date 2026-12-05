# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 255 (25401 a 25500)

Volet 255 : 100 monolithes numerotes de 25401 a 25500, dependances et noms verifies mecaniquement contre les volets 1 a 254 (volets 1 a 254), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 254, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25500.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 254 issus des canvases livres, ranges de 2540 a 2550 avec rappel des volets 1 a 254 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

hauban|Haubans de mat  
herse|Herses de pontlevis  
hiver|Hivers de fjord  
houle|Houles de tempete  
laine|Laines de mouton  
lanterne|Lanternes de brume  
lotte|Lottes de fond  
lumiere|Lumieres de rampe  
maille|Mailles de haubert  
matelas|Matelas de dortoir

## Lot 2540 (Haubans de mat) (monolithes 25401 a 25410) —

### 25401 haubansealkit

- Role : Haubans de mat : registre canonique signe pour la famille hauban, acteur direct du volet 255.
- D : learningkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec signature locale.

### 25402 haubangatekit

- Role : Haubans de mat : porte d acces avec erreurs explicites et reprise a la barre pour la famille hauban, acteur direct du volet 255.
- D : haubansealkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec permissions explicites.

### 25403 haubanlogkit

- Role : Haubans de mat : journal avec rotation et lecture rejouable pour la famille hauban, acteur direct du volet 255.
- D : haubangatekit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec retention parametree.

### 25404 haubanpickkit

- Role : Haubans de mat : echantillonneur selectif pondere pour la famille hauban, acteur direct du volet 255.
- D : haubanlogkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec poids ajustables.

### 25405 haubanfoldkit

- Role : Haubans de mat : pliage de cas identiques avec consommation pour la famille hauban, acteur direct du volet 255.
- D : haubanpickkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec prises finies.

### 25406 haubanmarkkit

- Role : Haubans de mat : marqueur et recherche rapide par empreinte pour la famille hauban, acteur direct du volet 255.
- D : haubanfoldkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec empreintes stables.

### 25407 haubanguardkit

- Role : Haubans de mat : sentinelle a seuils avec reprise mesuree pour la famille hauban, acteur direct du volet 255.
- D : haubanmarkkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec escalation encadree.

### 25408 haubanledgerkit

- Role : Haubans de mat : etat des evenements horodate pour la famille hauban, acteur direct du volet 255.
- D : haubanguardkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec export nettoye.

### 25409 haubandrillkit

- Role : Haubans de mat : exercice complet de bout en bout avec rapport pour la famille hauban, acteur direct du volet 255.
- D : haubanledgerkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec scenarios tournes.

### 25410 haubanplankkit

- Role : Haubans de mat : cadre de resultats planifies et revus pour la famille hauban, acteur direct du volet 255.
- D : haubandrillkit, coupeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hauban gagne un mode differentiel avec jalons coches.

## Lot 2541 (Herses de pontlevis) (monolithes 25411 a 25420) —

### 25411 hersegatekit

- Role : Herses de pontlevis : porte d acces avec erreurs explicites et reprise a la barre pour la famille herse, acteur direct du volet 255.
- D : learningkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec permissions explicites.

### 25412 herselogkit

- Role : Herses de pontlevis : journal avec rotation et lecture rejouable pour la famille herse, acteur direct du volet 255.
- D : hersegatekit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec retention parametree.

### 25413 hersepickkit

- Role : Herses de pontlevis : echantillonneur selectif pondere pour la famille herse, acteur direct du volet 255.
- D : herselogkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec poids ajustables.

### 25414 hersefoldkit

- Role : Herses de pontlevis : pliage de cas identiques avec consommation pour la famille herse, acteur direct du volet 255.
- D : hersepickkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec prises finies.

### 25415 hersemarkkit

- Role : Herses de pontlevis : marqueur et recherche rapide par empreinte pour la famille herse, acteur direct du volet 255.
- D : hersefoldkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec empreintes stables.

### 25416 herseguardkit

- Role : Herses de pontlevis : sentinelle a seuils avec reprise mesuree pour la famille herse, acteur direct du volet 255.
- D : hersemarkkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec escalation encadree.

### 25417 herseledgerkit

- Role : Herses de pontlevis : etat des evenements horodate pour la famille herse, acteur direct du volet 255.
- D : herseguardkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec export nettoye.

### 25418 hersedrillkit

- Role : Herses de pontlevis : exercice complet de bout en bout avec rapport pour la famille herse, acteur direct du volet 255.
- D : herseledgerkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec scenarios tournes.

### 25419 herseplankkit

- Role : Herses de pontlevis : cadre de resultats planifies et revus pour la famille herse, acteur direct du volet 255.
- D : hersedrillkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec jalons coches.

### 25420 hersesealkit

- Role : Herses de pontlevis : registre canonique signe pour la famille herse, acteur direct du volet 255.
- D : herseplankkit, cremesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herse gagne un mode differentiel avec signature locale.

## Lot 2542 (Hivers de fjord) (monolithes 25421 a 25430) —

### 25421 hiverlogkit

- Role : Hivers de fjord : journal avec rotation et lecture rejouable pour la famille hiver, acteur direct du volet 255.
- D : learningkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec retention parametree.

### 25422 hiverpickkit

- Role : Hivers de fjord : echantillonneur selectif pondere pour la famille hiver, acteur direct du volet 255.
- D : hiverlogkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec poids ajustables.

### 25423 hiverfoldkit

- Role : Hivers de fjord : pliage de cas identiques avec consommation pour la famille hiver, acteur direct du volet 255.
- D : hiverpickkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec prises finies.

### 25424 hivermarkkit

- Role : Hivers de fjord : marqueur et recherche rapide par empreinte pour la famille hiver, acteur direct du volet 255.
- D : hiverfoldkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec empreintes stables.

### 25425 hiverguardkit

- Role : Hivers de fjord : sentinelle a seuils avec reprise mesuree pour la famille hiver, acteur direct du volet 255.
- D : hivermarkkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec escalation encadree.

### 25426 hiverledgerkit

- Role : Hivers de fjord : etat des evenements horodate pour la famille hiver, acteur direct du volet 255.
- D : hiverguardkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec export nettoye.

### 25427 hiverdrillkit

- Role : Hivers de fjord : exercice complet de bout en bout avec rapport pour la famille hiver, acteur direct du volet 255.
- D : hiverledgerkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec scenarios tournes.

### 25428 hiverplankkit

- Role : Hivers de fjord : cadre de resultats planifies et revus pour la famille hiver, acteur direct du volet 255.
- D : hiverdrillkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec jalons coches.

### 25429 hiversealkit

- Role : Hivers de fjord : registre canonique signe pour la famille hiver, acteur direct du volet 255.
- D : hiverplankkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec signature locale.

### 25430 hivergatekit

- Role : Hivers de fjord : porte d acces avec erreurs explicites et reprise a la barre pour la famille hiver, acteur direct du volet 255.
- D : hiversealkit, etanggatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hiver gagne un mode differentiel avec permissions explicites.

## Lot 2543 (Houles de tempete) (monolithes 25431 a 25440) —

### 25431 houlepickkit

- Role : Houles de tempete : echantillonneur selectif pondere pour la famille houle, acteur direct du volet 255.
- D : learningkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec poids ajustables.

### 25432 houlefoldkit

- Role : Houles de tempete : pliage de cas identiques avec consommation pour la famille houle, acteur direct du volet 255.
- D : houlepickkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec prises finies.

### 25433 houlemarkkit

- Role : Houles de tempete : marqueur et recherche rapide par empreinte pour la famille houle, acteur direct du volet 255.
- D : houlefoldkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec empreintes stables.

### 25434 houleguardkit

- Role : Houles de tempete : sentinelle a seuils avec reprise mesuree pour la famille houle, acteur direct du volet 255.
- D : houlemarkkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec escalation encadree.

### 25435 houleledgerkit

- Role : Houles de tempete : etat des evenements horodate pour la famille houle, acteur direct du volet 255.
- D : houleguardkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec export nettoye.

### 25436 houledrillkit

- Role : Houles de tempete : exercice complet de bout en bout avec rapport pour la famille houle, acteur direct du volet 255.
- D : houleledgerkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec scenarios tournes.

### 25437 houleplankkit

- Role : Houles de tempete : cadre de resultats planifies et revus pour la famille houle, acteur direct du volet 255.
- D : houledrillkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec jalons coches.

### 25438 houlesealkit

- Role : Houles de tempete : registre canonique signe pour la famille houle, acteur direct du volet 255.
- D : houleplankkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec signature locale.

### 25439 houlegatekit

- Role : Houles de tempete : porte d acces avec erreurs explicites et reprise a la barre pour la famille houle, acteur direct du volet 255.
- D : houlesealkit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec permissions explicites.

### 25440 houlelogkit

- Role : Houles de tempete : journal avec rotation et lecture rejouable pour la famille houle, acteur direct du volet 255.
- D : houlegatekit, fagotlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille houle gagne un mode differentiel avec retention parametree.

## Lot 2544 (Laines de mouton) (monolithes 25441 a 25450) —

### 25441 lainefoldkit

- Role : Laines de mouton : pliage de cas identiques avec consommation pour la famille laine, acteur direct du volet 255.
- D : learningkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec prises finies.

### 25442 lainemarkkit

- Role : Laines de mouton : marqueur et recherche rapide par empreinte pour la famille laine, acteur direct du volet 255.
- D : lainefoldkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec empreintes stables.

### 25443 laineguardkit

- Role : Laines de mouton : sentinelle a seuils avec reprise mesuree pour la famille laine, acteur direct du volet 255.
- D : lainemarkkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec escalation encadree.

### 25444 laineledgerkit

- Role : Laines de mouton : etat des evenements horodate pour la famille laine, acteur direct du volet 255.
- D : laineguardkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec export nettoye.

### 25445 lainedrillkit

- Role : Laines de mouton : exercice complet de bout en bout avec rapport pour la famille laine, acteur direct du volet 255.
- D : laineledgerkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec scenarios tournes.

### 25446 laineplankkit

- Role : Laines de mouton : cadre de resultats planifies et revus pour la famille laine, acteur direct du volet 255.
- D : lainedrillkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec jalons coches.

### 25447 lainesealkit

- Role : Laines de mouton : registre canonique signe pour la famille laine, acteur direct du volet 255.
- D : laineplankkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec signature locale.

### 25448 lainegatekit

- Role : Laines de mouton : porte d acces avec erreurs explicites et reprise a la barre pour la famille laine, acteur direct du volet 255.
- D : lainesealkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec permissions explicites.

### 25449 lainelogkit

- Role : Laines de mouton : journal avec rotation et lecture rejouable pour la famille laine, acteur direct du volet 255.
- D : lainegatekit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec retention parametree.

### 25450 lainepickkit

- Role : Laines de mouton : echantillonneur selectif pondere pour la famille laine, acteur direct du volet 255.
- D : lainelogkit, fregatepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laine gagne un mode differentiel avec poids ajustables.

## Lot 2545 (Lanternes de brume) (monolithes 25451 a 25460) —

### 25451 lanternemarkkit

- Role : Lanternes de brume : marqueur et recherche rapide par empreinte pour la famille lanterne, acteur direct du volet 255.
- D : learningkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec empreintes stables.

### 25452 lanterneguardkit

- Role : Lanternes de brume : sentinelle a seuils avec reprise mesuree pour la famille lanterne, acteur direct du volet 255.
- D : lanternemarkkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec escalation encadree.

### 25453 lanterneledgerkit

- Role : Lanternes de brume : etat des evenements horodate pour la famille lanterne, acteur direct du volet 255.
- D : lanterneguardkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec export nettoye.

### 25454 lanternedrillkit

- Role : Lanternes de brume : exercice complet de bout en bout avec rapport pour la famille lanterne, acteur direct du volet 255.
- D : lanterneledgerkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec scenarios tournes.

### 25455 lanterneplankkit

- Role : Lanternes de brume : cadre de resultats planifies et revus pour la famille lanterne, acteur direct du volet 255.
- D : lanternedrillkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec jalons coches.

### 25456 lanternesealkit

- Role : Lanternes de brume : registre canonique signe pour la famille lanterne, acteur direct du volet 255.
- D : lanterneplankkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec signature locale.

### 25457 lanternegatekit

- Role : Lanternes de brume : porte d acces avec erreurs explicites et reprise a la barre pour la famille lanterne, acteur direct du volet 255.
- D : lanternesealkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec permissions explicites.

### 25458 lanternelogkit

- Role : Lanternes de brume : journal avec rotation et lecture rejouable pour la famille lanterne, acteur direct du volet 255.
- D : lanternegatekit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec retention parametree.

### 25459 lanternepickkit

- Role : Lanternes de brume : echantillonneur selectif pondere pour la famille lanterne, acteur direct du volet 255.
- D : lanternelogkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec poids ajustables.

### 25460 lanternefoldkit

- Role : Lanternes de brume : pliage de cas identiques avec consommation pour la famille lanterne, acteur direct du volet 255.
- D : lanternepickkit, gourbifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lanterne gagne un mode differentiel avec prises finies.

## Lot 2546 (Lottes de fond) (monolithes 25461 a 25470) —

### 25461 lotteguardkit

- Role : Lottes de fond : sentinelle a seuils avec reprise mesuree pour la famille lotte, acteur direct du volet 255.
- D : learningkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec escalation encadree.

### 25462 lotteledgerkit

- Role : Lottes de fond : etat des evenements horodate pour la famille lotte, acteur direct du volet 255.
- D : lotteguardkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec export nettoye.

### 25463 lottedrillkit

- Role : Lottes de fond : exercice complet de bout en bout avec rapport pour la famille lotte, acteur direct du volet 255.
- D : lotteledgerkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec scenarios tournes.

### 25464 lotteplankkit

- Role : Lottes de fond : cadre de resultats planifies et revus pour la famille lotte, acteur direct du volet 255.
- D : lottedrillkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec jalons coches.

### 25465 lottesealkit

- Role : Lottes de fond : registre canonique signe pour la famille lotte, acteur direct du volet 255.
- D : lotteplankkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec signature locale.

### 25466 lottegatekit

- Role : Lottes de fond : porte d acces avec erreurs explicites et reprise a la barre pour la famille lotte, acteur direct du volet 255.
- D : lottesealkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec permissions explicites.

### 25467 lottelogkit

- Role : Lottes de fond : journal avec rotation et lecture rejouable pour la famille lotte, acteur direct du volet 255.
- D : lottegatekit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec retention parametree.

### 25468 lottepickkit

- Role : Lottes de fond : echantillonneur selectif pondere pour la famille lotte, acteur direct du volet 255.
- D : lottelogkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec poids ajustables.

### 25469 lottefoldkit

- Role : Lottes de fond : pliage de cas identiques avec consommation pour la famille lotte, acteur direct du volet 255.
- D : lottepickkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec prises finies.

### 25470 lottemarkkit

- Role : Lottes de fond : marqueur et recherche rapide par empreinte pour la famille lotte, acteur direct du volet 255.
- D : lottefoldkit, goussemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotte gagne un mode differentiel avec empreintes stables.

## Lot 2547 (Lumieres de rampe) (monolithes 25471 a 25480) —

### 25471 lumiereledgerkit

- Role : Lumieres de rampe : etat des evenements horodate pour la famille lumiere, acteur direct du volet 255.
- D : learningkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec export nettoye.

### 25472 lumieredrillkit

- Role : Lumieres de rampe : exercice complet de bout en bout avec rapport pour la famille lumiere, acteur direct du volet 255.
- D : lumiereledgerkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec scenarios tournes.

### 25473 lumiereplankkit

- Role : Lumieres de rampe : cadre de resultats planifies et revus pour la famille lumiere, acteur direct du volet 255.
- D : lumieredrillkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec jalons coches.

### 25474 lumieresealkit

- Role : Lumieres de rampe : registre canonique signe pour la famille lumiere, acteur direct du volet 255.
- D : lumiereplankkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec signature locale.

### 25475 lumieregatekit

- Role : Lumieres de rampe : porte d acces avec erreurs explicites et reprise a la barre pour la famille lumiere, acteur direct du volet 255.
- D : lumieresealkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec permissions explicites.

### 25476 lumierelogkit

- Role : Lumieres de rampe : journal avec rotation et lecture rejouable pour la famille lumiere, acteur direct du volet 255.
- D : lumieregatekit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec retention parametree.

### 25477 lumierepickkit

- Role : Lumieres de rampe : echantillonneur selectif pondere pour la famille lumiere, acteur direct du volet 255.
- D : lumierelogkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec poids ajustables.

### 25478 lumierefoldkit

- Role : Lumieres de rampe : pliage de cas identiques avec consommation pour la famille lumiere, acteur direct du volet 255.
- D : lumierepickkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec prises finies.

### 25479 lumieremarkkit

- Role : Lumieres de rampe : marqueur et recherche rapide par empreinte pour la famille lumiere, acteur direct du volet 255.
- D : lumierefoldkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec empreintes stables.

### 25480 lumiereguardkit

- Role : Lumieres de rampe : sentinelle a seuils avec reprise mesuree pour la famille lumiere, acteur direct du volet 255.
- D : lumieremarkkit, grainguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lumiere gagne un mode differentiel avec escalation encadree.

## Lot 2548 (Mailles de haubert) (monolithes 25481 a 25490) —

### 25481 mailledrillkit

- Role : Mailles de haubert : exercice complet de bout en bout avec rapport pour la famille maille, acteur direct du volet 255.
- D : learningkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec scenarios tournes.

### 25482 mailleplankkit

- Role : Mailles de haubert : cadre de resultats planifies et revus pour la famille maille, acteur direct du volet 255.
- D : mailledrillkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec jalons coches.

### 25483 maillesealkit

- Role : Mailles de haubert : registre canonique signe pour la famille maille, acteur direct du volet 255.
- D : mailleplankkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec signature locale.

### 25484 maillegatekit

- Role : Mailles de haubert : porte d acces avec erreurs explicites et reprise a la barre pour la famille maille, acteur direct du volet 255.
- D : maillesealkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec permissions explicites.

### 25485 maillelogkit

- Role : Mailles de haubert : journal avec rotation et lecture rejouable pour la famille maille, acteur direct du volet 255.
- D : maillegatekit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec retention parametree.

### 25486 maillepickkit

- Role : Mailles de haubert : echantillonneur selectif pondere pour la famille maille, acteur direct du volet 255.
- D : maillelogkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec poids ajustables.

### 25487 maillefoldkit

- Role : Mailles de haubert : pliage de cas identiques avec consommation pour la famille maille, acteur direct du volet 255.
- D : maillepickkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec prises finies.

### 25488 maillemarkkit

- Role : Mailles de haubert : marqueur et recherche rapide par empreinte pour la famille maille, acteur direct du volet 255.
- D : maillefoldkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec empreintes stables.

### 25489 mailleguardkit

- Role : Mailles de haubert : sentinelle a seuils avec reprise mesuree pour la famille maille, acteur direct du volet 255.
- D : maillemarkkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec escalation encadree.

### 25490 mailleledgerkit

- Role : Mailles de haubert : etat des evenements horodate pour la famille maille, acteur direct du volet 255.
- D : mailleguardkit, greffeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille maille gagne un mode differentiel avec export nettoye.

## Lot 2549 (Matelas de dortoir) (monolithes 25491 a 25500) —

### 25491 matelasplankkit

- Role : Matelas de dortoir : cadre de resultats planifies et revus pour la famille matelas, acteur direct du volet 255.
- D : learningkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec jalons coches.

### 25492 matelassealkit

- Role : Matelas de dortoir : registre canonique signe pour la famille matelas, acteur direct du volet 255.
- D : matelasplankkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec signature locale.

### 25493 matelasgatekit

- Role : Matelas de dortoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille matelas, acteur direct du volet 255.
- D : matelassealkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec permissions explicites.

### 25494 matelaslogkit

- Role : Matelas de dortoir : journal avec rotation et lecture rejouable pour la famille matelas, acteur direct du volet 255.
- D : matelasgatekit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec retention parametree.

### 25495 matelaspickkit

- Role : Matelas de dortoir : echantillonneur selectif pondere pour la famille matelas, acteur direct du volet 255.
- D : matelaslogkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec poids ajustables.

### 25496 matelasfoldkit

- Role : Matelas de dortoir : pliage de cas identiques avec consommation pour la famille matelas, acteur direct du volet 255.
- D : matelaspickkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec prises finies.

### 25497 matelasmarkkit

- Role : Matelas de dortoir : marqueur et recherche rapide par empreinte pour la famille matelas, acteur direct du volet 255.
- D : matelasfoldkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec empreintes stables.

### 25498 matelasguardkit

- Role : Matelas de dortoir : sentinelle a seuils avec reprise mesuree pour la famille matelas, acteur direct du volet 255.
- D : matelasmarkkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec escalation encadree.

### 25499 matelasledgerkit

- Role : Matelas de dortoir : etat des evenements horodate pour la famille matelas, acteur direct du volet 255.
- D : matelasguardkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec export nettoye.

### 25500 matelasdrillkit

- Role : Matelas de dortoir : exercice complet de bout en bout avec rapport pour la famille matelas, acteur direct du volet 255.
- D : matelasledgerkit, hameaudrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille matelas gagne un mode differentiel avec scenarios tournes.  
Fin du volet 255 (25401 a 25500).