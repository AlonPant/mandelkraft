# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 158 (15701 a 15800)

Volet 158 : 100 monolithes numerotes de 15701 a 15800, dependances et noms verifies mecaniquement contre les volets 1 a 157 (volets 1 a 157), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 157, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 15800.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 157 issus des canvases livres, ranges de 1571 a 1580 avec rappel des volets 1 a 157 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

pochon|Pochons de graine  
poivron|Poivrons de cassette  
polka|Polkas de bal  
pouliot|Pouliots de varech  
prunelle|Prunelles de baudrier  
pulicaire|Pulicaires de pelouse  
purin|Purins de tonnelet  
pyrole|Pyroles de couvert  
quetzal|Quetzals de tepui  
raphanus|Raphanus de jachere

## Lot 1571 (Pochons de graine) (monolithes 15701 a 15710) —

### 15701 pochonsealkit

- Role : Pochons de graine : registre canonique signe pour la famille pochon, acteur direct du volet 158.
- D : learningkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec signature locale.

### 15702 pochongatekit

- Role : Pochons de graine : porte d acces avec erreurs explicites et reprise a la barre pour la famille pochon, acteur direct du volet 158.
- D : pochonsealkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec permissions explicites.

### 15703 pochonlogkit

- Role : Pochons de graine : journal avec rotation et lecture rejouable pour la famille pochon, acteur direct du volet 158.
- D : pochongatekit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec retention parametree.

### 15704 pochonpickkit

- Role : Pochons de graine : echantillonneur selectif pondere pour la famille pochon, acteur direct du volet 158.
- D : pochonlogkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec poids ajustables.

### 15705 pochonfoldkit

- Role : Pochons de graine : pliage de cas identiques avec consommation pour la famille pochon, acteur direct du volet 158.
- D : pochonpickkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec prises finies.

### 15706 pochonmarkkit

- Role : Pochons de graine : marqueur et recherche rapide par empreinte pour la famille pochon, acteur direct du volet 158.
- D : pochonfoldkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec empreintes stables.

### 15707 pochonguardkit

- Role : Pochons de graine : sentinelle a seuils avec reprise mesuree pour la famille pochon, acteur direct du volet 158.
- D : pochonmarkkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec escalation encadree.

### 15708 pochonledgerkit

- Role : Pochons de graine : etat des evenements horodate pour la famille pochon, acteur direct du volet 158.
- D : pochonguardkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec export nettoye.

### 15709 pochondrillkit

- Role : Pochons de graine : exercice complet de bout en bout avec rapport pour la famille pochon, acteur direct du volet 158.
- D : pochonledgerkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec scenarios tournes.

### 15710 pochonplankkit

- Role : Pochons de graine : cadre de resultats planifies et revus pour la famille pochon, acteur direct du volet 158.
- D : pochondrillkit, gymnoteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pochon gagne un mode differentiel avec jalons coches.

## Lot 1572 (Poivrons de cassette) (monolithes 15711 a 15720) —

### 15711 poivrongatekit

- Role : Poivrons de cassette : porte d acces avec erreurs explicites et reprise a la barre pour la famille poivron, acteur direct du volet 158.
- D : learningkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec permissions explicites.

### 15712 poivronlogkit

- Role : Poivrons de cassette : journal avec rotation et lecture rejouable pour la famille poivron, acteur direct du volet 158.
- D : poivrongatekit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec retention parametree.

### 15713 poivronpickkit

- Role : Poivrons de cassette : echantillonneur selectif pondere pour la famille poivron, acteur direct du volet 158.
- D : poivronlogkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec poids ajustables.

### 15714 poivronfoldkit

- Role : Poivrons de cassette : pliage de cas identiques avec consommation pour la famille poivron, acteur direct du volet 158.
- D : poivronpickkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec prises finies.

### 15715 poivronmarkkit

- Role : Poivrons de cassette : marqueur et recherche rapide par empreinte pour la famille poivron, acteur direct du volet 158.
- D : poivronfoldkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec empreintes stables.

### 15716 poivronguardkit

- Role : Poivrons de cassette : sentinelle a seuils avec reprise mesuree pour la famille poivron, acteur direct du volet 158.
- D : poivronmarkkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec escalation encadree.

### 15717 poivronledgerkit

- Role : Poivrons de cassette : etat des evenements horodate pour la famille poivron, acteur direct du volet 158.
- D : poivronguardkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec export nettoye.

### 15718 poivrondrillkit

- Role : Poivrons de cassette : exercice complet de bout en bout avec rapport pour la famille poivron, acteur direct du volet 158.
- D : poivronledgerkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec scenarios tournes.

### 15719 poivronplankkit

- Role : Poivrons de cassette : cadre de resultats planifies et revus pour la famille poivron, acteur direct du volet 158.
- D : poivrondrillkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec jalons coches.

### 15720 poivronsealkit

- Role : Poivrons de cassette : registre canonique signe pour la famille poivron, acteur direct du volet 158.
- D : poivronplankkit, liardsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille poivron gagne un mode differentiel avec signature locale.

## Lot 1573 (Polkas de bal) (monolithes 15721 a 15730) —

### 15721 polkalogkit

- Role : Polkas de bal : journal avec rotation et lecture rejouable pour la famille polka, acteur direct du volet 158.
- D : learningkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec retention parametree.

### 15722 polkapickkit

- Role : Polkas de bal : echantillonneur selectif pondere pour la famille polka, acteur direct du volet 158.
- D : polkalogkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec poids ajustables.

### 15723 polkafoldkit

- Role : Polkas de bal : pliage de cas identiques avec consommation pour la famille polka, acteur direct du volet 158.
- D : polkapickkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec prises finies.

### 15724 polkamarkkit

- Role : Polkas de bal : marqueur et recherche rapide par empreinte pour la famille polka, acteur direct du volet 158.
- D : polkafoldkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec empreintes stables.

### 15725 polkaguardkit

- Role : Polkas de bal : sentinelle a seuils avec reprise mesuree pour la famille polka, acteur direct du volet 158.
- D : polkamarkkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec escalation encadree.

### 15726 polkaledgerkit

- Role : Polkas de bal : etat des evenements horodate pour la famille polka, acteur direct du volet 158.
- D : polkaguardkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec export nettoye.

### 15727 polkadrillkit

- Role : Polkas de bal : exercice complet de bout en bout avec rapport pour la famille polka, acteur direct du volet 158.
- D : polkaledgerkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec scenarios tournes.

### 15728 polkaplankkit

- Role : Polkas de bal : cadre de resultats planifies et revus pour la famille polka, acteur direct du volet 158.
- D : polkadrillkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec jalons coches.

### 15729 polkasealkit

- Role : Polkas de bal : registre canonique signe pour la famille polka, acteur direct du volet 158.
- D : polkaplankkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec signature locale.

### 15730 polkagatekit

- Role : Polkas de bal : porte d acces avec erreurs explicites et reprise a la barre pour la famille polka, acteur direct du volet 158.
- D : polkasealkit, macarongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille polka gagne un mode differentiel avec permissions explicites.

## Lot 1574 (Pouliots de varech) (monolithes 15731 a 15740) —

### 15731 pouliotpickkit

- Role : Pouliots de varech : echantillonneur selectif pondere pour la famille pouliot, acteur direct du volet 158.
- D : learningkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec poids ajustables.

### 15732 pouliotfoldkit

- Role : Pouliots de varech : pliage de cas identiques avec consommation pour la famille pouliot, acteur direct du volet 158.
- D : pouliotpickkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec prises finies.

### 15733 pouliotmarkkit

- Role : Pouliots de varech : marqueur et recherche rapide par empreinte pour la famille pouliot, acteur direct du volet 158.
- D : pouliotfoldkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec empreintes stables.

### 15734 pouliotguardkit

- Role : Pouliots de varech : sentinelle a seuils avec reprise mesuree pour la famille pouliot, acteur direct du volet 158.
- D : pouliotmarkkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec escalation encadree.

### 15735 pouliotledgerkit

- Role : Pouliots de varech : etat des evenements horodate pour la famille pouliot, acteur direct du volet 158.
- D : pouliotguardkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec export nettoye.

### 15736 pouliotdrillkit

- Role : Pouliots de varech : exercice complet de bout en bout avec rapport pour la famille pouliot, acteur direct du volet 158.
- D : pouliotledgerkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec scenarios tournes.

### 15737 pouliotplankkit

- Role : Pouliots de varech : cadre de resultats planifies et revus pour la famille pouliot, acteur direct du volet 158.
- D : pouliotdrillkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec jalons coches.

### 15738 pouliotsealkit

- Role : Pouliots de varech : registre canonique signe pour la famille pouliot, acteur direct du volet 158.
- D : pouliotplankkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec signature locale.

### 15739 pouliotgatekit

- Role : Pouliots de varech : porte d acces avec erreurs explicites et reprise a la barre pour la famille pouliot, acteur direct du volet 158.
- D : pouliotsealkit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec permissions explicites.

### 15740 pouliotlogkit

- Role : Pouliots de varech : journal avec rotation et lecture rejouable pour la famille pouliot, acteur direct du volet 158.
- D : pouliotgatekit, martinetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pouliot gagne un mode differentiel avec retention parametree.

## Lot 1575 (Prunelles de baudrier) (monolithes 15741 a 15750) —

### 15741 prunellefoldkit

- Role : Prunelles de baudrier : pliage de cas identiques avec consommation pour la famille prunelle, acteur direct du volet 158.
- D : learningkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec prises finies.

### 15742 prunellemarkkit

- Role : Prunelles de baudrier : marqueur et recherche rapide par empreinte pour la famille prunelle, acteur direct du volet 158.
- D : prunellefoldkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec empreintes stables.

### 15743 prunelleguardkit

- Role : Prunelles de baudrier : sentinelle a seuils avec reprise mesuree pour la famille prunelle, acteur direct du volet 158.
- D : prunellemarkkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec escalation encadree.

### 15744 prunelleledgerkit

- Role : Prunelles de baudrier : etat des evenements horodate pour la famille prunelle, acteur direct du volet 158.
- D : prunelleguardkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec export nettoye.

### 15745 prunelledrillkit

- Role : Prunelles de baudrier : exercice complet de bout en bout avec rapport pour la famille prunelle, acteur direct du volet 158.
- D : prunelleledgerkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec scenarios tournes.

### 15746 prunelleplankkit

- Role : Prunelles de baudrier : cadre de resultats planifies et revus pour la famille prunelle, acteur direct du volet 158.
- D : prunelledrillkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec jalons coches.

### 15747 prunellesealkit

- Role : Prunelles de baudrier : registre canonique signe pour la famille prunelle, acteur direct du volet 158.
- D : prunelleplankkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec signature locale.

### 15748 prunellegatekit

- Role : Prunelles de baudrier : porte d acces avec erreurs explicites et reprise a la barre pour la famille prunelle, acteur direct du volet 158.
- D : prunellesealkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec permissions explicites.

### 15749 prunellelogkit

- Role : Prunelles de baudrier : journal avec rotation et lecture rejouable pour la famille prunelle, acteur direct du volet 158.
- D : prunellegatekit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec retention parametree.

### 15750 prunellepickkit

- Role : Prunelles de baudrier : echantillonneur selectif pondere pour la famille prunelle, acteur direct du volet 158.
- D : prunellelogkit, mitonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille prunelle gagne un mode differentiel avec poids ajustables.

## Lot 1576 (Pulicaires de pelouse) (monolithes 15751 a 15760) —

### 15751 pulicairemarkkit

- Role : Pulicaires de pelouse : marqueur et recherche rapide par empreinte pour la famille pulicaire, acteur direct du volet 158.
- D : learningkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec empreintes stables.

### 15752 pulicaireguardkit

- Role : Pulicaires de pelouse : sentinelle a seuils avec reprise mesuree pour la famille pulicaire, acteur direct du volet 158.
- D : pulicairemarkkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec escalation encadree.

### 15753 pulicaireledgerkit

- Role : Pulicaires de pelouse : etat des evenements horodate pour la famille pulicaire, acteur direct du volet 158.
- D : pulicaireguardkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec export nettoye.

### 15754 pulicairedrillkit

- Role : Pulicaires de pelouse : exercice complet de bout en bout avec rapport pour la famille pulicaire, acteur direct du volet 158.
- D : pulicaireledgerkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec scenarios tournes.

### 15755 pulicaireplankkit

- Role : Pulicaires de pelouse : cadre de resultats planifies et revus pour la famille pulicaire, acteur direct du volet 158.
- D : pulicairedrillkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec jalons coches.

### 15756 pulicairesealkit

- Role : Pulicaires de pelouse : registre canonique signe pour la famille pulicaire, acteur direct du volet 158.
- D : pulicaireplankkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec signature locale.

### 15757 pulicairegatekit

- Role : Pulicaires de pelouse : porte d acces avec erreurs explicites et reprise a la barre pour la famille pulicaire, acteur direct du volet 158.
- D : pulicairesealkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec permissions explicites.

### 15758 pulicairelogkit

- Role : Pulicaires de pelouse : journal avec rotation et lecture rejouable pour la famille pulicaire, acteur direct du volet 158.
- D : pulicairegatekit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec retention parametree.

### 15759 pulicairepickkit

- Role : Pulicaires de pelouse : echantillonneur selectif pondere pour la famille pulicaire, acteur direct du volet 158.
- D : pulicairelogkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec poids ajustables.

### 15760 pulicairefoldkit

- Role : Pulicaires de pelouse : pliage de cas identiques avec consommation pour la famille pulicaire, acteur direct du volet 158.
- D : pulicairepickkit, morionfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pulicaire gagne un mode differentiel avec prises finies.

## Lot 1577 (Purins de tonnelet) (monolithes 15761 a 15770) —

### 15761 puringuardkit

- Role : Purins de tonnelet : sentinelle a seuils avec reprise mesuree pour la famille purin, acteur direct du volet 158.
- D : learningkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec escalation encadree.

### 15762 purinledgerkit

- Role : Purins de tonnelet : etat des evenements horodate pour la famille purin, acteur direct du volet 158.
- D : puringuardkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec export nettoye.

### 15763 purindrillkit

- Role : Purins de tonnelet : exercice complet de bout en bout avec rapport pour la famille purin, acteur direct du volet 158.
- D : purinledgerkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec scenarios tournes.

### 15764 purinplankkit

- Role : Purins de tonnelet : cadre de resultats planifies et revus pour la famille purin, acteur direct du volet 158.
- D : purindrillkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec jalons coches.

### 15765 purinsealkit

- Role : Purins de tonnelet : registre canonique signe pour la famille purin, acteur direct du volet 158.
- D : purinplankkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec signature locale.

### 15766 puringatekit

- Role : Purins de tonnelet : porte d acces avec erreurs explicites et reprise a la barre pour la famille purin, acteur direct du volet 158.
- D : purinsealkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec permissions explicites.

### 15767 purinlogkit

- Role : Purins de tonnelet : journal avec rotation et lecture rejouable pour la famille purin, acteur direct du volet 158.
- D : puringatekit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec retention parametree.

### 15768 purinpickkit

- Role : Purins de tonnelet : echantillonneur selectif pondere pour la famille purin, acteur direct du volet 158.
- D : purinlogkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec poids ajustables.

### 15769 purinfoldkit

- Role : Purins de tonnelet : pliage de cas identiques avec consommation pour la famille purin, acteur direct du volet 158.
- D : purinpickkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec prises finies.

### 15770 purinmarkkit

- Role : Purins de tonnelet : marqueur et recherche rapide par empreinte pour la famille purin, acteur direct du volet 158.
- D : purinfoldkit, murexmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille purin gagne un mode differentiel avec empreintes stables.

## Lot 1578 (Pyroles de couvert) (monolithes 15771 a 15780) —

### 15771 pyroleledgerkit

- Role : Pyroles de couvert : etat des evenements horodate pour la famille pyrole, acteur direct du volet 158.
- D : learningkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec export nettoye.

### 15772 pyroledrillkit

- Role : Pyroles de couvert : exercice complet de bout en bout avec rapport pour la famille pyrole, acteur direct du volet 158.
- D : pyroleledgerkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec scenarios tournes.

### 15773 pyroleplankkit

- Role : Pyroles de couvert : cadre de resultats planifies et revus pour la famille pyrole, acteur direct du volet 158.
- D : pyroledrillkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec jalons coches.

### 15774 pyrolesealkit

- Role : Pyroles de couvert : registre canonique signe pour la famille pyrole, acteur direct du volet 158.
- D : pyroleplankkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec signature locale.

### 15775 pyrolegatekit

- Role : Pyroles de couvert : porte d acces avec erreurs explicites et reprise a la barre pour la famille pyrole, acteur direct du volet 158.
- D : pyrolesealkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec permissions explicites.

### 15776 pyrolelogkit

- Role : Pyroles de couvert : journal avec rotation et lecture rejouable pour la famille pyrole, acteur direct du volet 158.
- D : pyrolegatekit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec retention parametree.

### 15777 pyrolepickkit

- Role : Pyroles de couvert : echantillonneur selectif pondere pour la famille pyrole, acteur direct du volet 158.
- D : pyrolelogkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec poids ajustables.

### 15778 pyrolefoldkit

- Role : Pyroles de couvert : pliage de cas identiques avec consommation pour la famille pyrole, acteur direct du volet 158.
- D : pyrolepickkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec prises finies.

### 15779 pyrolemarkkit

- Role : Pyroles de couvert : marqueur et recherche rapide par empreinte pour la famille pyrole, acteur direct du volet 158.
- D : pyrolefoldkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec empreintes stables.

### 15780 pyroleguardkit

- Role : Pyroles de couvert : sentinelle a seuils avec reprise mesuree pour la famille pyrole, acteur direct du volet 158.
- D : pyrolemarkkit, paradisguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pyrole gagne un mode differentiel avec escalation encadree.

## Lot 1579 (Quetzals de tepui) (monolithes 15781 a 15790) —

### 15781 quetzaldrillkit

- Role : Quetzals de tepui : exercice complet de bout en bout avec rapport pour la famille quetzal, acteur direct du volet 158.
- D : learningkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec scenarios tournes.

### 15782 quetzalplankkit

- Role : Quetzals de tepui : cadre de resultats planifies et revus pour la famille quetzal, acteur direct du volet 158.
- D : quetzaldrillkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec jalons coches.

### 15783 quetzalsealkit

- Role : Quetzals de tepui : registre canonique signe pour la famille quetzal, acteur direct du volet 158.
- D : quetzalplankkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec signature locale.

### 15784 quetzalgatekit

- Role : Quetzals de tepui : porte d acces avec erreurs explicites et reprise a la barre pour la famille quetzal, acteur direct du volet 158.
- D : quetzalsealkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec permissions explicites.

### 15785 quetzallogkit

- Role : Quetzals de tepui : journal avec rotation et lecture rejouable pour la famille quetzal, acteur direct du volet 158.
- D : quetzalgatekit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec retention parametree.

### 15786 quetzalpickkit

- Role : Quetzals de tepui : echantillonneur selectif pondere pour la famille quetzal, acteur direct du volet 158.
- D : quetzallogkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec poids ajustables.

### 15787 quetzalfoldkit

- Role : Quetzals de tepui : pliage de cas identiques avec consommation pour la famille quetzal, acteur direct du volet 158.
- D : quetzalpickkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec prises finies.

### 15788 quetzalmarkkit

- Role : Quetzals de tepui : marqueur et recherche rapide par empreinte pour la famille quetzal, acteur direct du volet 158.
- D : quetzalfoldkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec empreintes stables.

### 15789 quetzalguardkit

- Role : Quetzals de tepui : sentinelle a seuils avec reprise mesuree pour la famille quetzal, acteur direct du volet 158.
- D : quetzalmarkkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec escalation encadree.

### 15790 quetzalledgerkit

- Role : Quetzals de tepui : etat des evenements horodate pour la famille quetzal, acteur direct du volet 158.
- D : quetzalguardkit, pistonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille quetzal gagne un mode differentiel avec export nettoye.

## Lot 1580 (gouvernance bilan des 15800) (monolithes 15791 a 15800) —

### 15791 raphanusplankkit

- Role : gouvernance bilan des 15800 : cadre de resultats planifies et revus pour la famille raphanus, acteur direct du volet 158.
- D : learningkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec jalons coches.

### 15792 raphanussealkit

- Role : gouvernance bilan des 15800 : registre canonique signe pour la famille raphanus, acteur direct du volet 158.
- D : raphanusplankkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec signature locale.

### 15793 raphanusgatekit

- Role : gouvernance bilan des 15800 : porte d acces avec erreurs explicites et reprise a la barre pour la famille raphanus, acteur direct du volet 158.
- D : raphanussealkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec permissions explicites.

### 15794 raphanuslogkit

- Role : gouvernance bilan des 15800 : journal avec rotation et lecture rejouable pour la famille raphanus, acteur direct du volet 158.
- D : raphanusgatekit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec retention parametree.

### 15795 raphanuspickkit

- Role : gouvernance bilan des 15800 : echantillonneur selectif pondere pour la famille raphanus, acteur direct du volet 158.
- D : raphanuslogkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec poids ajustables.

### 15796 raphanusfoldkit

- Role : gouvernance bilan des 15800 : pliage de cas identiques avec consommation pour la famille raphanus, acteur direct du volet 158.
- D : raphanuspickkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec prises finies.

### 15797 raphanusmarkkit

- Role : gouvernance bilan des 15800 : marqueur et recherche rapide par empreinte pour la famille raphanus, acteur direct du volet 158.
- D : raphanusfoldkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec empreintes stables.

### 15798 raphanusguardkit

- Role : gouvernance bilan des 15800 : sentinelle a seuils avec reprise mesuree pour la famille raphanus, acteur direct du volet 158.
- D : raphanusmarkkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec escalation encadree.

### 15799 raphanusledgerkit

- Role : gouvernance bilan des 15800 : etat des evenements horodate pour la famille raphanus, acteur direct du volet 158.
- D : raphanusguardkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec export nettoye.

### 15800 raphanusdrillkit

- Role : gouvernance bilan des 15800 : exercice complet de bout en bout avec rapport pour la famille raphanus, acteur direct du volet 158.
- D : raphanusledgerkit, plastrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille raphanus gagne un mode differentiel avec scenarios tournes.  
Fin du volet 158 (15701 a 15800).