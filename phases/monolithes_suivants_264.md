# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 264 (26301 a 26400)

Volet 264 : 100 monolithes numerotes de 26301 a 26400, dependances et noms verifies mecaniquement contre les volets 1 a 263 (volets 1 a 263), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 263, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 263 issus des canvases livres, ranges de 2630 a 2640 avec rappel des volets 1 a 263 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

silex|Silex de craie  
sillage|Silages de navire  
sillon|Silons de labour  
sirop|Sirops de sureau  
soleil|Soleils de minuit  
sommet|Sommets de neve  
sonnette|Sonnettes de logis  
sorbet|Sorbets de grenade  
souche|Souches de genealogie  
soufflet|Soufflets de forgeron

## Lot 2630 (Silex de craie) (monolithes 26301 a 26310) —

### 26301 silexsealkit

- Role : Silex de craie : registre canonique signe pour la famille silex, acteur direct du volet 264.
- D : learningkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec signature locale.

### 26302 silexgatekit

- Role : Silex de craie : porte d acces avec erreurs explicites et reprise a la barre pour la famille silex, acteur direct du volet 264.
- D : silexsealkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec permissions explicites.

### 26303 silexlogkit

- Role : Silex de craie : journal avec rotation et lecture rejouable pour la famille silex, acteur direct du volet 264.
- D : silexgatekit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec retention parametree.

### 26304 silexpickkit

- Role : Silex de craie : echantillonneur selectif pondere pour la famille silex, acteur direct du volet 264.
- D : silexlogkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec poids ajustables.

### 26305 silexfoldkit

- Role : Silex de craie : pliage de cas identiques avec consommation pour la famille silex, acteur direct du volet 264.
- D : silexpickkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec prises finies.

### 26306 silexmarkkit

- Role : Silex de craie : marqueur et recherche rapide par empreinte pour la famille silex, acteur direct du volet 264.
- D : silexfoldkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec empreintes stables.

### 26307 silexguardkit

- Role : Silex de craie : sentinelle a seuils avec reprise mesuree pour la famille silex, acteur direct du volet 264.
- D : silexmarkkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec escalation encadree.

### 26308 silexledgerkit

- Role : Silex de craie : etat des evenements horodate pour la famille silex, acteur direct du volet 264.
- D : silexguardkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec export nettoye.

### 26309 silexdrillkit

- Role : Silex de craie : exercice complet de bout en bout avec rapport pour la famille silex, acteur direct du volet 264.
- D : silexledgerkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec scenarios tournes.

### 26310 silexplankkit

- Role : Silex de craie : cadre de resultats planifies et revus pour la famille silex, acteur direct du volet 264.
- D : silexdrillkit, sauciereplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille silex gagne un mode differentiel avec jalons coches.

## Lot 2631 (Silages de navire) (monolithes 26311 a 26320) —

### 26311 sillagegatekit

- Role : Silages de navire : porte d acces avec erreurs explicites et reprise a la barre pour la famille sillage, acteur direct du volet 264.
- D : learningkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec permissions explicites.

### 26312 sillagelogkit

- Role : Silages de navire : journal avec rotation et lecture rejouable pour la famille sillage, acteur direct du volet 264.
- D : sillagegatekit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec retention parametree.

### 26313 sillagepickkit

- Role : Silages de navire : echantillonneur selectif pondere pour la famille sillage, acteur direct du volet 264.
- D : sillagelogkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec poids ajustables.

### 26314 sillagefoldkit

- Role : Silages de navire : pliage de cas identiques avec consommation pour la famille sillage, acteur direct du volet 264.
- D : sillagepickkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec prises finies.

### 26315 sillagemarkkit

- Role : Silages de navire : marqueur et recherche rapide par empreinte pour la famille sillage, acteur direct du volet 264.
- D : sillagefoldkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec empreintes stables.

### 26316 sillageguardkit

- Role : Silages de navire : sentinelle a seuils avec reprise mesuree pour la famille sillage, acteur direct du volet 264.
- D : sillagemarkkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec escalation encadree.

### 26317 sillageledgerkit

- Role : Silages de navire : etat des evenements horodate pour la famille sillage, acteur direct du volet 264.
- D : sillageguardkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec export nettoye.

### 26318 sillagedrillkit

- Role : Silages de navire : exercice complet de bout en bout avec rapport pour la famille sillage, acteur direct du volet 264.
- D : sillageledgerkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec scenarios tournes.

### 26319 sillageplankkit

- Role : Silages de navire : cadre de resultats planifies et revus pour la famille sillage, acteur direct du volet 264.
- D : sillagedrillkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec jalons coches.

### 26320 sillagesealkit

- Role : Silages de navire : registre canonique signe pour la famille sillage, acteur direct du volet 264.
- D : sillageplankkit, saumonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillage gagne un mode differentiel avec signature locale.

## Lot 2632 (Silons de labour) (monolithes 26321 a 26330) —

### 26321 sillonlogkit

- Role : Silons de labour : journal avec rotation et lecture rejouable pour la famille sillon, acteur direct du volet 264.
- D : learningkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec retention parametree.

### 26322 sillonpickkit

- Role : Silons de labour : echantillonneur selectif pondere pour la famille sillon, acteur direct du volet 264.
- D : sillonlogkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec poids ajustables.

### 26323 sillonfoldkit

- Role : Silons de labour : pliage de cas identiques avec consommation pour la famille sillon, acteur direct du volet 264.
- D : sillonpickkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec prises finies.

### 26324 sillonmarkkit

- Role : Silons de labour : marqueur et recherche rapide par empreinte pour la famille sillon, acteur direct du volet 264.
- D : sillonfoldkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec empreintes stables.

### 26325 sillonguardkit

- Role : Silons de labour : sentinelle a seuils avec reprise mesuree pour la famille sillon, acteur direct du volet 264.
- D : sillonmarkkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec escalation encadree.

### 26326 sillonledgerkit

- Role : Silons de labour : etat des evenements horodate pour la famille sillon, acteur direct du volet 264.
- D : sillonguardkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec export nettoye.

### 26327 sillondrillkit

- Role : Silons de labour : exercice complet de bout en bout avec rapport pour la famille sillon, acteur direct du volet 264.
- D : sillonledgerkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec scenarios tournes.

### 26328 sillonplankkit

- Role : Silons de labour : cadre de resultats planifies et revus pour la famille sillon, acteur direct du volet 264.
- D : sillondrillkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec jalons coches.

### 26329 sillonsealkit

- Role : Silons de labour : registre canonique signe pour la famille sillon, acteur direct du volet 264.
- D : sillonplankkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec signature locale.

### 26330 sillongatekit

- Role : Silons de labour : porte d acces avec erreurs explicites et reprise a la barre pour la famille sillon, acteur direct du volet 264.
- D : sillonsealkit, savanegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sillon gagne un mode differentiel avec permissions explicites.

## Lot 2633 (Sirops de sureau) (monolithes 26331 a 26340) —

### 26331 siroppickkit

- Role : Sirops de sureau : echantillonneur selectif pondere pour la famille sirop, acteur direct du volet 264.
- D : learningkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec poids ajustables.

### 26332 siropfoldkit

- Role : Sirops de sureau : pliage de cas identiques avec consommation pour la famille sirop, acteur direct du volet 264.
- D : siroppickkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec prises finies.

### 26333 siropmarkkit

- Role : Sirops de sureau : marqueur et recherche rapide par empreinte pour la famille sirop, acteur direct du volet 264.
- D : siropfoldkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec empreintes stables.

### 26334 siropguardkit

- Role : Sirops de sureau : sentinelle a seuils avec reprise mesuree pour la famille sirop, acteur direct du volet 264.
- D : siropmarkkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec escalation encadree.

### 26335 siropledgerkit

- Role : Sirops de sureau : etat des evenements horodate pour la famille sirop, acteur direct du volet 264.
- D : siropguardkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec export nettoye.

### 26336 siropdrillkit

- Role : Sirops de sureau : exercice complet de bout en bout avec rapport pour la famille sirop, acteur direct du volet 264.
- D : siropledgerkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec scenarios tournes.

### 26337 siropplankkit

- Role : Sirops de sureau : cadre de resultats planifies et revus pour la famille sirop, acteur direct du volet 264.
- D : siropdrillkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec jalons coches.

### 26338 siropsealkit

- Role : Sirops de sureau : registre canonique signe pour la famille sirop, acteur direct du volet 264.
- D : siropplankkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec signature locale.

### 26339 siropgatekit

- Role : Sirops de sureau : porte d acces avec erreurs explicites et reprise a la barre pour la famille sirop, acteur direct du volet 264.
- D : siropsealkit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec permissions explicites.

### 26340 siroplogkit

- Role : Sirops de sureau : journal avec rotation et lecture rejouable pour la famille sirop, acteur direct du volet 264.
- D : siropgatekit, saveurlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sirop gagne un mode differentiel avec retention parametree.

## Lot 2634 (Soleils de minuit) (monolithes 26341 a 26350) —

### 26341 soleilfoldkit

- Role : Soleils de minuit : pliage de cas identiques avec consommation pour la famille soleil, acteur direct du volet 264.
- D : learningkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec prises finies.

### 26342 soleilmarkkit

- Role : Soleils de minuit : marqueur et recherche rapide par empreinte pour la famille soleil, acteur direct du volet 264.
- D : soleilfoldkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec empreintes stables.

### 26343 soleilguardkit

- Role : Soleils de minuit : sentinelle a seuils avec reprise mesuree pour la famille soleil, acteur direct du volet 264.
- D : soleilmarkkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec escalation encadree.

### 26344 soleilledgerkit

- Role : Soleils de minuit : etat des evenements horodate pour la famille soleil, acteur direct du volet 264.
- D : soleilguardkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec export nettoye.

### 26345 soleildrillkit

- Role : Soleils de minuit : exercice complet de bout en bout avec rapport pour la famille soleil, acteur direct du volet 264.
- D : soleilledgerkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec scenarios tournes.

### 26346 soleilplankkit

- Role : Soleils de minuit : cadre de resultats planifies et revus pour la famille soleil, acteur direct du volet 264.
- D : soleildrillkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec jalons coches.

### 26347 soleilsealkit

- Role : Soleils de minuit : registre canonique signe pour la famille soleil, acteur direct du volet 264.
- D : soleilplankkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec signature locale.

### 26348 soleilgatekit

- Role : Soleils de minuit : porte d acces avec erreurs explicites et reprise a la barre pour la famille soleil, acteur direct du volet 264.
- D : soleilsealkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec permissions explicites.

### 26349 soleillogkit

- Role : Soleils de minuit : journal avec rotation et lecture rejouable pour la famille soleil, acteur direct du volet 264.
- D : soleilgatekit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec retention parametree.

### 26350 soleilpickkit

- Role : Soleils de minuit : echantillonneur selectif pondere pour la famille soleil, acteur direct du volet 264.
- D : soleillogkit, savonpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soleil gagne un mode differentiel avec poids ajustables.

## Lot 2635 (Sommets de neve) (monolithes 26351 a 26360) —

### 26351 sommetmarkkit

- Role : Sommets de neve : marqueur et recherche rapide par empreinte pour la famille sommet, acteur direct du volet 264.
- D : learningkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec empreintes stables.

### 26352 sommetguardkit

- Role : Sommets de neve : sentinelle a seuils avec reprise mesuree pour la famille sommet, acteur direct du volet 264.
- D : sommetmarkkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec escalation encadree.

### 26353 sommetledgerkit

- Role : Sommets de neve : etat des evenements horodate pour la famille sommet, acteur direct du volet 264.
- D : sommetguardkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec export nettoye.

### 26354 sommetdrillkit

- Role : Sommets de neve : exercice complet de bout en bout avec rapport pour la famille sommet, acteur direct du volet 264.
- D : sommetledgerkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec scenarios tournes.

### 26355 sommetplankkit

- Role : Sommets de neve : cadre de resultats planifies et revus pour la famille sommet, acteur direct du volet 264.
- D : sommetdrillkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec jalons coches.

### 26356 sommetsealkit

- Role : Sommets de neve : registre canonique signe pour la famille sommet, acteur direct du volet 264.
- D : sommetplankkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec signature locale.

### 26357 sommetgatekit

- Role : Sommets de neve : porte d acces avec erreurs explicites et reprise a la barre pour la famille sommet, acteur direct du volet 264.
- D : sommetsealkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec permissions explicites.

### 26358 sommetlogkit

- Role : Sommets de neve : journal avec rotation et lecture rejouable pour la famille sommet, acteur direct du volet 264.
- D : sommetgatekit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec retention parametree.

### 26359 sommetpickkit

- Role : Sommets de neve : echantillonneur selectif pondere pour la famille sommet, acteur direct du volet 264.
- D : sommetlogkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec poids ajustables.

### 26360 sommetfoldkit

- Role : Sommets de neve : pliage de cas identiques avec consommation pour la famille sommet, acteur direct du volet 264.
- D : sommetpickkit, scoriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sommet gagne un mode differentiel avec prises finies.

## Lot 2636 (Sonnettes de logis) (monolithes 26361 a 26370) —

### 26361 sonnetteguardkit

- Role : Sonnettes de logis : sentinelle a seuils avec reprise mesuree pour la famille sonnette, acteur direct du volet 264.
- D : learningkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec escalation encadree.

### 26362 sonnetteledgerkit

- Role : Sonnettes de logis : etat des evenements horodate pour la famille sonnette, acteur direct du volet 264.
- D : sonnetteguardkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec export nettoye.

### 26363 sonnettedrillkit

- Role : Sonnettes de logis : exercice complet de bout en bout avec rapport pour la famille sonnette, acteur direct du volet 264.
- D : sonnetteledgerkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec scenarios tournes.

### 26364 sonnetteplankkit

- Role : Sonnettes de logis : cadre de resultats planifies et revus pour la famille sonnette, acteur direct du volet 264.
- D : sonnettedrillkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec jalons coches.

### 26365 sonnettesealkit

- Role : Sonnettes de logis : registre canonique signe pour la famille sonnette, acteur direct du volet 264.
- D : sonnetteplankkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec signature locale.

### 26366 sonnettegatekit

- Role : Sonnettes de logis : porte d acces avec erreurs explicites et reprise a la barre pour la famille sonnette, acteur direct du volet 264.
- D : sonnettesealkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec permissions explicites.

### 26367 sonnettelogkit

- Role : Sonnettes de logis : journal avec rotation et lecture rejouable pour la famille sonnette, acteur direct du volet 264.
- D : sonnettegatekit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec retention parametree.

### 26368 sonnettepickkit

- Role : Sonnettes de logis : echantillonneur selectif pondere pour la famille sonnette, acteur direct du volet 264.
- D : sonnettelogkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec poids ajustables.

### 26369 sonnettefoldkit

- Role : Sonnettes de logis : pliage de cas identiques avec consommation pour la famille sonnette, acteur direct du volet 264.
- D : sonnettepickkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec prises finies.

### 26370 sonnettemarkkit

- Role : Sonnettes de logis : marqueur et recherche rapide par empreinte pour la famille sonnette, acteur direct du volet 264.
- D : sonnettefoldkit, scorpionmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sonnette gagne un mode differentiel avec empreintes stables.

## Lot 2637 (Sorbets de grenade) (monolithes 26371 a 26380) —

### 26371 sorbetledgerkit

- Role : Sorbets de grenade : etat des evenements horodate pour la famille sorbet, acteur direct du volet 264.
- D : learningkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec export nettoye.

### 26372 sorbetdrillkit

- Role : Sorbets de grenade : exercice complet de bout en bout avec rapport pour la famille sorbet, acteur direct du volet 264.
- D : sorbetledgerkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec scenarios tournes.

### 26373 sorbetplankkit

- Role : Sorbets de grenade : cadre de resultats planifies et revus pour la famille sorbet, acteur direct du volet 264.
- D : sorbetdrillkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec jalons coches.

### 26374 sorbetsealkit

- Role : Sorbets de grenade : registre canonique signe pour la famille sorbet, acteur direct du volet 264.
- D : sorbetplankkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec signature locale.

### 26375 sorbetgatekit

- Role : Sorbets de grenade : porte d acces avec erreurs explicites et reprise a la barre pour la famille sorbet, acteur direct du volet 264.
- D : sorbetsealkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec permissions explicites.

### 26376 sorbetlogkit

- Role : Sorbets de grenade : journal avec rotation et lecture rejouable pour la famille sorbet, acteur direct du volet 264.
- D : sorbetgatekit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec retention parametree.

### 26377 sorbetpickkit

- Role : Sorbets de grenade : echantillonneur selectif pondere pour la famille sorbet, acteur direct du volet 264.
- D : sorbetlogkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec poids ajustables.

### 26378 sorbetfoldkit

- Role : Sorbets de grenade : pliage de cas identiques avec consommation pour la famille sorbet, acteur direct du volet 264.
- D : sorbetpickkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec prises finies.

### 26379 sorbetmarkkit

- Role : Sorbets de grenade : marqueur et recherche rapide par empreinte pour la famille sorbet, acteur direct du volet 264.
- D : sorbetfoldkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec empreintes stables.

### 26380 sorbetguardkit

- Role : Sorbets de grenade : sentinelle a seuils avec reprise mesuree pour la famille sorbet, acteur direct du volet 264.
- D : sorbetmarkkit, sellerieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sorbet gagne un mode differentiel avec escalation encadree.

## Lot 2638 (Souches de genealogie) (monolithes 26381 a 26390) —

### 26381 souchedrillkit

- Role : Souches de genealogie : exercice complet de bout en bout avec rapport pour la famille souche, acteur direct du volet 264.
- D : learningkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec scenarios tournes.

### 26382 soucheplankkit

- Role : Souches de genealogie : cadre de resultats planifies et revus pour la famille souche, acteur direct du volet 264.
- D : souchedrillkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec jalons coches.

### 26383 souchesealkit

- Role : Souches de genealogie : registre canonique signe pour la famille souche, acteur direct du volet 264.
- D : soucheplankkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec signature locale.

### 26384 souchegatekit

- Role : Souches de genealogie : porte d acces avec erreurs explicites et reprise a la barre pour la famille souche, acteur direct du volet 264.
- D : souchesealkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec permissions explicites.

### 26385 souchelogkit

- Role : Souches de genealogie : journal avec rotation et lecture rejouable pour la famille souche, acteur direct du volet 264.
- D : souchegatekit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec retention parametree.

### 26386 souchepickkit

- Role : Souches de genealogie : echantillonneur selectif pondere pour la famille souche, acteur direct du volet 264.
- D : souchelogkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec poids ajustables.

### 26387 souchefoldkit

- Role : Souches de genealogie : pliage de cas identiques avec consommation pour la famille souche, acteur direct du volet 264.
- D : souchepickkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec prises finies.

### 26388 souchemarkkit

- Role : Souches de genealogie : marqueur et recherche rapide par empreinte pour la famille souche, acteur direct du volet 264.
- D : souchefoldkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec empreintes stables.

### 26389 soucheguardkit

- Role : Souches de genealogie : sentinelle a seuils avec reprise mesuree pour la famille souche, acteur direct du volet 264.
- D : souchemarkkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec escalation encadree.

### 26390 soucheledgerkit

- Role : Souches de genealogie : etat des evenements horodate pour la famille souche, acteur direct du volet 264.
- D : soucheguardkit, selvaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille souche gagne un mode differentiel avec export nettoye.

## Lot 2639 (Soufflets de forgeron) (monolithes 26391 a 26400) —

### 26391 souffletplankkit

- Role : Soufflets de forgeron : cadre de resultats planifies et revus pour la famille soufflet, acteur direct du volet 264.
- D : learningkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec jalons coches.

### 26392 souffletsealkit

- Role : Soufflets de forgeron : registre canonique signe pour la famille soufflet, acteur direct du volet 264.
- D : souffletplankkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec signature locale.

### 26393 souffletgatekit

- Role : Soufflets de forgeron : porte d acces avec erreurs explicites et reprise a la barre pour la famille soufflet, acteur direct du volet 264.
- D : souffletsealkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec permissions explicites.

### 26394 souffletlogkit

- Role : Soufflets de forgeron : journal avec rotation et lecture rejouable pour la famille soufflet, acteur direct du volet 264.
- D : souffletgatekit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec retention parametree.

### 26395 souffletpickkit

- Role : Soufflets de forgeron : echantillonneur selectif pondere pour la famille soufflet, acteur direct du volet 264.
- D : souffletlogkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec poids ajustables.

### 26396 souffletfoldkit

- Role : Soufflets de forgeron : pliage de cas identiques avec consommation pour la famille soufflet, acteur direct du volet 264.
- D : souffletpickkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec prises finies.

### 26397 souffletmarkkit

- Role : Soufflets de forgeron : marqueur et recherche rapide par empreinte pour la famille soufflet, acteur direct du volet 264.
- D : souffletfoldkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec empreintes stables.

### 26398 souffletguardkit

- Role : Soufflets de forgeron : sentinelle a seuils avec reprise mesuree pour la famille soufflet, acteur direct du volet 264.
- D : souffletmarkkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec escalation encadree.

### 26399 souffletledgerkit

- Role : Soufflets de forgeron : etat des evenements horodate pour la famille soufflet, acteur direct du volet 264.
- D : souffletguardkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec export nettoye.

### 26400 souffletdrillkit

- Role : Soufflets de forgeron : exercice complet de bout en bout avec rapport pour la famille soufflet, acteur direct du volet 264.
- D : souffletledgerkit, sentierdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille soufflet gagne un mode differentiel avec scenarios tournes.  
Fin du volet 264 (26301 a 26400).