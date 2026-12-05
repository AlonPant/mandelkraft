# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 267 (26601 a 26700)

Volet 267 : 100 monolithes numerotes de 26601 a 26700, dependances et noms verifies mecaniquement contre les volets 1 a 266 (volets 1 a 266), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 266, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 266 issus des canvases livres, ranges de 2660 a 2670 avec rappel des volets 1 a 266 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

tapisserie|Tapisseries de chateau  
taquet|Taquets de bastingage  
tariere|Tarieres de vigneron  
tartane|Tartanes de levant  
tasseau|Tasseaux de charpente  
teinture|Teintures de garance  
telescope|Telescopes de coupole  
temple|Temples de pagode  
tenon|Tenons de mortaise  
tente|Tentes de bivouac

## Lot 2660 (Tapisseries de chateau) (monolithes 26601 a 26610) —

### 26601 tapisseriesealkit

- Role : Tapisseries de chateau : registre canonique signe pour la famille tapisserie, acteur direct du volet 267.
- D : learningkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec signature locale.

### 26602 tapisseriegatekit

- Role : Tapisseries de chateau : porte d acces avec erreurs explicites et reprise a la barre pour la famille tapisserie, acteur direct du volet 267.
- D : tapisseriesealkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec permissions explicites.

### 26603 tapisserielogkit

- Role : Tapisseries de chateau : journal avec rotation et lecture rejouable pour la famille tapisserie, acteur direct du volet 267.
- D : tapisseriegatekit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec retention parametree.

### 26604 tapisseriepickkit

- Role : Tapisseries de chateau : echantillonneur selectif pondere pour la famille tapisserie, acteur direct du volet 267.
- D : tapisserielogkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec poids ajustables.

### 26605 tapisseriefoldkit

- Role : Tapisseries de chateau : pliage de cas identiques avec consommation pour la famille tapisserie, acteur direct du volet 267.
- D : tapisseriepickkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec prises finies.

### 26606 tapisseriemarkkit

- Role : Tapisseries de chateau : marqueur et recherche rapide par empreinte pour la famille tapisserie, acteur direct du volet 267.
- D : tapisseriefoldkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec empreintes stables.

### 26607 tapisserieguardkit

- Role : Tapisseries de chateau : sentinelle a seuils avec reprise mesuree pour la famille tapisserie, acteur direct du volet 267.
- D : tapisseriemarkkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec escalation encadree.

### 26608 tapisserieledgerkit

- Role : Tapisseries de chateau : etat des evenements horodate pour la famille tapisserie, acteur direct du volet 267.
- D : tapisserieguardkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec export nettoye.

### 26609 tapisseriedrillkit

- Role : Tapisseries de chateau : exercice complet de bout en bout avec rapport pour la famille tapisserie, acteur direct du volet 267.
- D : tapisserieledgerkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec scenarios tournes.

### 26610 tapisserieplankkit

- Role : Tapisseries de chateau : cadre de resultats planifies et revus pour la famille tapisserie, acteur direct du volet 267.
- D : tapisseriedrillkit, tailleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapisserie gagne un mode differentiel avec jalons coches.

## Lot 2661 (Taquets de bastingage) (monolithes 26611 a 26620) —

### 26611 taquetgatekit

- Role : Taquets de bastingage : porte d acces avec erreurs explicites et reprise a la barre pour la famille taquet, acteur direct du volet 267.
- D : learningkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec permissions explicites.

### 26612 taquetlogkit

- Role : Taquets de bastingage : journal avec rotation et lecture rejouable pour la famille taquet, acteur direct du volet 267.
- D : taquetgatekit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec retention parametree.

### 26613 taquetpickkit

- Role : Taquets de bastingage : echantillonneur selectif pondere pour la famille taquet, acteur direct du volet 267.
- D : taquetlogkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec poids ajustables.

### 26614 taquetfoldkit

- Role : Taquets de bastingage : pliage de cas identiques avec consommation pour la famille taquet, acteur direct du volet 267.
- D : taquetpickkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec prises finies.

### 26615 taquetmarkkit

- Role : Taquets de bastingage : marqueur et recherche rapide par empreinte pour la famille taquet, acteur direct du volet 267.
- D : taquetfoldkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec empreintes stables.

### 26616 taquetguardkit

- Role : Taquets de bastingage : sentinelle a seuils avec reprise mesuree pour la famille taquet, acteur direct du volet 267.
- D : taquetmarkkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec escalation encadree.

### 26617 taquetledgerkit

- Role : Taquets de bastingage : etat des evenements horodate pour la famille taquet, acteur direct du volet 267.
- D : taquetguardkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec export nettoye.

### 26618 taquetdrillkit

- Role : Taquets de bastingage : exercice complet de bout en bout avec rapport pour la famille taquet, acteur direct du volet 267.
- D : taquetledgerkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec scenarios tournes.

### 26619 taquetplankkit

- Role : Taquets de bastingage : cadre de resultats planifies et revus pour la famille taquet, acteur direct du volet 267.
- D : taquetdrillkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec jalons coches.

### 26620 taquetsealkit

- Role : Taquets de bastingage : registre canonique signe pour la famille taquet, acteur direct du volet 267.
- D : taquetplankkit, taillissealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taquet gagne un mode differentiel avec signature locale.

## Lot 2662 (Tarieres de vigneron) (monolithes 26621 a 26630) —

### 26621 tarierelogkit

- Role : Tarieres de vigneron : journal avec rotation et lecture rejouable pour la famille tariere, acteur direct du volet 267.
- D : learningkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec retention parametree.

### 26622 tarierepickkit

- Role : Tarieres de vigneron : echantillonneur selectif pondere pour la famille tariere, acteur direct du volet 267.
- D : tarierelogkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec poids ajustables.

### 26623 tarierefoldkit

- Role : Tarieres de vigneron : pliage de cas identiques avec consommation pour la famille tariere, acteur direct du volet 267.
- D : tarierepickkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec prises finies.

### 26624 tarieremarkkit

- Role : Tarieres de vigneron : marqueur et recherche rapide par empreinte pour la famille tariere, acteur direct du volet 267.
- D : tarierefoldkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec empreintes stables.

### 26625 tariereguardkit

- Role : Tarieres de vigneron : sentinelle a seuils avec reprise mesuree pour la famille tariere, acteur direct du volet 267.
- D : tarieremarkkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec escalation encadree.

### 26626 tariereledgerkit

- Role : Tarieres de vigneron : etat des evenements horodate pour la famille tariere, acteur direct du volet 267.
- D : tariereguardkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec export nettoye.

### 26627 tarieredrillkit

- Role : Tarieres de vigneron : exercice complet de bout en bout avec rapport pour la famille tariere, acteur direct du volet 267.
- D : tariereledgerkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec scenarios tournes.

### 26628 tariereplankkit

- Role : Tarieres de vigneron : cadre de resultats planifies et revus pour la famille tariere, acteur direct du volet 267.
- D : tarieredrillkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec jalons coches.

### 26629 tarieresealkit

- Role : Tarieres de vigneron : registre canonique signe pour la famille tariere, acteur direct du volet 267.
- D : tariereplankkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec signature locale.

### 26630 tarieregatekit

- Role : Tarieres de vigneron : porte d acces avec erreurs explicites et reprise a la barre pour la famille tariere, acteur direct du volet 267.
- D : tarieresealkit, talochegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tariere gagne un mode differentiel avec permissions explicites.

## Lot 2663 (Tartanes de levant) (monolithes 26631 a 26640) —

### 26631 tartanepickkit

- Role : Tartanes de levant : echantillonneur selectif pondere pour la famille tartane, acteur direct du volet 267.
- D : learningkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec poids ajustables.

### 26632 tartanefoldkit

- Role : Tartanes de levant : pliage de cas identiques avec consommation pour la famille tartane, acteur direct du volet 267.
- D : tartanepickkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec prises finies.

### 26633 tartanemarkkit

- Role : Tartanes de levant : marqueur et recherche rapide par empreinte pour la famille tartane, acteur direct du volet 267.
- D : tartanefoldkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec empreintes stables.

### 26634 tartaneguardkit

- Role : Tartanes de levant : sentinelle a seuils avec reprise mesuree pour la famille tartane, acteur direct du volet 267.
- D : tartanemarkkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec escalation encadree.

### 26635 tartaneledgerkit

- Role : Tartanes de levant : etat des evenements horodate pour la famille tartane, acteur direct du volet 267.
- D : tartaneguardkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec export nettoye.

### 26636 tartanedrillkit

- Role : Tartanes de levant : exercice complet de bout en bout avec rapport pour la famille tartane, acteur direct du volet 267.
- D : tartaneledgerkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec scenarios tournes.

### 26637 tartaneplankkit

- Role : Tartanes de levant : cadre de resultats planifies et revus pour la famille tartane, acteur direct du volet 267.
- D : tartanedrillkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec jalons coches.

### 26638 tartanesealkit

- Role : Tartanes de levant : registre canonique signe pour la famille tartane, acteur direct du volet 267.
- D : tartaneplankkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec signature locale.

### 26639 tartanegatekit

- Role : Tartanes de levant : porte d acces avec erreurs explicites et reprise a la barre pour la famille tartane, acteur direct du volet 267.
- D : tartanesealkit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec permissions explicites.

### 26640 tartanelogkit

- Role : Tartanes de levant : journal avec rotation et lecture rejouable pour la famille tartane, acteur direct du volet 267.
- D : tartanegatekit, taluslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tartane gagne un mode differentiel avec retention parametree.

## Lot 2664 (Tasseaux de charpente) (monolithes 26641 a 26650) —

### 26641 tasseaufoldkit

- Role : Tasseaux de charpente : pliage de cas identiques avec consommation pour la famille tasseau, acteur direct du volet 267.
- D : learningkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec prises finies.

### 26642 tasseaumarkkit

- Role : Tasseaux de charpente : marqueur et recherche rapide par empreinte pour la famille tasseau, acteur direct du volet 267.
- D : tasseaufoldkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec empreintes stables.

### 26643 tasseauguardkit

- Role : Tasseaux de charpente : sentinelle a seuils avec reprise mesuree pour la famille tasseau, acteur direct du volet 267.
- D : tasseaumarkkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec escalation encadree.

### 26644 tasseauledgerkit

- Role : Tasseaux de charpente : etat des evenements horodate pour la famille tasseau, acteur direct du volet 267.
- D : tasseauguardkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec export nettoye.

### 26645 tasseaudrillkit

- Role : Tasseaux de charpente : exercice complet de bout en bout avec rapport pour la famille tasseau, acteur direct du volet 267.
- D : tasseauledgerkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec scenarios tournes.

### 26646 tasseauplankkit

- Role : Tasseaux de charpente : cadre de resultats planifies et revus pour la famille tasseau, acteur direct du volet 267.
- D : tasseaudrillkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec jalons coches.

### 26647 tasseausealkit

- Role : Tasseaux de charpente : registre canonique signe pour la famille tasseau, acteur direct du volet 267.
- D : tasseauplankkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec signature locale.

### 26648 tasseaugatekit

- Role : Tasseaux de charpente : porte d acces avec erreurs explicites et reprise a la barre pour la famille tasseau, acteur direct du volet 267.
- D : tasseausealkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec permissions explicites.

### 26649 tasseaulogkit

- Role : Tasseaux de charpente : journal avec rotation et lecture rejouable pour la famille tasseau, acteur direct du volet 267.
- D : tasseaugatekit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec retention parametree.

### 26650 tasseaupickkit

- Role : Tasseaux de charpente : echantillonneur selectif pondere pour la famille tasseau, acteur direct du volet 267.
- D : tasseaulogkit, tambourpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tasseau gagne un mode differentiel avec poids ajustables.

## Lot 2665 (Teintures de garance) (monolithes 26651 a 26660) —

### 26651 teinturemarkkit

- Role : Teintures de garance : marqueur et recherche rapide par empreinte pour la famille teinture, acteur direct du volet 267.
- D : learningkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec empreintes stables.

### 26652 teintureguardkit

- Role : Teintures de garance : sentinelle a seuils avec reprise mesuree pour la famille teinture, acteur direct du volet 267.
- D : teinturemarkkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec escalation encadree.

### 26653 teintureledgerkit

- Role : Teintures de garance : etat des evenements horodate pour la famille teinture, acteur direct du volet 267.
- D : teintureguardkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec export nettoye.

### 26654 teinturedrillkit

- Role : Teintures de garance : exercice complet de bout en bout avec rapport pour la famille teinture, acteur direct du volet 267.
- D : teintureledgerkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec scenarios tournes.

### 26655 teintureplankkit

- Role : Teintures de garance : cadre de resultats planifies et revus pour la famille teinture, acteur direct du volet 267.
- D : teinturedrillkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec jalons coches.

### 26656 teinturesealkit

- Role : Teintures de garance : registre canonique signe pour la famille teinture, acteur direct du volet 267.
- D : teintureplankkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec signature locale.

### 26657 teinturegatekit

- Role : Teintures de garance : porte d acces avec erreurs explicites et reprise a la barre pour la famille teinture, acteur direct du volet 267.
- D : teinturesealkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec permissions explicites.

### 26658 teinturelogkit

- Role : Teintures de garance : journal avec rotation et lecture rejouable pour la famille teinture, acteur direct du volet 267.
- D : teinturegatekit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec retention parametree.

### 26659 teinturepickkit

- Role : Teintures de garance : echantillonneur selectif pondere pour la famille teinture, acteur direct du volet 267.
- D : teinturelogkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec poids ajustables.

### 26660 teinturefoldkit

- Role : Teintures de garance : pliage de cas identiques avec consommation pour la famille teinture, acteur direct du volet 267.
- D : teinturepickkit, tamisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille teinture gagne un mode differentiel avec prises finies.

## Lot 2666 (Telescopes de coupole) (monolithes 26661 a 26670) —

### 26661 telescopeguardkit

- Role : Telescopes de coupole : sentinelle a seuils avec reprise mesuree pour la famille telescope, acteur direct du volet 267.
- D : learningkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec escalation encadree.

### 26662 telescopeledgerkit

- Role : Telescopes de coupole : etat des evenements horodate pour la famille telescope, acteur direct du volet 267.
- D : telescopeguardkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec export nettoye.

### 26663 telescopedrillkit

- Role : Telescopes de coupole : exercice complet de bout en bout avec rapport pour la famille telescope, acteur direct du volet 267.
- D : telescopeledgerkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec scenarios tournes.

### 26664 telescopeplankkit

- Role : Telescopes de coupole : cadre de resultats planifies et revus pour la famille telescope, acteur direct du volet 267.
- D : telescopedrillkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec jalons coches.

### 26665 telescopesealkit

- Role : Telescopes de coupole : registre canonique signe pour la famille telescope, acteur direct du volet 267.
- D : telescopeplankkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec signature locale.

### 26666 telescopegatekit

- Role : Telescopes de coupole : porte d acces avec erreurs explicites et reprise a la barre pour la famille telescope, acteur direct du volet 267.
- D : telescopesealkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec permissions explicites.

### 26667 telescopelogkit

- Role : Telescopes de coupole : journal avec rotation et lecture rejouable pour la famille telescope, acteur direct du volet 267.
- D : telescopegatekit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec retention parametree.

### 26668 telescopepickkit

- Role : Telescopes de coupole : echantillonneur selectif pondere pour la famille telescope, acteur direct du volet 267.
- D : telescopelogkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec poids ajustables.

### 26669 telescopefoldkit

- Role : Telescopes de coupole : pliage de cas identiques avec consommation pour la famille telescope, acteur direct du volet 267.
- D : telescopepickkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec prises finies.

### 26670 telescopemarkkit

- Role : Telescopes de coupole : marqueur et recherche rapide par empreinte pour la famille telescope, acteur direct du volet 267.
- D : telescopefoldkit, tamponmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille telescope gagne un mode differentiel avec empreintes stables.

## Lot 2667 (Temples de pagode) (monolithes 26671 a 26680) —

### 26671 templeledgerkit

- Role : Temples de pagode : etat des evenements horodate pour la famille temple, acteur direct du volet 267.
- D : learningkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec export nettoye.

### 26672 templedrillkit

- Role : Temples de pagode : exercice complet de bout en bout avec rapport pour la famille temple, acteur direct du volet 267.
- D : templeledgerkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec scenarios tournes.

### 26673 templeplankkit

- Role : Temples de pagode : cadre de resultats planifies et revus pour la famille temple, acteur direct du volet 267.
- D : templedrillkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec jalons coches.

### 26674 templesealkit

- Role : Temples de pagode : registre canonique signe pour la famille temple, acteur direct du volet 267.
- D : templeplankkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec signature locale.

### 26675 templegatekit

- Role : Temples de pagode : porte d acces avec erreurs explicites et reprise a la barre pour la famille temple, acteur direct du volet 267.
- D : templesealkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec permissions explicites.

### 26676 templelogkit

- Role : Temples de pagode : journal avec rotation et lecture rejouable pour la famille temple, acteur direct du volet 267.
- D : templegatekit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec retention parametree.

### 26677 templepickkit

- Role : Temples de pagode : echantillonneur selectif pondere pour la famille temple, acteur direct du volet 267.
- D : templelogkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec poids ajustables.

### 26678 templefoldkit

- Role : Temples de pagode : pliage de cas identiques avec consommation pour la famille temple, acteur direct du volet 267.
- D : templepickkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec prises finies.

### 26679 templemarkkit

- Role : Temples de pagode : marqueur et recherche rapide par empreinte pour la famille temple, acteur direct du volet 267.
- D : templefoldkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec empreintes stables.

### 26680 templeguardkit

- Role : Temples de pagode : sentinelle a seuils avec reprise mesuree pour la famille temple, acteur direct du volet 267.
- D : templemarkkit, tangageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille temple gagne un mode differentiel avec escalation encadree.

## Lot 2668 (Tenons de mortaise) (monolithes 26681 a 26690) —

### 26681 tenondrillkit

- Role : Tenons de mortaise : exercice complet de bout en bout avec rapport pour la famille tenon, acteur direct du volet 267.
- D : learningkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec scenarios tournes.

### 26682 tenonplankkit

- Role : Tenons de mortaise : cadre de resultats planifies et revus pour la famille tenon, acteur direct du volet 267.
- D : tenondrillkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec jalons coches.

### 26683 tenonsealkit

- Role : Tenons de mortaise : registre canonique signe pour la famille tenon, acteur direct du volet 267.
- D : tenonplankkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec signature locale.

### 26684 tenongatekit

- Role : Tenons de mortaise : porte d acces avec erreurs explicites et reprise a la barre pour la famille tenon, acteur direct du volet 267.
- D : tenonsealkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec permissions explicites.

### 26685 tenonlogkit

- Role : Tenons de mortaise : journal avec rotation et lecture rejouable pour la famille tenon, acteur direct du volet 267.
- D : tenongatekit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec retention parametree.

### 26686 tenonpickkit

- Role : Tenons de mortaise : echantillonneur selectif pondere pour la famille tenon, acteur direct du volet 267.
- D : tenonlogkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec poids ajustables.

### 26687 tenonfoldkit

- Role : Tenons de mortaise : pliage de cas identiques avec consommation pour la famille tenon, acteur direct du volet 267.
- D : tenonpickkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec prises finies.

### 26688 tenonmarkkit

- Role : Tenons de mortaise : marqueur et recherche rapide par empreinte pour la famille tenon, acteur direct du volet 267.
- D : tenonfoldkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec empreintes stables.

### 26689 tenonguardkit

- Role : Tenons de mortaise : sentinelle a seuils avec reprise mesuree pour la famille tenon, acteur direct du volet 267.
- D : tenonmarkkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec escalation encadree.

### 26690 tenonledgerkit

- Role : Tenons de mortaise : etat des evenements horodate pour la famille tenon, acteur direct du volet 267.
- D : tenonguardkit, tannerieledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tenon gagne un mode differentiel avec export nettoye.

## Lot 2669 (Tentes de bivouac) (monolithes 26691 a 26700) —

### 26691 tenteplankkit

- Role : Tentes de bivouac : cadre de resultats planifies et revus pour la famille tente, acteur direct du volet 267.
- D : learningkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec jalons coches.

### 26692 tentesealkit

- Role : Tentes de bivouac : registre canonique signe pour la famille tente, acteur direct du volet 267.
- D : tenteplankkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec signature locale.

### 26693 tentegatekit

- Role : Tentes de bivouac : porte d acces avec erreurs explicites et reprise a la barre pour la famille tente, acteur direct du volet 267.
- D : tentesealkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec permissions explicites.

### 26694 tentelogkit

- Role : Tentes de bivouac : journal avec rotation et lecture rejouable pour la famille tente, acteur direct du volet 267.
- D : tentegatekit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec retention parametree.

### 26695 tentepickkit

- Role : Tentes de bivouac : echantillonneur selectif pondere pour la famille tente, acteur direct du volet 267.
- D : tentelogkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec poids ajustables.

### 26696 tentefoldkit

- Role : Tentes de bivouac : pliage de cas identiques avec consommation pour la famille tente, acteur direct du volet 267.
- D : tentepickkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec prises finies.

### 26697 tentemarkkit

- Role : Tentes de bivouac : marqueur et recherche rapide par empreinte pour la famille tente, acteur direct du volet 267.
- D : tentefoldkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec empreintes stables.

### 26698 tenteguardkit

- Role : Tentes de bivouac : sentinelle a seuils avec reprise mesuree pour la famille tente, acteur direct du volet 267.
- D : tentemarkkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec escalation encadree.

### 26699 tenteledgerkit

- Role : Tentes de bivouac : etat des evenements horodate pour la famille tente, acteur direct du volet 267.
- D : tenteguardkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec export nettoye.

### 26700 tentedrillkit

- Role : Tentes de bivouac : exercice complet de bout en bout avec rapport pour la famille tente, acteur direct du volet 267.
- D : tenteledgerkit, tapeculdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tente gagne un mode differentiel avec scenarios tournes.  
Fin du volet 267 (26601 a 26700).