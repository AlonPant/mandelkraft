# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 148 (14701 a 14800)

Volet 148 : 100 monolithes numerotes de 14701 a 14800, dependances et noms verifies mecaniquement contre les volets 1 a 147 (volets 1 a 147), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 147, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 14800.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 147 issus des canvases livres, ranges de 1471 a 1480 avec rappel des volets 1 a 147 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

galanga|Galangas de wagon  
gaultherie|Gaultheries de zenith  
gingembre|Gingembres de baril  
girelle|Girelles de bidon  
gouet|Gouets de chanoine  
gratiole|Gratioles de davier  
grebe|Grebes de figurine  
groseille|Groseilles de gril  
gyrofle|Gyrofles de hochet  
herbe|Herbes de jupon

## Lot 1471 (Galangas de wagon) (monolithes 14701 a 14710) —

### 14701 galangasealkit

- Role : Galangas de wagon : registre canonique signe pour la famille galanga, acteur direct du volet 148.
- D : learningkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec signature locale.

### 14702 galangagatekit

- Role : Galangas de wagon : porte d acces avec erreurs explicites et reprise a la barre pour la famille galanga, acteur direct du volet 148.
- D : galangasealkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec permissions explicites.

### 14703 galangalogkit

- Role : Galangas de wagon : journal avec rotation et lecture rejouable pour la famille galanga, acteur direct du volet 148.
- D : galangagatekit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec retention parametree.

### 14704 galangapickkit

- Role : Galangas de wagon : echantillonneur selectif pondere pour la famille galanga, acteur direct du volet 148.
- D : galangalogkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec poids ajustables.

### 14705 galangafoldkit

- Role : Galangas de wagon : pliage de cas identiques avec consommation pour la famille galanga, acteur direct du volet 148.
- D : galangapickkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec prises finies.

### 14706 galangamarkkit

- Role : Galangas de wagon : marqueur et recherche rapide par empreinte pour la famille galanga, acteur direct du volet 148.
- D : galangafoldkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec empreintes stables.

### 14707 galangaguardkit

- Role : Galangas de wagon : sentinelle a seuils avec reprise mesuree pour la famille galanga, acteur direct du volet 148.
- D : galangamarkkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec escalation encadree.

### 14708 galangaledgerkit

- Role : Galangas de wagon : etat des evenements horodate pour la famille galanga, acteur direct du volet 148.
- D : galangaguardkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec export nettoye.

### 14709 galangadrillkit

- Role : Galangas de wagon : exercice complet de bout en bout avec rapport pour la famille galanga, acteur direct du volet 148.
- D : galangaledgerkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec scenarios tournes.

### 14710 galangaplankkit

- Role : Galangas de wagon : cadre de resultats planifies et revus pour la famille galanga, acteur direct du volet 148.
- D : galangadrillkit, dactyleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille galanga gagne un mode differentiel avec jalons coches.

## Lot 1472 (Gaultheries de zenith) (monolithes 14711 a 14720) —

### 14711 gaultheriegatekit

- Role : Gaultheries de zenith : porte d acces avec erreurs explicites et reprise a la barre pour la famille gaultherie, acteur direct du volet 148.
- D : learningkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec permissions explicites.

### 14712 gaultherielogkit

- Role : Gaultheries de zenith : journal avec rotation et lecture rejouable pour la famille gaultherie, acteur direct du volet 148.
- D : gaultheriegatekit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec retention parametree.

### 14713 gaultheriepickkit

- Role : Gaultheries de zenith : echantillonneur selectif pondere pour la famille gaultherie, acteur direct du volet 148.
- D : gaultherielogkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec poids ajustables.

### 14714 gaultheriefoldkit

- Role : Gaultheries de zenith : pliage de cas identiques avec consommation pour la famille gaultherie, acteur direct du volet 148.
- D : gaultheriepickkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec prises finies.

### 14715 gaultheriemarkkit

- Role : Gaultheries de zenith : marqueur et recherche rapide par empreinte pour la famille gaultherie, acteur direct du volet 148.
- D : gaultheriefoldkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec empreintes stables.

### 14716 gaultherieguardkit

- Role : Gaultheries de zenith : sentinelle a seuils avec reprise mesuree pour la famille gaultherie, acteur direct du volet 148.
- D : gaultheriemarkkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec escalation encadree.

### 14717 gaultherieledgerkit

- Role : Gaultheries de zenith : etat des evenements horodate pour la famille gaultherie, acteur direct du volet 148.
- D : gaultherieguardkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec export nettoye.

### 14718 gaultheriedrillkit

- Role : Gaultheries de zenith : exercice complet de bout en bout avec rapport pour la famille gaultherie, acteur direct du volet 148.
- D : gaultherieledgerkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec scenarios tournes.

### 14719 gaultherieplankkit

- Role : Gaultheries de zenith : cadre de resultats planifies et revus pour la famille gaultherie, acteur direct du volet 148.
- D : gaultheriedrillkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec jalons coches.

### 14720 gaultheriesealkit

- Role : Gaultheries de zenith : registre canonique signe pour la famille gaultherie, acteur direct du volet 148.
- D : gaultherieplankkit, doucettesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gaultherie gagne un mode differentiel avec signature locale.

## Lot 1473 (Gingembres de baril) (monolithes 14721 a 14730) —

### 14721 gingembrelogkit

- Role : Gingembres de baril : journal avec rotation et lecture rejouable pour la famille gingembre, acteur direct du volet 148.
- D : learningkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec retention parametree.

### 14722 gingembrepickkit

- Role : Gingembres de baril : echantillonneur selectif pondere pour la famille gingembre, acteur direct du volet 148.
- D : gingembrelogkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec poids ajustables.

### 14723 gingembrefoldkit

- Role : Gingembres de baril : pliage de cas identiques avec consommation pour la famille gingembre, acteur direct du volet 148.
- D : gingembrepickkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec prises finies.

### 14724 gingembremarkkit

- Role : Gingembres de baril : marqueur et recherche rapide par empreinte pour la famille gingembre, acteur direct du volet 148.
- D : gingembrefoldkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec empreintes stables.

### 14725 gingembreguardkit

- Role : Gingembres de baril : sentinelle a seuils avec reprise mesuree pour la famille gingembre, acteur direct du volet 148.
- D : gingembremarkkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec escalation encadree.

### 14726 gingembreledgerkit

- Role : Gingembres de baril : etat des evenements horodate pour la famille gingembre, acteur direct du volet 148.
- D : gingembreguardkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec export nettoye.

### 14727 gingembredrillkit

- Role : Gingembres de baril : exercice complet de bout en bout avec rapport pour la famille gingembre, acteur direct du volet 148.
- D : gingembreledgerkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec scenarios tournes.

### 14728 gingembreplankkit

- Role : Gingembres de baril : cadre de resultats planifies et revus pour la famille gingembre, acteur direct du volet 148.
- D : gingembredrillkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec jalons coches.

### 14729 gingembresealkit

- Role : Gingembres de baril : registre canonique signe pour la famille gingembre, acteur direct du volet 148.
- D : gingembreplankkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec signature locale.

### 14730 gingembregatekit

- Role : Gingembres de baril : porte d acces avec erreurs explicites et reprise a la barre pour la famille gingembre, acteur direct du volet 148.
- D : gingembresealkit, douceurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gingembre gagne un mode differentiel avec permissions explicites.

## Lot 1474 (Girelles de bidon) (monolithes 14731 a 14740) —

### 14731 girellepickkit

- Role : Girelles de bidon : echantillonneur selectif pondere pour la famille girelle, acteur direct du volet 148.
- D : learningkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec poids ajustables.

### 14732 girellefoldkit

- Role : Girelles de bidon : pliage de cas identiques avec consommation pour la famille girelle, acteur direct du volet 148.
- D : girellepickkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec prises finies.

### 14733 girellemarkkit

- Role : Girelles de bidon : marqueur et recherche rapide par empreinte pour la famille girelle, acteur direct du volet 148.
- D : girellefoldkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec empreintes stables.

### 14734 girelleguardkit

- Role : Girelles de bidon : sentinelle a seuils avec reprise mesuree pour la famille girelle, acteur direct du volet 148.
- D : girellemarkkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec escalation encadree.

### 14735 girelleledgerkit

- Role : Girelles de bidon : etat des evenements horodate pour la famille girelle, acteur direct du volet 148.
- D : girelleguardkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec export nettoye.

### 14736 girelledrillkit

- Role : Girelles de bidon : exercice complet de bout en bout avec rapport pour la famille girelle, acteur direct du volet 148.
- D : girelleledgerkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec scenarios tournes.

### 14737 girelleplankkit

- Role : Girelles de bidon : cadre de resultats planifies et revus pour la famille girelle, acteur direct du volet 148.
- D : girelledrillkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec jalons coches.

### 14738 girellesealkit

- Role : Girelles de bidon : registre canonique signe pour la famille girelle, acteur direct du volet 148.
- D : girelleplankkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec signature locale.

### 14739 girellegatekit

- Role : Girelles de bidon : porte d acces avec erreurs explicites et reprise a la barre pour la famille girelle, acteur direct du volet 148.
- D : girellesealkit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec permissions explicites.

### 14740 girellelogkit

- Role : Girelles de bidon : journal avec rotation et lecture rejouable pour la famille girelle, acteur direct du volet 148.
- D : girellegatekit, echeveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille girelle gagne un mode differentiel avec retention parametree.

## Lot 1475 (Gouets de chanoine) (monolithes 14741 a 14750) —

### 14741 gouetfoldkit

- Role : Gouets de chanoine : pliage de cas identiques avec consommation pour la famille gouet, acteur direct du volet 148.
- D : learningkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec prises finies.

### 14742 gouetmarkkit

- Role : Gouets de chanoine : marqueur et recherche rapide par empreinte pour la famille gouet, acteur direct du volet 148.
- D : gouetfoldkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec empreintes stables.

### 14743 gouetguardkit

- Role : Gouets de chanoine : sentinelle a seuils avec reprise mesuree pour la famille gouet, acteur direct du volet 148.
- D : gouetmarkkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec escalation encadree.

### 14744 gouetledgerkit

- Role : Gouets de chanoine : etat des evenements horodate pour la famille gouet, acteur direct du volet 148.
- D : gouetguardkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec export nettoye.

### 14745 gouetdrillkit

- Role : Gouets de chanoine : exercice complet de bout en bout avec rapport pour la famille gouet, acteur direct du volet 148.
- D : gouetledgerkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec scenarios tournes.

### 14746 gouetplankkit

- Role : Gouets de chanoine : cadre de resultats planifies et revus pour la famille gouet, acteur direct du volet 148.
- D : gouetdrillkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec jalons coches.

### 14747 gouetsealkit

- Role : Gouets de chanoine : registre canonique signe pour la famille gouet, acteur direct du volet 148.
- D : gouetplankkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec signature locale.

### 14748 gouetgatekit

- Role : Gouets de chanoine : porte d acces avec erreurs explicites et reprise a la barre pour la famille gouet, acteur direct du volet 148.
- D : gouetsealkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec permissions explicites.

### 14749 gouetlogkit

- Role : Gouets de chanoine : journal avec rotation et lecture rejouable pour la famille gouet, acteur direct du volet 148.
- D : gouetgatekit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec retention parametree.

### 14750 gouetpickkit

- Role : Gouets de chanoine : echantillonneur selectif pondere pour la famille gouet, acteur direct du volet 148.
- D : gouetlogkit, esterlupickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gouet gagne un mode differentiel avec poids ajustables.

## Lot 1476 (Gratioles de davier) (monolithes 14751 a 14760) —

### 14751 gratiolemarkkit

- Role : Gratioles de davier : marqueur et recherche rapide par empreinte pour la famille gratiole, acteur direct du volet 148.
- D : learningkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec empreintes stables.

### 14752 gratioleguardkit

- Role : Gratioles de davier : sentinelle a seuils avec reprise mesuree pour la famille gratiole, acteur direct du volet 148.
- D : gratiolemarkkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec escalation encadree.

### 14753 gratioleledgerkit

- Role : Gratioles de davier : etat des evenements horodate pour la famille gratiole, acteur direct du volet 148.
- D : gratioleguardkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec export nettoye.

### 14754 gratioledrillkit

- Role : Gratioles de davier : exercice complet de bout en bout avec rapport pour la famille gratiole, acteur direct du volet 148.
- D : gratioleledgerkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec scenarios tournes.

### 14755 gratioleplankkit

- Role : Gratioles de davier : cadre de resultats planifies et revus pour la famille gratiole, acteur direct du volet 148.
- D : gratioledrillkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec jalons coches.

### 14756 gratiolesealkit

- Role : Gratioles de davier : registre canonique signe pour la famille gratiole, acteur direct du volet 148.
- D : gratioleplankkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec signature locale.

### 14757 gratiolegatekit

- Role : Gratioles de davier : porte d acces avec erreurs explicites et reprise a la barre pour la famille gratiole, acteur direct du volet 148.
- D : gratiolesealkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec permissions explicites.

### 14758 gratiolelogkit

- Role : Gratioles de davier : journal avec rotation et lecture rejouable pour la famille gratiole, acteur direct du volet 148.
- D : gratiolegatekit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec retention parametree.

### 14759 gratiolepickkit

- Role : Gratioles de davier : echantillonneur selectif pondere pour la famille gratiole, acteur direct du volet 148.
- D : gratiolelogkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec poids ajustables.

### 14760 gratiolefoldkit

- Role : Gratioles de davier : pliage de cas identiques avec consommation pour la famille gratiole, acteur direct du volet 148.
- D : gratiolepickkit, fauvettefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gratiole gagne un mode differentiel avec prises finies.

## Lot 1477 (Grebes de figurine) (monolithes 14761 a 14770) —

### 14761 grebeguardkit

- Role : Grebes de figurine : sentinelle a seuils avec reprise mesuree pour la famille grebe, acteur direct du volet 148.
- D : learningkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec escalation encadree.

### 14762 grebeledgerkit

- Role : Grebes de figurine : etat des evenements horodate pour la famille grebe, acteur direct du volet 148.
- D : grebeguardkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec export nettoye.

### 14763 grebedrillkit

- Role : Grebes de figurine : exercice complet de bout en bout avec rapport pour la famille grebe, acteur direct du volet 148.
- D : grebeledgerkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec scenarios tournes.

### 14764 grebeplankkit

- Role : Grebes de figurine : cadre de resultats planifies et revus pour la famille grebe, acteur direct du volet 148.
- D : grebedrillkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec jalons coches.

### 14765 grebesealkit

- Role : Grebes de figurine : registre canonique signe pour la famille grebe, acteur direct du volet 148.
- D : grebeplankkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec signature locale.

### 14766 grebegatekit

- Role : Grebes de figurine : porte d acces avec erreurs explicites et reprise a la barre pour la famille grebe, acteur direct du volet 148.
- D : grebesealkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec permissions explicites.

### 14767 grebelogkit

- Role : Grebes de figurine : journal avec rotation et lecture rejouable pour la famille grebe, acteur direct du volet 148.
- D : grebegatekit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec retention parametree.

### 14768 grebepickkit

- Role : Grebes de figurine : echantillonneur selectif pondere pour la famille grebe, acteur direct du volet 148.
- D : grebelogkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec poids ajustables.

### 14769 grebefoldkit

- Role : Grebes de figurine : pliage de cas identiques avec consommation pour la famille grebe, acteur direct du volet 148.
- D : grebepickkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec prises finies.

### 14770 grebemarkkit

- Role : Grebes de figurine : marqueur et recherche rapide par empreinte pour la famille grebe, acteur direct du volet 148.
- D : grebefoldkit, fenassymarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grebe gagne un mode differentiel avec empreintes stables.

## Lot 1478 (Groseilles de gril) (monolithes 14771 a 14780) —

### 14771 groseilleledgerkit

- Role : Groseilles de gril : etat des evenements horodate pour la famille groseille, acteur direct du volet 148.
- D : learningkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec export nettoye.

### 14772 groseilledrillkit

- Role : Groseilles de gril : exercice complet de bout en bout avec rapport pour la famille groseille, acteur direct du volet 148.
- D : groseilleledgerkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec scenarios tournes.

### 14773 groseilleplankkit

- Role : Groseilles de gril : cadre de resultats planifies et revus pour la famille groseille, acteur direct du volet 148.
- D : groseilledrillkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec jalons coches.

### 14774 groseillesealkit

- Role : Groseilles de gril : registre canonique signe pour la famille groseille, acteur direct du volet 148.
- D : groseilleplankkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec signature locale.

### 14775 groseillegatekit

- Role : Groseilles de gril : porte d acces avec erreurs explicites et reprise a la barre pour la famille groseille, acteur direct du volet 148.
- D : groseillesealkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec permissions explicites.

### 14776 groseillelogkit

- Role : Groseilles de gril : journal avec rotation et lecture rejouable pour la famille groseille, acteur direct du volet 148.
- D : groseillegatekit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec retention parametree.

### 14777 groseillepickkit

- Role : Groseilles de gril : echantillonneur selectif pondere pour la famille groseille, acteur direct du volet 148.
- D : groseillelogkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec poids ajustables.

### 14778 groseillefoldkit

- Role : Groseilles de gril : pliage de cas identiques avec consommation pour la famille groseille, acteur direct du volet 148.
- D : groseillepickkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec prises finies.

### 14779 groseillemarkkit

- Role : Groseilles de gril : marqueur et recherche rapide par empreinte pour la famille groseille, acteur direct du volet 148.
- D : groseillefoldkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec empreintes stables.

### 14780 groseilleguardkit

- Role : Groseilles de gril : sentinelle a seuils avec reprise mesuree pour la famille groseille, acteur direct du volet 148.
- D : groseillemarkkit, feveroleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille groseille gagne un mode differentiel avec escalation encadree.

## Lot 1479 (Gyrofles de hochet) (monolithes 14781 a 14790) —

### 14781 gyrofledrillkit

- Role : Gyrofles de hochet : exercice complet de bout en bout avec rapport pour la famille gyrofle, acteur direct du volet 148.
- D : learningkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec scenarios tournes.

### 14782 gyrofleplankkit

- Role : Gyrofles de hochet : cadre de resultats planifies et revus pour la famille gyrofle, acteur direct du volet 148.
- D : gyrofledrillkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec jalons coches.

### 14783 gyroflesealkit

- Role : Gyrofles de hochet : registre canonique signe pour la famille gyrofle, acteur direct du volet 148.
- D : gyrofleplankkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec signature locale.

### 14784 gyroflegatekit

- Role : Gyrofles de hochet : porte d acces avec erreurs explicites et reprise a la barre pour la famille gyrofle, acteur direct du volet 148.
- D : gyroflesealkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec permissions explicites.

### 14785 gyroflelogkit

- Role : Gyrofles de hochet : journal avec rotation et lecture rejouable pour la famille gyrofle, acteur direct du volet 148.
- D : gyroflegatekit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec retention parametree.

### 14786 gyroflepickkit

- Role : Gyrofles de hochet : echantillonneur selectif pondere pour la famille gyrofle, acteur direct du volet 148.
- D : gyroflelogkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec poids ajustables.

### 14787 gyroflefoldkit

- Role : Gyrofles de hochet : pliage de cas identiques avec consommation pour la famille gyrofle, acteur direct du volet 148.
- D : gyroflepickkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec prises finies.

### 14788 gyroflemarkkit

- Role : Gyrofles de hochet : marqueur et recherche rapide par empreinte pour la famille gyrofle, acteur direct du volet 148.
- D : gyroflefoldkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec empreintes stables.

### 14789 gyrofleguardkit

- Role : Gyrofles de hochet : sentinelle a seuils avec reprise mesuree pour la famille gyrofle, acteur direct du volet 148.
- D : gyroflemarkkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec escalation encadree.

### 14790 gyrofleledgerkit

- Role : Gyrofles de hochet : etat des evenements horodate pour la famille gyrofle, acteur direct du volet 148.
- D : gyrofleguardkit, freneledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gyrofle gagne un mode differentiel avec export nettoye.

## Lot 1480 (gouvernance bilan des 14800) (monolithes 14791 a 14800) —

### 14791 herbeplankkit

- Role : gouvernance bilan des 14800 : cadre de resultats planifies et revus pour la famille herbe, acteur direct du volet 148.
- D : learningkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec jalons coches.

### 14792 herbesealkit

- Role : gouvernance bilan des 14800 : registre canonique signe pour la famille herbe, acteur direct du volet 148.
- D : herbeplankkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec signature locale.

### 14793 herbegatekit

- Role : gouvernance bilan des 14800 : porte d acces avec erreurs explicites et reprise a la barre pour la famille herbe, acteur direct du volet 148.
- D : herbesealkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec permissions explicites.

### 14794 herbelogkit

- Role : gouvernance bilan des 14800 : journal avec rotation et lecture rejouable pour la famille herbe, acteur direct du volet 148.
- D : herbegatekit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec retention parametree.

### 14795 herbepickkit

- Role : gouvernance bilan des 14800 : echantillonneur selectif pondere pour la famille herbe, acteur direct du volet 148.
- D : herbelogkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec poids ajustables.

### 14796 herbefoldkit

- Role : gouvernance bilan des 14800 : pliage de cas identiques avec consommation pour la famille herbe, acteur direct du volet 148.
- D : herbepickkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec prises finies.

### 14797 herbemarkkit

- Role : gouvernance bilan des 14800 : marqueur et recherche rapide par empreinte pour la famille herbe, acteur direct du volet 148.
- D : herbefoldkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec empreintes stables.

### 14798 herbeguardkit

- Role : gouvernance bilan des 14800 : sentinelle a seuils avec reprise mesuree pour la famille herbe, acteur direct du volet 148.
- D : herbemarkkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec escalation encadree.

### 14799 herbeledgerkit

- Role : gouvernance bilan des 14800 : etat des evenements horodate pour la famille herbe, acteur direct du volet 148.
- D : herbeguardkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec export nettoye.

### 14800 herbedrillkit

- Role : gouvernance bilan des 14800 : exercice complet de bout en bout avec rapport pour la famille herbe, acteur direct du volet 148.
- D : herbeledgerkit, fritillairedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille herbe gagne un mode differentiel avec scenarios tournes.  
Fin du volet 148 (14701 a 14800).