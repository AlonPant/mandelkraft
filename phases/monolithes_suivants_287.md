# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 287 (28601 a 28700)

Volet 287 : 100 monolithes numerotes de 28601 a 28700, dependances et noms verifies mecaniquement contre les volets 1 a 286 (volets 1 a 286), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 286, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 28700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 286 issus des canvases livres, ranges de 2860 a 2870 avec rappel des volets 1 a 286 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

icone|Icones de iconostase  
igloo|Igloos de banquise  
igname|Ignames de butte  
ile|Iles de archipel  
imagier|Imagiers de colportage  
immeuble|Immeubles de rapport  
invar|Invars de regle  
iode|Iodes de teinture  
isard|Isards de crete  
ivresse|Ivresses de vendange

## Lot 2860 (Icones de iconostase) (monolithes 28601 a 28610) —

### 28601 iconesealkit

- Role : Icones de iconostase : registre canonique signe pour la famille icone, acteur direct du volet 287.
- D : learningkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec signature locale.

### 28602 iconegatekit

- Role : Icones de iconostase : porte d acces avec erreurs explicites et reprise a la barre pour la famille icone, acteur direct du volet 287.
- D : iconesealkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec permissions explicites.

### 28603 iconelogkit

- Role : Icones de iconostase : journal avec rotation et lecture rejouable pour la famille icone, acteur direct du volet 287.
- D : iconegatekit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec retention parametree.

### 28604 iconepickkit

- Role : Icones de iconostase : echantillonneur selectif pondere pour la famille icone, acteur direct du volet 287.
- D : iconelogkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec poids ajustables.

### 28605 iconefoldkit

- Role : Icones de iconostase : pliage de cas identiques avec consommation pour la famille icone, acteur direct du volet 287.
- D : iconepickkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec prises finies.

### 28606 iconemarkkit

- Role : Icones de iconostase : marqueur et recherche rapide par empreinte pour la famille icone, acteur direct du volet 287.
- D : iconefoldkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec empreintes stables.

### 28607 iconeguardkit

- Role : Icones de iconostase : sentinelle a seuils avec reprise mesuree pour la famille icone, acteur direct du volet 287.
- D : iconemarkkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec escalation encadree.

### 28608 iconeledgerkit

- Role : Icones de iconostase : etat des evenements horodate pour la famille icone, acteur direct du volet 287.
- D : iconeguardkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec export nettoye.

### 28609 iconedrillkit

- Role : Icones de iconostase : exercice complet de bout en bout avec rapport pour la famille icone, acteur direct du volet 287.
- D : iconeledgerkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec scenarios tournes.

### 28610 iconeplankkit

- Role : Icones de iconostase : cadre de resultats planifies et revus pour la famille icone, acteur direct du volet 287.
- D : iconedrillkit, hameconplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille icone gagne un mode differentiel avec jalons coches.

## Lot 2861 (Igloos de banquise) (monolithes 28611 a 28620) —

### 28611 igloogatekit

- Role : Igloos de banquise : porte d acces avec erreurs explicites et reprise a la barre pour la famille igloo, acteur direct du volet 287.
- D : learningkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec permissions explicites.

### 28612 igloologkit

- Role : Igloos de banquise : journal avec rotation et lecture rejouable pour la famille igloo, acteur direct du volet 287.
- D : igloogatekit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec retention parametree.

### 28613 igloopickkit

- Role : Igloos de banquise : echantillonneur selectif pondere pour la famille igloo, acteur direct du volet 287.
- D : igloologkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec poids ajustables.

### 28614 igloofoldkit

- Role : Igloos de banquise : pliage de cas identiques avec consommation pour la famille igloo, acteur direct du volet 287.
- D : igloopickkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec prises finies.

### 28615 igloomarkkit

- Role : Igloos de banquise : marqueur et recherche rapide par empreinte pour la famille igloo, acteur direct du volet 287.
- D : igloofoldkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec empreintes stables.

### 28616 iglooguardkit

- Role : Igloos de banquise : sentinelle a seuils avec reprise mesuree pour la famille igloo, acteur direct du volet 287.
- D : igloomarkkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec escalation encadree.

### 28617 iglooledgerkit

- Role : Igloos de banquise : etat des evenements horodate pour la famille igloo, acteur direct du volet 287.
- D : iglooguardkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec export nettoye.

### 28618 igloodrillkit

- Role : Igloos de banquise : exercice complet de bout en bout avec rapport pour la famille igloo, acteur direct du volet 287.
- D : iglooledgerkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec scenarios tournes.

### 28619 iglooplankkit

- Role : Igloos de banquise : cadre de resultats planifies et revus pour la famille igloo, acteur direct du volet 287.
- D : igloodrillkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec jalons coches.

### 28620 igloosealkit

- Role : Igloos de banquise : registre canonique signe pour la famille igloo, acteur direct du volet 287.
- D : iglooplankkit, haranguesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igloo gagne un mode differentiel avec signature locale.

## Lot 2862 (Ignames de butte) (monolithes 28621 a 28630) —

### 28621 ignamelogkit

- Role : Ignames de butte : journal avec rotation et lecture rejouable pour la famille igname, acteur direct du volet 287.
- D : learningkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec retention parametree.

### 28622 ignamepickkit

- Role : Ignames de butte : echantillonneur selectif pondere pour la famille igname, acteur direct du volet 287.
- D : ignamelogkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec poids ajustables.

### 28623 ignamefoldkit

- Role : Ignames de butte : pliage de cas identiques avec consommation pour la famille igname, acteur direct du volet 287.
- D : ignamepickkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec prises finies.

### 28624 ignamemarkkit

- Role : Ignames de butte : marqueur et recherche rapide par empreinte pour la famille igname, acteur direct du volet 287.
- D : ignamefoldkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec empreintes stables.

### 28625 ignameguardkit

- Role : Ignames de butte : sentinelle a seuils avec reprise mesuree pour la famille igname, acteur direct du volet 287.
- D : ignamemarkkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec escalation encadree.

### 28626 ignameledgerkit

- Role : Ignames de butte : etat des evenements horodate pour la famille igname, acteur direct du volet 287.
- D : ignameguardkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec export nettoye.

### 28627 ignamedrillkit

- Role : Ignames de butte : exercice complet de bout en bout avec rapport pour la famille igname, acteur direct du volet 287.
- D : ignameledgerkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec scenarios tournes.

### 28628 ignameplankkit

- Role : Ignames de butte : cadre de resultats planifies et revus pour la famille igname, acteur direct du volet 287.
- D : ignamedrillkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec jalons coches.

### 28629 ignamesealkit

- Role : Ignames de butte : registre canonique signe pour la famille igname, acteur direct du volet 287.
- D : ignameplankkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec signature locale.

### 28630 ignamegatekit

- Role : Ignames de butte : porte d acces avec erreurs explicites et reprise a la barre pour la famille igname, acteur direct du volet 287.
- D : ignamesealkit, haricotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille igname gagne un mode differentiel avec permissions explicites.

## Lot 2863 (Iles de archipel) (monolithes 28631 a 28640) —

### 28631 ilepickkit

- Role : Iles de archipel : echantillonneur selectif pondere pour la famille ile, acteur direct du volet 287.
- D : learningkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec poids ajustables.

### 28632 ilefoldkit

- Role : Iles de archipel : pliage de cas identiques avec consommation pour la famille ile, acteur direct du volet 287.
- D : ilepickkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec prises finies.

### 28633 ilemarkkit

- Role : Iles de archipel : marqueur et recherche rapide par empreinte pour la famille ile, acteur direct du volet 287.
- D : ilefoldkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec empreintes stables.

### 28634 ileguardkit

- Role : Iles de archipel : sentinelle a seuils avec reprise mesuree pour la famille ile, acteur direct du volet 287.
- D : ilemarkkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec escalation encadree.

### 28635 ileledgerkit

- Role : Iles de archipel : etat des evenements horodate pour la famille ile, acteur direct du volet 287.
- D : ileguardkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec export nettoye.

### 28636 iledrillkit

- Role : Iles de archipel : exercice complet de bout en bout avec rapport pour la famille ile, acteur direct du volet 287.
- D : ileledgerkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec scenarios tournes.

### 28637 ileplankkit

- Role : Iles de archipel : cadre de resultats planifies et revus pour la famille ile, acteur direct du volet 287.
- D : iledrillkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec jalons coches.

### 28638 ilesealkit

- Role : Iles de archipel : registre canonique signe pour la famille ile, acteur direct du volet 287.
- D : ileplankkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec signature locale.

### 28639 ilegatekit

- Role : Iles de archipel : porte d acces avec erreurs explicites et reprise a la barre pour la famille ile, acteur direct du volet 287.
- D : ilesealkit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec permissions explicites.

### 28640 ilelogkit

- Role : Iles de archipel : journal avec rotation et lecture rejouable pour la famille ile, acteur direct du volet 287.
- D : ilegatekit, hautboislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ile gagne un mode differentiel avec retention parametree.

## Lot 2864 (Imagiers de colportage) (monolithes 28641 a 28650) —

### 28641 imagierfoldkit

- Role : Imagiers de colportage : pliage de cas identiques avec consommation pour la famille imagier, acteur direct du volet 287.
- D : learningkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec prises finies.

### 28642 imagiermarkkit

- Role : Imagiers de colportage : marqueur et recherche rapide par empreinte pour la famille imagier, acteur direct du volet 287.
- D : imagierfoldkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec empreintes stables.

### 28643 imagierguardkit

- Role : Imagiers de colportage : sentinelle a seuils avec reprise mesuree pour la famille imagier, acteur direct du volet 287.
- D : imagiermarkkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec escalation encadree.

### 28644 imagierledgerkit

- Role : Imagiers de colportage : etat des evenements horodate pour la famille imagier, acteur direct du volet 287.
- D : imagierguardkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec export nettoye.

### 28645 imagierdrillkit

- Role : Imagiers de colportage : exercice complet de bout en bout avec rapport pour la famille imagier, acteur direct du volet 287.
- D : imagierledgerkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec scenarios tournes.

### 28646 imagierplankkit

- Role : Imagiers de colportage : cadre de resultats planifies et revus pour la famille imagier, acteur direct du volet 287.
- D : imagierdrillkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec jalons coches.

### 28647 imagiersealkit

- Role : Imagiers de colportage : registre canonique signe pour la famille imagier, acteur direct du volet 287.
- D : imagierplankkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec signature locale.

### 28648 imagiergatekit

- Role : Imagiers de colportage : porte d acces avec erreurs explicites et reprise a la barre pour la famille imagier, acteur direct du volet 287.
- D : imagiersealkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec permissions explicites.

### 28649 imagierlogkit

- Role : Imagiers de colportage : journal avec rotation et lecture rejouable pour la famille imagier, acteur direct du volet 287.
- D : imagiergatekit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec retention parametree.

### 28650 imagierpickkit

- Role : Imagiers de colportage : echantillonneur selectif pondere pour la famille imagier, acteur direct du volet 287.
- D : imagierlogkit, hectarepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille imagier gagne un mode differentiel avec poids ajustables.

## Lot 2865 (Immeubles de rapport) (monolithes 28651 a 28660) —

### 28651 immeublemarkkit

- Role : Immeubles de rapport : marqueur et recherche rapide par empreinte pour la famille immeuble, acteur direct du volet 287.
- D : learningkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec empreintes stables.

### 28652 immeubleguardkit

- Role : Immeubles de rapport : sentinelle a seuils avec reprise mesuree pour la famille immeuble, acteur direct du volet 287.
- D : immeublemarkkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec escalation encadree.

### 28653 immeubleledgerkit

- Role : Immeubles de rapport : etat des evenements horodate pour la famille immeuble, acteur direct du volet 287.
- D : immeubleguardkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec export nettoye.

### 28654 immeubledrillkit

- Role : Immeubles de rapport : exercice complet de bout en bout avec rapport pour la famille immeuble, acteur direct du volet 287.
- D : immeubleledgerkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec scenarios tournes.

### 28655 immeubleplankkit

- Role : Immeubles de rapport : cadre de resultats planifies et revus pour la famille immeuble, acteur direct du volet 287.
- D : immeubledrillkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec jalons coches.

### 28656 immeublesealkit

- Role : Immeubles de rapport : registre canonique signe pour la famille immeuble, acteur direct du volet 287.
- D : immeubleplankkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec signature locale.

### 28657 immeublegatekit

- Role : Immeubles de rapport : porte d acces avec erreurs explicites et reprise a la barre pour la famille immeuble, acteur direct du volet 287.
- D : immeublesealkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec permissions explicites.

### 28658 immeublelogkit

- Role : Immeubles de rapport : journal avec rotation et lecture rejouable pour la famille immeuble, acteur direct du volet 287.
- D : immeublegatekit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec retention parametree.

### 28659 immeublepickkit

- Role : Immeubles de rapport : echantillonneur selectif pondere pour la famille immeuble, acteur direct du volet 287.
- D : immeublelogkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec poids ajustables.

### 28660 immeublefoldkit

- Role : Immeubles de rapport : pliage de cas identiques avec consommation pour la famille immeuble, acteur direct du volet 287.
- D : immeublepickkit, hivernagefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille immeuble gagne un mode differentiel avec prises finies.

## Lot 2866 (Invars de regle) (monolithes 28661 a 28670) —

### 28661 invarguardkit

- Role : Invars de regle : sentinelle a seuils avec reprise mesuree pour la famille invar, acteur direct du volet 287.
- D : learningkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec escalation encadree.

### 28662 invarledgerkit

- Role : Invars de regle : etat des evenements horodate pour la famille invar, acteur direct du volet 287.
- D : invarguardkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec export nettoye.

### 28663 invardrillkit

- Role : Invars de regle : exercice complet de bout en bout avec rapport pour la famille invar, acteur direct du volet 287.
- D : invarledgerkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec scenarios tournes.

### 28664 invarplankkit

- Role : Invars de regle : cadre de resultats planifies et revus pour la famille invar, acteur direct du volet 287.
- D : invardrillkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec jalons coches.

### 28665 invarsealkit

- Role : Invars de regle : registre canonique signe pour la famille invar, acteur direct du volet 287.
- D : invarplankkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec signature locale.

### 28666 invargatekit

- Role : Invars de regle : porte d acces avec erreurs explicites et reprise a la barre pour la famille invar, acteur direct du volet 287.
- D : invarsealkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec permissions explicites.

### 28667 invarlogkit

- Role : Invars de regle : journal avec rotation et lecture rejouable pour la famille invar, acteur direct du volet 287.
- D : invargatekit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec retention parametree.

### 28668 invarpickkit

- Role : Invars de regle : echantillonneur selectif pondere pour la famille invar, acteur direct du volet 287.
- D : invarlogkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec poids ajustables.

### 28669 invarfoldkit

- Role : Invars de regle : pliage de cas identiques avec consommation pour la famille invar, acteur direct du volet 287.
- D : invarpickkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec prises finies.

### 28670 invarmarkkit

- Role : Invars de regle : marqueur et recherche rapide par empreinte pour la famille invar, acteur direct du volet 287.
- D : invarfoldkit, homardmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille invar gagne un mode differentiel avec empreintes stables.

## Lot 2867 (Iodes de teinture) (monolithes 28671 a 28680) —

### 28671 iodeledgerkit

- Role : Iodes de teinture : etat des evenements horodate pour la famille iode, acteur direct du volet 287.
- D : learningkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec export nettoye.

### 28672 iodedrillkit

- Role : Iodes de teinture : exercice complet de bout en bout avec rapport pour la famille iode, acteur direct du volet 287.
- D : iodeledgerkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec scenarios tournes.

### 28673 iodeplankkit

- Role : Iodes de teinture : cadre de resultats planifies et revus pour la famille iode, acteur direct du volet 287.
- D : iodedrillkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec jalons coches.

### 28674 iodesealkit

- Role : Iodes de teinture : registre canonique signe pour la famille iode, acteur direct du volet 287.
- D : iodeplankkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec signature locale.

### 28675 iodegatekit

- Role : Iodes de teinture : porte d acces avec erreurs explicites et reprise a la barre pour la famille iode, acteur direct du volet 287.
- D : iodesealkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec permissions explicites.

### 28676 iodelogkit

- Role : Iodes de teinture : journal avec rotation et lecture rejouable pour la famille iode, acteur direct du volet 287.
- D : iodegatekit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec retention parametree.

### 28677 iodepickkit

- Role : Iodes de teinture : echantillonneur selectif pondere pour la famille iode, acteur direct du volet 287.
- D : iodelogkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec poids ajustables.

### 28678 iodefoldkit

- Role : Iodes de teinture : pliage de cas identiques avec consommation pour la famille iode, acteur direct du volet 287.
- D : iodepickkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec prises finies.

### 28679 iodemarkkit

- Role : Iodes de teinture : marqueur et recherche rapide par empreinte pour la famille iode, acteur direct du volet 287.
- D : iodefoldkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec empreintes stables.

### 28680 iodeguardkit

- Role : Iodes de teinture : sentinelle a seuils avec reprise mesuree pour la famille iode, acteur direct du volet 287.
- D : iodemarkkit, houppelandeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iode gagne un mode differentiel avec escalation encadree.

## Lot 2868 (Isards de crete) (monolithes 28681 a 28690) —

### 28681 isarddrillkit

- Role : Isards de crete : exercice complet de bout en bout avec rapport pour la famille isard, acteur direct du volet 287.
- D : learningkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec scenarios tournes.

### 28682 isardplankkit

- Role : Isards de crete : cadre de resultats planifies et revus pour la famille isard, acteur direct du volet 287.
- D : isarddrillkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec jalons coches.

### 28683 isardsealkit

- Role : Isards de crete : registre canonique signe pour la famille isard, acteur direct du volet 287.
- D : isardplankkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec signature locale.

### 28684 isardgatekit

- Role : Isards de crete : porte d acces avec erreurs explicites et reprise a la barre pour la famille isard, acteur direct du volet 287.
- D : isardsealkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec permissions explicites.

### 28685 isardlogkit

- Role : Isards de crete : journal avec rotation et lecture rejouable pour la famille isard, acteur direct du volet 287.
- D : isardgatekit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec retention parametree.

### 28686 isardpickkit

- Role : Isards de crete : echantillonneur selectif pondere pour la famille isard, acteur direct du volet 287.
- D : isardlogkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec poids ajustables.

### 28687 isardfoldkit

- Role : Isards de crete : pliage de cas identiques avec consommation pour la famille isard, acteur direct du volet 287.
- D : isardpickkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec prises finies.

### 28688 isardmarkkit

- Role : Isards de crete : marqueur et recherche rapide par empreinte pour la famille isard, acteur direct du volet 287.
- D : isardfoldkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec empreintes stables.

### 28689 isardguardkit

- Role : Isards de crete : sentinelle a seuils avec reprise mesuree pour la famille isard, acteur direct du volet 287.
- D : isardmarkkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec escalation encadree.

### 28690 isardledgerkit

- Role : Isards de crete : etat des evenements horodate pour la famille isard, acteur direct du volet 287.
- D : isardguardkit, hutteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille isard gagne un mode differentiel avec export nettoye.

## Lot 2869 (Ivresses de vendange) (monolithes 28691 a 28700) —

### 28691 ivresseplankkit

- Role : Ivresses de vendange : cadre de resultats planifies et revus pour la famille ivresse, acteur direct du volet 287.
- D : learningkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec jalons coches.

### 28692 ivressesealkit

- Role : Ivresses de vendange : registre canonique signe pour la famille ivresse, acteur direct du volet 287.
- D : ivresseplankkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec signature locale.

### 28693 ivressegatekit

- Role : Ivresses de vendange : porte d acces avec erreurs explicites et reprise a la barre pour la famille ivresse, acteur direct du volet 287.
- D : ivressesealkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec permissions explicites.

### 28694 ivresselogkit

- Role : Ivresses de vendange : journal avec rotation et lecture rejouable pour la famille ivresse, acteur direct du volet 287.
- D : ivressegatekit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec retention parametree.

### 28695 ivressepickkit

- Role : Ivresses de vendange : echantillonneur selectif pondere pour la famille ivresse, acteur direct du volet 287.
- D : ivresselogkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec poids ajustables.

### 28696 ivressefoldkit

- Role : Ivresses de vendange : pliage de cas identiques avec consommation pour la famille ivresse, acteur direct du volet 287.
- D : ivressepickkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec prises finies.

### 28697 ivressemarkkit

- Role : Ivresses de vendange : marqueur et recherche rapide par empreinte pour la famille ivresse, acteur direct du volet 287.
- D : ivressefoldkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec empreintes stables.

### 28698 ivresseguardkit

- Role : Ivresses de vendange : sentinelle a seuils avec reprise mesuree pour la famille ivresse, acteur direct du volet 287.
- D : ivressemarkkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec escalation encadree.

### 28699 ivresseledgerkit

- Role : Ivresses de vendange : etat des evenements horodate pour la famille ivresse, acteur direct du volet 287.
- D : ivresseguardkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, imagier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec export nettoye.

### 28700 ivressedrillkit

- Role : Ivresses de vendange : exercice complet de bout en bout avec rapport pour la famille ivresse, acteur direct du volet 287.
- D : ivresseledgerkit, hyenedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, imagier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ivresse gagne un mode differentiel avec scenarios tournes.  
Fin du volet 287 (28601 a 28700).