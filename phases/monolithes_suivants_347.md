# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 347 (34601 a 34700)

Volet 347 : 100 monolithes numerotes de 34601 a 34700, dependances et noms verifies mecaniquement contre les volets 1 a 346 (volets 1 a 346), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 346, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 34700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 346 issus des canvases livres, ranges de 3460 a 3470 avec rappel des volets 1 a 346 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

exome|Exomes de rive de delta  
exospace|Exospaces de silo de ferme  
expie|Expies de tour de guet  
extreme|Extremes de usine de verre  
extrait|Extraits de vallee de source  
exut|Exuts de wharf de peche  
exuvie|Exuvies de xystes de villa  
fabaceae|Fabaceaes de yard de gare  
fabrique|Fabriques de zocalo de plaza  
facette|Facettes de annexe de mairie  

## Lot 3460 (Exomes de rive de delta) (monolithes 34601 a 34610) —

### 34601 exomesealkit

- Role : Exomes de rive de delta : registre canonique signe pour la famille exome, acteur direct du volet 347.
- D : learningkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec signature locale.

### 34602 exomegatekit

- Role : Exomes de rive de delta : porte d acces avec erreurs explicites et reprise a la barre pour la famille exome, acteur direct du volet 347.
- D : exomesealkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec permissions explicites.

### 34603 exomelogkit

- Role : Exomes de rive de delta : journal avec rotation et lecture rejouable pour la famille exome, acteur direct du volet 347.
- D : exomegatekit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec retention parametree.

### 34604 exomepickkit

- Role : Exomes de rive de delta : echantillonneur selectif pondere pour la famille exome, acteur direct du volet 347.
- D : exomelogkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec poids ajustables.

### 34605 exomefoldkit

- Role : Exomes de rive de delta : pliage de cas identiques avec consommation pour la famille exome, acteur direct du volet 347.
- D : exomepickkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec prises finies.

### 34606 exomemarkkit

- Role : Exomes de rive de delta : marqueur et recherche rapide par empreinte pour la famille exome, acteur direct du volet 347.
- D : exomefoldkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec empreintes stables.

### 34607 exomeguardkit

- Role : Exomes de rive de delta : sentinelle a seuils avec reprise mesuree pour la famille exome, acteur direct du volet 347.
- D : exomemarkkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec escalation encadree.

### 34608 exomeledgerkit

- Role : Exomes de rive de delta : etat des evenements horodate pour la famille exome, acteur direct du volet 347.
- D : exomeguardkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec export nettoye.

### 34609 exomedrillkit

- Role : Exomes de rive de delta : exercice complet de bout en bout avec rapport pour la famille exome, acteur direct du volet 347.
- D : exomeledgerkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec scenarios tournes.

### 34610 exomeplankkit

- Role : Exomes de rive de delta : cadre de resultats planifies et revus pour la famille exome, acteur direct du volet 347.
- D : exomedrillkit, euphraiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exome gagne un mode differentiel avec jalons coches.

## Lot 3461 (Exospaces de silo de ferme) (monolithes 34611 a 34620) —

### 34611 exospacegatekit

- Role : Exospaces de silo de ferme : porte d acces avec erreurs explicites et reprise a la barre pour la famille exospace, acteur direct du volet 347.
- D : learningkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec permissions explicites.

### 34612 exospacelogkit

- Role : Exospaces de silo de ferme : journal avec rotation et lecture rejouable pour la famille exospace, acteur direct du volet 347.
- D : exospacegatekit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec retention parametree.

### 34613 exospacepickkit

- Role : Exospaces de silo de ferme : echantillonneur selectif pondere pour la famille exospace, acteur direct du volet 347.
- D : exospacelogkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec poids ajustables.

### 34614 exospacefoldkit

- Role : Exospaces de silo de ferme : pliage de cas identiques avec consommation pour la famille exospace, acteur direct du volet 347.
- D : exospacepickkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec prises finies.

### 34615 exospacemarkkit

- Role : Exospaces de silo de ferme : marqueur et recherche rapide par empreinte pour la famille exospace, acteur direct du volet 347.
- D : exospacefoldkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec empreintes stables.

### 34616 exospaceguardkit

- Role : Exospaces de silo de ferme : sentinelle a seuils avec reprise mesuree pour la famille exospace, acteur direct du volet 347.
- D : exospacemarkkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec escalation encadree.

### 34617 exospaceledgerkit

- Role : Exospaces de silo de ferme : etat des evenements horodate pour la famille exospace, acteur direct du volet 347.
- D : exospaceguardkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec export nettoye.

### 34618 exospacedrillkit

- Role : Exospaces de silo de ferme : exercice complet de bout en bout avec rapport pour la famille exospace, acteur direct du volet 347.
- D : exospaceledgerkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec scenarios tournes.

### 34619 exospaceplankkit

- Role : Exospaces de silo de ferme : cadre de resultats planifies et revus pour la famille exospace, acteur direct du volet 347.
- D : exospacedrillkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec jalons coches.

### 34620 exospacesealkit

- Role : Exospaces de silo de ferme : registre canonique signe pour la famille exospace, acteur direct du volet 347.
- D : exospaceplankkit, eurosealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exospace gagne un mode differentiel avec signature locale.

## Lot 3462 (Expies de tour de guet) (monolithes 34621 a 34630) —

### 34621 expielogkit

- Role : Expies de tour de guet : journal avec rotation et lecture rejouable pour la famille expie, acteur direct du volet 347.
- D : learningkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec retention parametree.

### 34622 expiepickkit

- Role : Expies de tour de guet : echantillonneur selectif pondere pour la famille expie, acteur direct du volet 347.
- D : expielogkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec poids ajustables.

### 34623 expiefoldkit

- Role : Expies de tour de guet : pliage de cas identiques avec consommation pour la famille expie, acteur direct du volet 347.
- D : expiepickkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec prises finies.

### 34624 expiemarkkit

- Role : Expies de tour de guet : marqueur et recherche rapide par empreinte pour la famille expie, acteur direct du volet 347.
- D : expiefoldkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec empreintes stables.

### 34625 expieguardkit

- Role : Expies de tour de guet : sentinelle a seuils avec reprise mesuree pour la famille expie, acteur direct du volet 347.
- D : expiemarkkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec escalation encadree.

### 34626 expieledgerkit

- Role : Expies de tour de guet : etat des evenements horodate pour la famille expie, acteur direct du volet 347.
- D : expieguardkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec export nettoye.

### 34627 expiedrillkit

- Role : Expies de tour de guet : exercice complet de bout en bout avec rapport pour la famille expie, acteur direct du volet 347.
- D : expieledgerkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec scenarios tournes.

### 34628 expieplankkit

- Role : Expies de tour de guet : cadre de resultats planifies et revus pour la famille expie, acteur direct du volet 347.
- D : expiedrillkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec jalons coches.

### 34629 expiesealkit

- Role : Expies de tour de guet : registre canonique signe pour la famille expie, acteur direct du volet 347.
- D : expieplankkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec signature locale.

### 34630 expiegatekit

- Role : Expies de tour de guet : porte d acces avec erreurs explicites et reprise a la barre pour la famille expie, acteur direct du volet 347.
- D : expiesealkit, euryalegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille expie gagne un mode differentiel avec permissions explicites.

## Lot 3463 (Extremes de usine de verre) (monolithes 34631 a 34640) —

### 34631 extremepickkit

- Role : Extremes de usine de verre : echantillonneur selectif pondere pour la famille extreme, acteur direct du volet 347.
- D : learningkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec poids ajustables.

### 34632 extremefoldkit

- Role : Extremes de usine de verre : pliage de cas identiques avec consommation pour la famille extreme, acteur direct du volet 347.
- D : extremepickkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec prises finies.

### 34633 extrememarkkit

- Role : Extremes de usine de verre : marqueur et recherche rapide par empreinte pour la famille extreme, acteur direct du volet 347.
- D : extremefoldkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec empreintes stables.

### 34634 extremeguardkit

- Role : Extremes de usine de verre : sentinelle a seuils avec reprise mesuree pour la famille extreme, acteur direct du volet 347.
- D : extrememarkkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec escalation encadree.

### 34635 extremeledgerkit

- Role : Extremes de usine de verre : etat des evenements horodate pour la famille extreme, acteur direct du volet 347.
- D : extremeguardkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec export nettoye.

### 34636 extremedrillkit

- Role : Extremes de usine de verre : exercice complet de bout en bout avec rapport pour la famille extreme, acteur direct du volet 347.
- D : extremeledgerkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec scenarios tournes.

### 34637 extremeplankkit

- Role : Extremes de usine de verre : cadre de resultats planifies et revus pour la famille extreme, acteur direct du volet 347.
- D : extremedrillkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec jalons coches.

### 34638 extremesealkit

- Role : Extremes de usine de verre : registre canonique signe pour la famille extreme, acteur direct du volet 347.
- D : extremeplankkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec signature locale.

### 34639 extremegatekit

- Role : Extremes de usine de verre : porte d acces avec erreurs explicites et reprise a la barre pour la famille extreme, acteur direct du volet 347.
- D : extremesealkit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec permissions explicites.

### 34640 extremelogkit

- Role : Extremes de usine de verre : journal avec rotation et lecture rejouable pour la famille extreme, acteur direct du volet 347.
- D : extremegatekit, eutepelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extreme gagne un mode differentiel avec retention parametree.

## Lot 3464 (Extraits de vallee de source) (monolithes 34641 a 34650) —

### 34641 extraitfoldkit

- Role : Extraits de vallee de source : pliage de cas identiques avec consommation pour la famille extrait, acteur direct du volet 347.
- D : learningkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec prises finies.

### 34642 extraitmarkkit

- Role : Extraits de vallee de source : marqueur et recherche rapide par empreinte pour la famille extrait, acteur direct du volet 347.
- D : extraitfoldkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec empreintes stables.

### 34643 extraitguardkit

- Role : Extraits de vallee de source : sentinelle a seuils avec reprise mesuree pour la famille extrait, acteur direct du volet 347.
- D : extraitmarkkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec escalation encadree.

### 34644 extraitledgerkit

- Role : Extraits de vallee de source : etat des evenements horodate pour la famille extrait, acteur direct du volet 347.
- D : extraitguardkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec export nettoye.

### 34645 extraitdrillkit

- Role : Extraits de vallee de source : exercice complet de bout en bout avec rapport pour la famille extrait, acteur direct du volet 347.
- D : extraitledgerkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec scenarios tournes.

### 34646 extraitplankkit

- Role : Extraits de vallee de source : cadre de resultats planifies et revus pour la famille extrait, acteur direct du volet 347.
- D : extraitdrillkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec jalons coches.

### 34647 extraitsealkit

- Role : Extraits de vallee de source : registre canonique signe pour la famille extrait, acteur direct du volet 347.
- D : extraitplankkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec signature locale.

### 34648 extraitgatekit

- Role : Extraits de vallee de source : porte d acces avec erreurs explicites et reprise a la barre pour la famille extrait, acteur direct du volet 347.
- D : extraitsealkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec permissions explicites.

### 34649 extraitlogkit

- Role : Extraits de vallee de source : journal avec rotation et lecture rejouable pour la famille extrait, acteur direct du volet 347.
- D : extraitgatekit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec retention parametree.

### 34650 extraitpickkit

- Role : Extraits de vallee de source : echantillonneur selectif pondere pour la famille extrait, acteur direct du volet 347.
- D : extraitlogkit, evasepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille extrait gagne un mode differentiel avec poids ajustables.

## Lot 3465 (Exuts de wharf de peche) (monolithes 34651 a 34660) —

### 34651 exutmarkkit

- Role : Exuts de wharf de peche : marqueur et recherche rapide par empreinte pour la famille exut, acteur direct du volet 347.
- D : learningkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec empreintes stables.

### 34652 exutguardkit

- Role : Exuts de wharf de peche : sentinelle a seuils avec reprise mesuree pour la famille exut, acteur direct du volet 347.
- D : exutmarkkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec escalation encadree.

### 34653 exutledgerkit

- Role : Exuts de wharf de peche : etat des evenements horodate pour la famille exut, acteur direct du volet 347.
- D : exutguardkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec export nettoye.

### 34654 exutdrillkit

- Role : Exuts de wharf de peche : exercice complet de bout en bout avec rapport pour la famille exut, acteur direct du volet 347.
- D : exutledgerkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec scenarios tournes.

### 34655 exutplankkit

- Role : Exuts de wharf de peche : cadre de resultats planifies et revus pour la famille exut, acteur direct du volet 347.
- D : exutdrillkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec jalons coches.

### 34656 exutsealkit

- Role : Exuts de wharf de peche : registre canonique signe pour la famille exut, acteur direct du volet 347.
- D : exutplankkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec signature locale.

### 34657 exutgatekit

- Role : Exuts de wharf de peche : porte d acces avec erreurs explicites et reprise a la barre pour la famille exut, acteur direct du volet 347.
- D : exutsealkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec permissions explicites.

### 34658 exutlogkit

- Role : Exuts de wharf de peche : journal avec rotation et lecture rejouable pour la famille exut, acteur direct du volet 347.
- D : exutgatekit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec retention parametree.

### 34659 exutpickkit

- Role : Exuts de wharf de peche : echantillonneur selectif pondere pour la famille exut, acteur direct du volet 347.
- D : exutlogkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec poids ajustables.

### 34660 exutfoldkit

- Role : Exuts de wharf de peche : pliage de cas identiques avec consommation pour la famille exut, acteur direct du volet 347.
- D : exutpickkit, evenementfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exut gagne un mode differentiel avec prises finies.

## Lot 3466 (Exuvies de xystes de villa) (monolithes 34661 a 34670) —

### 34661 exuvieguardkit

- Role : Exuvies de xystes de villa : sentinelle a seuils avec reprise mesuree pour la famille exuvie, acteur direct du volet 347.
- D : learningkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec escalation encadree.

### 34662 exuvieledgerkit

- Role : Exuvies de xystes de villa : etat des evenements horodate pour la famille exuvie, acteur direct du volet 347.
- D : exuvieguardkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec export nettoye.

### 34663 exuviedrillkit

- Role : Exuvies de xystes de villa : exercice complet de bout en bout avec rapport pour la famille exuvie, acteur direct du volet 347.
- D : exuvieledgerkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec scenarios tournes.

### 34664 exuvieplankkit

- Role : Exuvies de xystes de villa : cadre de resultats planifies et revus pour la famille exuvie, acteur direct du volet 347.
- D : exuviedrillkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec jalons coches.

### 34665 exuviesealkit

- Role : Exuvies de xystes de villa : registre canonique signe pour la famille exuvie, acteur direct du volet 347.
- D : exuvieplankkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec signature locale.

### 34666 exuviegatekit

- Role : Exuvies de xystes de villa : porte d acces avec erreurs explicites et reprise a la barre pour la famille exuvie, acteur direct du volet 347.
- D : exuviesealkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec permissions explicites.

### 34667 exuvielogkit

- Role : Exuvies de xystes de villa : journal avec rotation et lecture rejouable pour la famille exuvie, acteur direct du volet 347.
- D : exuviegatekit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec retention parametree.

### 34668 exuviepickkit

- Role : Exuvies de xystes de villa : echantillonneur selectif pondere pour la famille exuvie, acteur direct du volet 347.
- D : exuvielogkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec poids ajustables.

### 34669 exuviefoldkit

- Role : Exuvies de xystes de villa : pliage de cas identiques avec consommation pour la famille exuvie, acteur direct du volet 347.
- D : exuviepickkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec prises finies.

### 34670 exuviemarkkit

- Role : Exuvies de xystes de villa : marqueur et recherche rapide par empreinte pour la famille exuvie, acteur direct du volet 347.
- D : exuviefoldkit, eviermarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille exuvie gagne un mode differentiel avec empreintes stables.

## Lot 3467 (Fabaceaes de yard de gare) (monolithes 34671 a 34680) —

### 34671 fabaceaeledgerkit

- Role : Fabaceaes de yard de gare : etat des evenements horodate pour la famille fabaceae, acteur direct du volet 347.
- D : learningkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec export nettoye.

### 34672 fabaceaedrillkit

- Role : Fabaceaes de yard de gare : exercice complet de bout en bout avec rapport pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaeledgerkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec scenarios tournes.

### 34673 fabaceaeplankkit

- Role : Fabaceaes de yard de gare : cadre de resultats planifies et revus pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaedrillkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec jalons coches.

### 34674 fabaceaesealkit

- Role : Fabaceaes de yard de gare : registre canonique signe pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaeplankkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec signature locale.

### 34675 fabaceaegatekit

- Role : Fabaceaes de yard de gare : porte d acces avec erreurs explicites et reprise a la barre pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaesealkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec permissions explicites.

### 34676 fabaceaelogkit

- Role : Fabaceaes de yard de gare : journal avec rotation et lecture rejouable pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaegatekit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec retention parametree.

### 34677 fabaceaepickkit

- Role : Fabaceaes de yard de gare : echantillonneur selectif pondere pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaelogkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec poids ajustables.

### 34678 fabaceaefoldkit

- Role : Fabaceaes de yard de gare : pliage de cas identiques avec consommation pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaepickkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec prises finies.

### 34679 fabaceaemarkkit

- Role : Fabaceaes de yard de gare : marqueur et recherche rapide par empreinte pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaefoldkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec empreintes stables.

### 34680 fabaceaeguardkit

- Role : Fabaceaes de yard de gare : sentinelle a seuils avec reprise mesuree pour la famille fabaceae, acteur direct du volet 347.
- D : fabaceaemarkkit, evocationguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabaceae gagne un mode differentiel avec escalation encadree.

## Lot 3468 (Fabriques de zocalo de plaza) (monolithes 34681 a 34690) —

### 34681 fabriquedrillkit

- Role : Fabriques de zocalo de plaza : exercice complet de bout en bout avec rapport pour la famille fabrique, acteur direct du volet 347.
- D : learningkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec scenarios tournes.

### 34682 fabriqueplankkit

- Role : Fabriques de zocalo de plaza : cadre de resultats planifies et revus pour la famille fabrique, acteur direct du volet 347.
- D : fabriquedrillkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec jalons coches.

### 34683 fabriquesealkit

- Role : Fabriques de zocalo de plaza : registre canonique signe pour la famille fabrique, acteur direct du volet 347.
- D : fabriqueplankkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec signature locale.

### 34684 fabriquegatekit

- Role : Fabriques de zocalo de plaza : porte d acces avec erreurs explicites et reprise a la barre pour la famille fabrique, acteur direct du volet 347.
- D : fabriquesealkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec permissions explicites.

### 34685 fabriquelogkit

- Role : Fabriques de zocalo de plaza : journal avec rotation et lecture rejouable pour la famille fabrique, acteur direct du volet 347.
- D : fabriquegatekit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec retention parametree.

### 34686 fabriquepickkit

- Role : Fabriques de zocalo de plaza : echantillonneur selectif pondere pour la famille fabrique, acteur direct du volet 347.
- D : fabriquelogkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec poids ajustables.

### 34687 fabriquefoldkit

- Role : Fabriques de zocalo de plaza : pliage de cas identiques avec consommation pour la famille fabrique, acteur direct du volet 347.
- D : fabriquepickkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec prises finies.

### 34688 fabriquemarkkit

- Role : Fabriques de zocalo de plaza : marqueur et recherche rapide par empreinte pour la famille fabrique, acteur direct du volet 347.
- D : fabriquefoldkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec empreintes stables.

### 34689 fabriqueguardkit

- Role : Fabriques de zocalo de plaza : sentinelle a seuils avec reprise mesuree pour la famille fabrique, acteur direct du volet 347.
- D : fabriquemarkkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec escalation encadree.

### 34690 fabriqueledgerkit

- Role : Fabriques de zocalo de plaza : etat des evenements horodate pour la famille fabrique, acteur direct du volet 347.
- D : fabriqueguardkit, exergueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fabrique gagne un mode differentiel avec export nettoye.

## Lot 3469 (Facettes de annexe de mairie) (monolithes 34691 a 34700) —

### 34691 facetteplankkit

- Role : Facettes de annexe de mairie : cadre de resultats planifies et revus pour la famille facette, acteur direct du volet 347.
- D : learningkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec jalons coches.

### 34692 facettesealkit

- Role : Facettes de annexe de mairie : registre canonique signe pour la famille facette, acteur direct du volet 347.
- D : facetteplankkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec signature locale.

### 34693 facettegatekit

- Role : Facettes de annexe de mairie : porte d acces avec erreurs explicites et reprise a la barre pour la famille facette, acteur direct du volet 347.
- D : facettesealkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec permissions explicites.

### 34694 facettelogkit

- Role : Facettes de annexe de mairie : journal avec rotation et lecture rejouable pour la famille facette, acteur direct du volet 347.
- D : facettegatekit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec retention parametree.

### 34695 facettepickkit

- Role : Facettes de annexe de mairie : echantillonneur selectif pondere pour la famille facette, acteur direct du volet 347.
- D : facettelogkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec poids ajustables.

### 34696 facettefoldkit

- Role : Facettes de annexe de mairie : pliage de cas identiques avec consommation pour la famille facette, acteur direct du volet 347.
- D : facettepickkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec prises finies.

### 34697 facettemarkkit

- Role : Facettes de annexe de mairie : marqueur et recherche rapide par empreinte pour la famille facette, acteur direct du volet 347.
- D : facettefoldkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec empreintes stables.

### 34698 facetteguardkit

- Role : Facettes de annexe de mairie : sentinelle a seuils avec reprise mesuree pour la famille facette, acteur direct du volet 347.
- D : facettemarkkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec escalation encadree.

### 34699 facetteledgerkit

- Role : Facettes de annexe de mairie : etat des evenements horodate pour la famille facette, acteur direct du volet 347.
- D : facetteguardkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, extrait, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec export nettoye.

### 34700 facettedrillkit

- Role : Facettes de annexe de mairie : exercice complet de bout en bout avec rapport pour la famille facette, acteur direct du volet 347.
- D : facetteledgerkit, exodedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, extrait, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille facette gagne un mode differentiel avec scenarios tournes.  
Fin du volet 347 (34601 a 34700).
