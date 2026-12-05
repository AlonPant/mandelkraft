# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 261 (26001 a 26100)

Volet 261 : 100 monolithes numerotes de 26001 a 26100, dependances et noms verifies mecaniquement contre les volets 1 a 260 (volets 1 a 260), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 260, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26100.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 260 issus des canvases livres, ranges de 2600 a 2610 avec rappel des volets 1 a 260 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

recolte|Recoltes de vendange  
refuge|Refuges de verdure  
reliure|Reliures de parchemin  
remorque|Remorques de port  
rempart|Remparts de cite  
rente|Rentes de dot  
rhumb|Rhumbs de loch  
rideau|Rideaux de loge  
rinceau|Rinceaux de chapiteau  
viande|Viandes de boucherie

## Lot 2600 (Recoltes de vendange) (monolithes 26001 a 26010) —

### 26001 recoltesealkit

- Role : Recoltes de vendange : registre canonique signe pour la famille recolte, acteur direct du volet 261.
- D : learningkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec signature locale.

### 26002 recoltegatekit

- Role : Recoltes de vendange : porte d acces avec erreurs explicites et reprise a la barre pour la famille recolte, acteur direct du volet 261.
- D : recoltesealkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec permissions explicites.

### 26003 recoltelogkit

- Role : Recoltes de vendange : journal avec rotation et lecture rejouable pour la famille recolte, acteur direct du volet 261.
- D : recoltegatekit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec retention parametree.

### 26004 recoltepickkit

- Role : Recoltes de vendange : echantillonneur selectif pondere pour la famille recolte, acteur direct du volet 261.
- D : recoltelogkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec poids ajustables.

### 26005 recoltefoldkit

- Role : Recoltes de vendange : pliage de cas identiques avec consommation pour la famille recolte, acteur direct du volet 261.
- D : recoltepickkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec prises finies.

### 26006 recoltemarkkit

- Role : Recoltes de vendange : marqueur et recherche rapide par empreinte pour la famille recolte, acteur direct du volet 261.
- D : recoltefoldkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec empreintes stables.

### 26007 recolteguardkit

- Role : Recoltes de vendange : sentinelle a seuils avec reprise mesuree pour la famille recolte, acteur direct du volet 261.
- D : recoltemarkkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec escalation encadree.

### 26008 recolteledgerkit

- Role : Recoltes de vendange : etat des evenements horodate pour la famille recolte, acteur direct du volet 261.
- D : recolteguardkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec export nettoye.

### 26009 recoltedrillkit

- Role : Recoltes de vendange : exercice complet de bout en bout avec rapport pour la famille recolte, acteur direct du volet 261.
- D : recolteledgerkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec scenarios tournes.

### 26010 recolteplankkit

- Role : Recoltes de vendange : cadre de resultats planifies et revus pour la famille recolte, acteur direct du volet 261.
- D : recoltedrillkit, quignonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille recolte gagne un mode differentiel avec jalons coches.

## Lot 2601 (Refuges de verdure) (monolithes 26011 a 26020) —

### 26011 refugegatekit

- Role : Refuges de verdure : porte d acces avec erreurs explicites et reprise a la barre pour la famille refuge, acteur direct du volet 261.
- D : learningkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec permissions explicites.

### 26012 refugelogkit

- Role : Refuges de verdure : journal avec rotation et lecture rejouable pour la famille refuge, acteur direct du volet 261.
- D : refugegatekit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec retention parametree.

### 26013 refugepickkit

- Role : Refuges de verdure : echantillonneur selectif pondere pour la famille refuge, acteur direct du volet 261.
- D : refugelogkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec poids ajustables.

### 26014 refugefoldkit

- Role : Refuges de verdure : pliage de cas identiques avec consommation pour la famille refuge, acteur direct du volet 261.
- D : refugepickkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec prises finies.

### 26015 refugemarkkit

- Role : Refuges de verdure : marqueur et recherche rapide par empreinte pour la famille refuge, acteur direct du volet 261.
- D : refugefoldkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec empreintes stables.

### 26016 refugeguardkit

- Role : Refuges de verdure : sentinelle a seuils avec reprise mesuree pour la famille refuge, acteur direct du volet 261.
- D : refugemarkkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec escalation encadree.

### 26017 refugeledgerkit

- Role : Refuges de verdure : etat des evenements horodate pour la famille refuge, acteur direct du volet 261.
- D : refugeguardkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec export nettoye.

### 26018 refugedrillkit

- Role : Refuges de verdure : exercice complet de bout en bout avec rapport pour la famille refuge, acteur direct du volet 261.
- D : refugeledgerkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec scenarios tournes.

### 26019 refugeplankkit

- Role : Refuges de verdure : cadre de resultats planifies et revus pour la famille refuge, acteur direct du volet 261.
- D : refugedrillkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec jalons coches.

### 26020 refugesealkit

- Role : Refuges de verdure : registre canonique signe pour la famille refuge, acteur direct du volet 261.
- D : refugeplankkit, quillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille refuge gagne un mode differentiel avec signature locale.

## Lot 2602 (Reliures de parchemin) (monolithes 26021 a 26030) —

### 26021 reliurelogkit

- Role : Reliures de parchemin : journal avec rotation et lecture rejouable pour la famille reliure, acteur direct du volet 261.
- D : learningkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec retention parametree.

### 26022 reliurepickkit

- Role : Reliures de parchemin : echantillonneur selectif pondere pour la famille reliure, acteur direct du volet 261.
- D : reliurelogkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec poids ajustables.

### 26023 reliurefoldkit

- Role : Reliures de parchemin : pliage de cas identiques avec consommation pour la famille reliure, acteur direct du volet 261.
- D : reliurepickkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec prises finies.

### 26024 reliuremarkkit

- Role : Reliures de parchemin : marqueur et recherche rapide par empreinte pour la famille reliure, acteur direct du volet 261.
- D : reliurefoldkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec empreintes stables.

### 26025 reliureguardkit

- Role : Reliures de parchemin : sentinelle a seuils avec reprise mesuree pour la famille reliure, acteur direct du volet 261.
- D : reliuremarkkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec escalation encadree.

### 26026 reliureledgerkit

- Role : Reliures de parchemin : etat des evenements horodate pour la famille reliure, acteur direct du volet 261.
- D : reliureguardkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec export nettoye.

### 26027 reliuredrillkit

- Role : Reliures de parchemin : exercice complet de bout en bout avec rapport pour la famille reliure, acteur direct du volet 261.
- D : reliureledgerkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec scenarios tournes.

### 26028 reliureplankkit

- Role : Reliures de parchemin : cadre de resultats planifies et revus pour la famille reliure, acteur direct du volet 261.
- D : reliuredrillkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec jalons coches.

### 26029 reliuresealkit

- Role : Reliures de parchemin : registre canonique signe pour la famille reliure, acteur direct du volet 261.
- D : reliureplankkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec signature locale.

### 26030 reliuregatekit

- Role : Reliures de parchemin : porte d acces avec erreurs explicites et reprise a la barre pour la famille reliure, acteur direct du volet 261.
- D : reliuresealkit, rabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille reliure gagne un mode differentiel avec permissions explicites.

## Lot 2603 (Remorques de port) (monolithes 26031 a 26040) —

### 26031 remorquepickkit

- Role : Remorques de port : echantillonneur selectif pondere pour la famille remorque, acteur direct du volet 261.
- D : learningkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec poids ajustables.

### 26032 remorquefoldkit

- Role : Remorques de port : pliage de cas identiques avec consommation pour la famille remorque, acteur direct du volet 261.
- D : remorquepickkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec prises finies.

### 26033 remorquemarkkit

- Role : Remorques de port : marqueur et recherche rapide par empreinte pour la famille remorque, acteur direct du volet 261.
- D : remorquefoldkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec empreintes stables.

### 26034 remorqueguardkit

- Role : Remorques de port : sentinelle a seuils avec reprise mesuree pour la famille remorque, acteur direct du volet 261.
- D : remorquemarkkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec escalation encadree.

### 26035 remorqueledgerkit

- Role : Remorques de port : etat des evenements horodate pour la famille remorque, acteur direct du volet 261.
- D : remorqueguardkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec export nettoye.

### 26036 remorquedrillkit

- Role : Remorques de port : exercice complet de bout en bout avec rapport pour la famille remorque, acteur direct du volet 261.
- D : remorqueledgerkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec scenarios tournes.

### 26037 remorqueplankkit

- Role : Remorques de port : cadre de resultats planifies et revus pour la famille remorque, acteur direct du volet 261.
- D : remorquedrillkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec jalons coches.

### 26038 remorquesealkit

- Role : Remorques de port : registre canonique signe pour la famille remorque, acteur direct du volet 261.
- D : remorqueplankkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec signature locale.

### 26039 remorquegatekit

- Role : Remorques de port : porte d acces avec erreurs explicites et reprise a la barre pour la famille remorque, acteur direct du volet 261.
- D : remorquesealkit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec permissions explicites.

### 26040 remorquelogkit

- Role : Remorques de port : journal avec rotation et lecture rejouable pour la famille remorque, acteur direct du volet 261.
- D : remorquegatekit, raccordlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille remorque gagne un mode differentiel avec retention parametree.

## Lot 2604 (Remparts de cite) (monolithes 26041 a 26050) —

### 26041 rempartfoldkit

- Role : Remparts de cite : pliage de cas identiques avec consommation pour la famille rempart, acteur direct du volet 261.
- D : learningkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec prises finies.

### 26042 rempartmarkkit

- Role : Remparts de cite : marqueur et recherche rapide par empreinte pour la famille rempart, acteur direct du volet 261.
- D : rempartfoldkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec empreintes stables.

### 26043 rempartguardkit

- Role : Remparts de cite : sentinelle a seuils avec reprise mesuree pour la famille rempart, acteur direct du volet 261.
- D : rempartmarkkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec escalation encadree.

### 26044 rempartledgerkit

- Role : Remparts de cite : etat des evenements horodate pour la famille rempart, acteur direct du volet 261.
- D : rempartguardkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec export nettoye.

### 26045 rempartdrillkit

- Role : Remparts de cite : exercice complet de bout en bout avec rapport pour la famille rempart, acteur direct du volet 261.
- D : rempartledgerkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec scenarios tournes.

### 26046 rempartplankkit

- Role : Remparts de cite : cadre de resultats planifies et revus pour la famille rempart, acteur direct du volet 261.
- D : rempartdrillkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec jalons coches.

### 26047 rempartsealkit

- Role : Remparts de cite : registre canonique signe pour la famille rempart, acteur direct du volet 261.
- D : rempartplankkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec signature locale.

### 26048 rempartgatekit

- Role : Remparts de cite : porte d acces avec erreurs explicites et reprise a la barre pour la famille rempart, acteur direct du volet 261.
- D : rempartsealkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec permissions explicites.

### 26049 rempartlogkit

- Role : Remparts de cite : journal avec rotation et lecture rejouable pour la famille rempart, acteur direct du volet 261.
- D : rempartgatekit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec retention parametree.

### 26050 rempartpickkit

- Role : Remparts de cite : echantillonneur selectif pondere pour la famille rempart, acteur direct du volet 261.
- D : rempartlogkit, radeaupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rempart gagne un mode differentiel avec poids ajustables.

## Lot 2605 (Rentes de dot) (monolithes 26051 a 26060) —

### 26051 rentemarkkit

- Role : Rentes de dot : marqueur et recherche rapide par empreinte pour la famille rente, acteur direct du volet 261.
- D : learningkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec empreintes stables.

### 26052 renteguardkit

- Role : Rentes de dot : sentinelle a seuils avec reprise mesuree pour la famille rente, acteur direct du volet 261.
- D : rentemarkkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec escalation encadree.

### 26053 renteledgerkit

- Role : Rentes de dot : etat des evenements horodate pour la famille rente, acteur direct du volet 261.
- D : renteguardkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec export nettoye.

### 26054 rentedrillkit

- Role : Rentes de dot : exercice complet de bout en bout avec rapport pour la famille rente, acteur direct du volet 261.
- D : renteledgerkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec scenarios tournes.

### 26055 renteplankkit

- Role : Rentes de dot : cadre de resultats planifies et revus pour la famille rente, acteur direct du volet 261.
- D : rentedrillkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec jalons coches.

### 26056 rentesealkit

- Role : Rentes de dot : registre canonique signe pour la famille rente, acteur direct du volet 261.
- D : renteplankkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec signature locale.

### 26057 rentegatekit

- Role : Rentes de dot : porte d acces avec erreurs explicites et reprise a la barre pour la famille rente, acteur direct du volet 261.
- D : rentesealkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec permissions explicites.

### 26058 rentelogkit

- Role : Rentes de dot : journal avec rotation et lecture rejouable pour la famille rente, acteur direct du volet 261.
- D : rentegatekit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec retention parametree.

### 26059 rentepickkit

- Role : Rentes de dot : echantillonneur selectif pondere pour la famille rente, acteur direct du volet 261.
- D : rentelogkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec poids ajustables.

### 26060 rentefoldkit

- Role : Rentes de dot : pliage de cas identiques avec consommation pour la famille rente, acteur direct du volet 261.
- D : rentepickkit, rasoirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rente gagne un mode differentiel avec prises finies.

## Lot 2606 (Rhumbs de loch) (monolithes 26061 a 26070) —

### 26061 rhumbguardkit

- Role : Rhumbs de loch : sentinelle a seuils avec reprise mesuree pour la famille rhumb, acteur direct du volet 261.
- D : learningkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec escalation encadree.

### 26062 rhumbledgerkit

- Role : Rhumbs de loch : etat des evenements horodate pour la famille rhumb, acteur direct du volet 261.
- D : rhumbguardkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec export nettoye.

### 26063 rhumbdrillkit

- Role : Rhumbs de loch : exercice complet de bout en bout avec rapport pour la famille rhumb, acteur direct du volet 261.
- D : rhumbledgerkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec scenarios tournes.

### 26064 rhumbplankkit

- Role : Rhumbs de loch : cadre de resultats planifies et revus pour la famille rhumb, acteur direct du volet 261.
- D : rhumbdrillkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec jalons coches.

### 26065 rhumbsealkit

- Role : Rhumbs de loch : registre canonique signe pour la famille rhumb, acteur direct du volet 261.
- D : rhumbplankkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec signature locale.

### 26066 rhumbgatekit

- Role : Rhumbs de loch : porte d acces avec erreurs explicites et reprise a la barre pour la famille rhumb, acteur direct du volet 261.
- D : rhumbsealkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec permissions explicites.

### 26067 rhumblogkit

- Role : Rhumbs de loch : journal avec rotation et lecture rejouable pour la famille rhumb, acteur direct du volet 261.
- D : rhumbgatekit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec retention parametree.

### 26068 rhumbpickkit

- Role : Rhumbs de loch : echantillonneur selectif pondere pour la famille rhumb, acteur direct du volet 261.
- D : rhumblogkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec poids ajustables.

### 26069 rhumbfoldkit

- Role : Rhumbs de loch : pliage de cas identiques avec consommation pour la famille rhumb, acteur direct du volet 261.
- D : rhumbpickkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec prises finies.

### 26070 rhumbmarkkit

- Role : Rhumbs de loch : marqueur et recherche rapide par empreinte pour la famille rhumb, acteur direct du volet 261.
- D : rhumbfoldkit, roseemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rhumb gagne un mode differentiel avec empreintes stables.

## Lot 2607 (Rideaux de loge) (monolithes 26071 a 26080) —

### 26071 rideauledgerkit

- Role : Rideaux de loge : etat des evenements horodate pour la famille rideau, acteur direct du volet 261.
- D : learningkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec export nettoye.

### 26072 rideaudrillkit

- Role : Rideaux de loge : exercice complet de bout en bout avec rapport pour la famille rideau, acteur direct du volet 261.
- D : rideauledgerkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec scenarios tournes.

### 26073 rideauplankkit

- Role : Rideaux de loge : cadre de resultats planifies et revus pour la famille rideau, acteur direct du volet 261.
- D : rideaudrillkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec jalons coches.

### 26074 rideausealkit

- Role : Rideaux de loge : registre canonique signe pour la famille rideau, acteur direct du volet 261.
- D : rideauplankkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec signature locale.

### 26075 rideaugatekit

- Role : Rideaux de loge : porte d acces avec erreurs explicites et reprise a la barre pour la famille rideau, acteur direct du volet 261.
- D : rideausealkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec permissions explicites.

### 26076 rideaulogkit

- Role : Rideaux de loge : journal avec rotation et lecture rejouable pour la famille rideau, acteur direct du volet 261.
- D : rideaugatekit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec retention parametree.

### 26077 rideaupickkit

- Role : Rideaux de loge : echantillonneur selectif pondere pour la famille rideau, acteur direct du volet 261.
- D : rideaulogkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec poids ajustables.

### 26078 rideaufoldkit

- Role : Rideaux de loge : pliage de cas identiques avec consommation pour la famille rideau, acteur direct du volet 261.
- D : rideaupickkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec prises finies.

### 26079 rideaumarkkit

- Role : Rideaux de loge : marqueur et recherche rapide par empreinte pour la famille rideau, acteur direct du volet 261.
- D : rideaufoldkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec empreintes stables.

### 26080 rideauguardkit

- Role : Rideaux de loge : sentinelle a seuils avec reprise mesuree pour la famille rideau, acteur direct du volet 261.
- D : rideaumarkkit, ravinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rideau gagne un mode differentiel avec escalation encadree.

## Lot 2608 (Rinceaux de chapiteau) (monolithes 26081 a 26090) —

### 26081 rinceaudrillkit

- Role : Rinceaux de chapiteau : exercice complet de bout en bout avec rapport pour la famille rinceau, acteur direct du volet 261.
- D : learningkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec scenarios tournes.

### 26082 rinceauplankkit

- Role : Rinceaux de chapiteau : cadre de resultats planifies et revus pour la famille rinceau, acteur direct du volet 261.
- D : rinceaudrillkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec jalons coches.

### 26083 rinceausealkit

- Role : Rinceaux de chapiteau : registre canonique signe pour la famille rinceau, acteur direct du volet 261.
- D : rinceauplankkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec signature locale.

### 26084 rinceaugatekit

- Role : Rinceaux de chapiteau : porte d acces avec erreurs explicites et reprise a la barre pour la famille rinceau, acteur direct du volet 261.
- D : rinceausealkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec permissions explicites.

### 26085 rinceaulogkit

- Role : Rinceaux de chapiteau : journal avec rotation et lecture rejouable pour la famille rinceau, acteur direct du volet 261.
- D : rinceaugatekit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec retention parametree.

### 26086 rinceaupickkit

- Role : Rinceaux de chapiteau : echantillonneur selectif pondere pour la famille rinceau, acteur direct du volet 261.
- D : rinceaulogkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec poids ajustables.

### 26087 rinceaufoldkit

- Role : Rinceaux de chapiteau : pliage de cas identiques avec consommation pour la famille rinceau, acteur direct du volet 261.
- D : rinceaupickkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec prises finies.

### 26088 rinceaumarkkit

- Role : Rinceaux de chapiteau : marqueur et recherche rapide par empreinte pour la famille rinceau, acteur direct du volet 261.
- D : rinceaufoldkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec empreintes stables.

### 26089 rinceauguardkit

- Role : Rinceaux de chapiteau : sentinelle a seuils avec reprise mesuree pour la famille rinceau, acteur direct du volet 261.
- D : rinceaumarkkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec escalation encadree.

### 26090 rinceauledgerkit

- Role : Rinceaux de chapiteau : etat des evenements horodate pour la famille rinceau, acteur direct du volet 261.
- D : rinceauguardkit, rayonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille rinceau gagne un mode differentiel avec export nettoye.

## Lot 2609 (Viandes de boucherie) (monolithes 26091 a 26100) —

### 26091 viandeplankkit

- Role : Viandes de boucherie : cadre de resultats planifies et revus pour la famille viande, acteur direct du volet 261.
- D : learningkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec jalons coches.

### 26092 viandesealkit

- Role : Viandes de boucherie : registre canonique signe pour la famille viande, acteur direct du volet 261.
- D : viandeplankkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec signature locale.

### 26093 viandegatekit

- Role : Viandes de boucherie : porte d acces avec erreurs explicites et reprise a la barre pour la famille viande, acteur direct du volet 261.
- D : viandesealkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec permissions explicites.

### 26094 viandelogkit

- Role : Viandes de boucherie : journal avec rotation et lecture rejouable pour la famille viande, acteur direct du volet 261.
- D : viandegatekit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec retention parametree.

### 26095 viandepickkit

- Role : Viandes de boucherie : echantillonneur selectif pondere pour la famille viande, acteur direct du volet 261.
- D : viandelogkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec poids ajustables.

### 26096 viandefoldkit

- Role : Viandes de boucherie : pliage de cas identiques avec consommation pour la famille viande, acteur direct du volet 261.
- D : viandepickkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec prises finies.

### 26097 viandemarkkit

- Role : Viandes de boucherie : marqueur et recherche rapide par empreinte pour la famille viande, acteur direct du volet 261.
- D : viandefoldkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec empreintes stables.

### 26098 viandeguardkit

- Role : Viandes de boucherie : sentinelle a seuils avec reprise mesuree pour la famille viande, acteur direct du volet 261.
- D : viandemarkkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec escalation encadree.

### 26099 viandeledgerkit

- Role : Viandes de boucherie : etat des evenements horodate pour la famille viande, acteur direct du volet 261.
- D : viandeguardkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec export nettoye.

### 26100 viandedrillkit

- Role : Viandes de boucherie : exercice complet de bout en bout avec rapport pour la famille viande, acteur direct du volet 261.
- D : viandeledgerkit, recifdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille viande gagne un mode differentiel avec scenarios tournes.  
Fin du volet 261 (26001 a 26100).