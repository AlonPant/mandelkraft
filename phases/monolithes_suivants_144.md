# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 144 (14301 a 14400)

Volet 144 : 100 monolithes numerotes de 14301 a 14400, dependances et noms verifies mecaniquement contre les volets 1 a 143 (volets 1 a 143), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 143, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 14400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 143 issus des canvases livres, ranges de 1431 a 1440 avec rappel des volets 1 a 143 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

bergamote|Bergamotes de bascule  
bissap|Bissaps de portique  
boucage|Boucages de marbre  
bouleau|Bouleaux de chanvre  
bousier|Bousiers de domino  
buglosse|Buglosses de gradin  
cacao|Cacaos de fresque  
calament|Calaments de gabion  
cameline|Camelines de hauban  
capillaire|Capillaires de jabot

## Lot 1431 (Bergamotes de bascule) (monolithes 14301 a 14310) —

### 14301 bergamotesealkit

- Role : Bergamotes de bascule : registre canonique signe pour la famille bergamote, acteur direct du volet 144.
- D : learningkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec signature locale.

### 14302 bergamotegatekit

- Role : Bergamotes de bascule : porte d acces avec erreurs explicites et reprise a la barre pour la famille bergamote, acteur direct du volet 144.
- D : bergamotesealkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec permissions explicites.

### 14303 bergamotelogkit

- Role : Bergamotes de bascule : journal avec rotation et lecture rejouable pour la famille bergamote, acteur direct du volet 144.
- D : bergamotegatekit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec retention parametree.

### 14304 bergamotepickkit

- Role : Bergamotes de bascule : echantillonneur selectif pondere pour la famille bergamote, acteur direct du volet 144.
- D : bergamotelogkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec poids ajustables.

### 14305 bergamotefoldkit

- Role : Bergamotes de bascule : pliage de cas identiques avec consommation pour la famille bergamote, acteur direct du volet 144.
- D : bergamotepickkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec prises finies.

### 14306 bergamotemarkkit

- Role : Bergamotes de bascule : marqueur et recherche rapide par empreinte pour la famille bergamote, acteur direct du volet 144.
- D : bergamotefoldkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec empreintes stables.

### 14307 bergamoteguardkit

- Role : Bergamotes de bascule : sentinelle a seuils avec reprise mesuree pour la famille bergamote, acteur direct du volet 144.
- D : bergamotemarkkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec escalation encadree.

### 14308 bergamoteledgerkit

- Role : Bergamotes de bascule : etat des evenements horodate pour la famille bergamote, acteur direct du volet 144.
- D : bergamoteguardkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec export nettoye.

### 14309 bergamotedrillkit

- Role : Bergamotes de bascule : exercice complet de bout en bout avec rapport pour la famille bergamote, acteur direct du volet 144.
- D : bergamoteledgerkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec scenarios tournes.

### 14310 bergamoteplankkit

- Role : Bergamotes de bascule : cadre de resultats planifies et revus pour la famille bergamote, acteur direct du volet 144.
- D : bergamotedrillkit, arnicaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bergamote gagne un mode differentiel avec jalons coches.

## Lot 1432 (Bissaps de portique) (monolithes 14311 a 14320) —

### 14311 bissapgatekit

- Role : Bissaps de portique : porte d acces avec erreurs explicites et reprise a la barre pour la famille bissap, acteur direct du volet 144.
- D : learningkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec permissions explicites.

### 14312 bissaplogkit

- Role : Bissaps de portique : journal avec rotation et lecture rejouable pour la famille bissap, acteur direct du volet 144.
- D : bissapgatekit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec retention parametree.

### 14313 bissappickkit

- Role : Bissaps de portique : echantillonneur selectif pondere pour la famille bissap, acteur direct du volet 144.
- D : bissaplogkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec poids ajustables.

### 14314 bissapfoldkit

- Role : Bissaps de portique : pliage de cas identiques avec consommation pour la famille bissap, acteur direct du volet 144.
- D : bissappickkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec prises finies.

### 14315 bissapmarkkit

- Role : Bissaps de portique : marqueur et recherche rapide par empreinte pour la famille bissap, acteur direct du volet 144.
- D : bissapfoldkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec empreintes stables.

### 14316 bissapguardkit

- Role : Bissaps de portique : sentinelle a seuils avec reprise mesuree pour la famille bissap, acteur direct du volet 144.
- D : bissapmarkkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec escalation encadree.

### 14317 bissapledgerkit

- Role : Bissaps de portique : etat des evenements horodate pour la famille bissap, acteur direct du volet 144.
- D : bissapguardkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec export nettoye.

### 14318 bissapdrillkit

- Role : Bissaps de portique : exercice complet de bout en bout avec rapport pour la famille bissap, acteur direct du volet 144.
- D : bissapledgerkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec scenarios tournes.

### 14319 bissapplankkit

- Role : Bissaps de portique : cadre de resultats planifies et revus pour la famille bissap, acteur direct du volet 144.
- D : bissapdrillkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec jalons coches.

### 14320 bissapsealkit

- Role : Bissaps de portique : registre canonique signe pour la famille bissap, acteur direct du volet 144.
- D : bissapplankkit, arrosoirsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bissap gagne un mode differentiel avec signature locale.

## Lot 1433 (Boucages de marbre) (monolithes 14321 a 14330) —

### 14321 boucagelogkit

- Role : Boucages de marbre : journal avec rotation et lecture rejouable pour la famille boucage, acteur direct du volet 144.
- D : learningkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec retention parametree.

### 14322 boucagepickkit

- Role : Boucages de marbre : echantillonneur selectif pondere pour la famille boucage, acteur direct du volet 144.
- D : boucagelogkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec poids ajustables.

### 14323 boucagefoldkit

- Role : Boucages de marbre : pliage de cas identiques avec consommation pour la famille boucage, acteur direct du volet 144.
- D : boucagepickkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec prises finies.

### 14324 boucagemarkkit

- Role : Boucages de marbre : marqueur et recherche rapide par empreinte pour la famille boucage, acteur direct du volet 144.
- D : boucagefoldkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec empreintes stables.

### 14325 boucageguardkit

- Role : Boucages de marbre : sentinelle a seuils avec reprise mesuree pour la famille boucage, acteur direct du volet 144.
- D : boucagemarkkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec escalation encadree.

### 14326 boucageledgerkit

- Role : Boucages de marbre : etat des evenements horodate pour la famille boucage, acteur direct du volet 144.
- D : boucageguardkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec export nettoye.

### 14327 boucagedrillkit

- Role : Boucages de marbre : exercice complet de bout en bout avec rapport pour la famille boucage, acteur direct du volet 144.
- D : boucageledgerkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec scenarios tournes.

### 14328 boucageplankkit

- Role : Boucages de marbre : cadre de resultats planifies et revus pour la famille boucage, acteur direct du volet 144.
- D : boucagedrillkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec jalons coches.

### 14329 boucagesealkit

- Role : Boucages de marbre : registre canonique signe pour la famille boucage, acteur direct du volet 144.
- D : boucageplankkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec signature locale.

### 14330 boucagegatekit

- Role : Boucages de marbre : porte d acces avec erreurs explicites et reprise a la barre pour la famille boucage, acteur direct du volet 144.
- D : boucagesealkit, asphodelegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille boucage gagne un mode differentiel avec permissions explicites.

## Lot 1434 (Bouleaux de chanvre) (monolithes 14331 a 14340) —

### 14331 bouleaupickkit

- Role : Bouleaux de chanvre : echantillonneur selectif pondere pour la famille bouleau, acteur direct du volet 144.
- D : learningkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec poids ajustables.

### 14332 bouleaufoldkit

- Role : Bouleaux de chanvre : pliage de cas identiques avec consommation pour la famille bouleau, acteur direct du volet 144.
- D : bouleaupickkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec prises finies.

### 14333 bouleaumarkkit

- Role : Bouleaux de chanvre : marqueur et recherche rapide par empreinte pour la famille bouleau, acteur direct du volet 144.
- D : bouleaufoldkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec empreintes stables.

### 14334 bouleauguardkit

- Role : Bouleaux de chanvre : sentinelle a seuils avec reprise mesuree pour la famille bouleau, acteur direct du volet 144.
- D : bouleaumarkkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec escalation encadree.

### 14335 bouleauledgerkit

- Role : Bouleaux de chanvre : etat des evenements horodate pour la famille bouleau, acteur direct du volet 144.
- D : bouleauguardkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec export nettoye.

### 14336 bouleaudrillkit

- Role : Bouleaux de chanvre : exercice complet de bout en bout avec rapport pour la famille bouleau, acteur direct du volet 144.
- D : bouleauledgerkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec scenarios tournes.

### 14337 bouleauplankkit

- Role : Bouleaux de chanvre : cadre de resultats planifies et revus pour la famille bouleau, acteur direct du volet 144.
- D : bouleaudrillkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec jalons coches.

### 14338 bouleausealkit

- Role : Bouleaux de chanvre : registre canonique signe pour la famille bouleau, acteur direct du volet 144.
- D : bouleauplankkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec signature locale.

### 14339 bouleaugatekit

- Role : Bouleaux de chanvre : porte d acces avec erreurs explicites et reprise a la barre pour la famille bouleau, acteur direct du volet 144.
- D : bouleausealkit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec permissions explicites.

### 14340 bouleaulogkit

- Role : Bouleaux de chanvre : journal avec rotation et lecture rejouable pour la famille bouleau, acteur direct du volet 144.
- D : bouleaugatekit, assefetidelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bouleau gagne un mode differentiel avec retention parametree.

## Lot 1435 (Bousiers de domino) (monolithes 14341 a 14350) —

### 14341 bousierfoldkit

- Role : Bousiers de domino : pliage de cas identiques avec consommation pour la famille bousier, acteur direct du volet 144.
- D : learningkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec prises finies.

### 14342 bousiermarkkit

- Role : Bousiers de domino : marqueur et recherche rapide par empreinte pour la famille bousier, acteur direct du volet 144.
- D : bousierfoldkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec empreintes stables.

### 14343 bousierguardkit

- Role : Bousiers de domino : sentinelle a seuils avec reprise mesuree pour la famille bousier, acteur direct du volet 144.
- D : bousiermarkkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec escalation encadree.

### 14344 bousierledgerkit

- Role : Bousiers de domino : etat des evenements horodate pour la famille bousier, acteur direct du volet 144.
- D : bousierguardkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec export nettoye.

### 14345 bousierdrillkit

- Role : Bousiers de domino : exercice complet de bout en bout avec rapport pour la famille bousier, acteur direct du volet 144.
- D : bousierledgerkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec scenarios tournes.

### 14346 bousierplankkit

- Role : Bousiers de domino : cadre de resultats planifies et revus pour la famille bousier, acteur direct du volet 144.
- D : bousierdrillkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec jalons coches.

### 14347 bousiersealkit

- Role : Bousiers de domino : registre canonique signe pour la famille bousier, acteur direct du volet 144.
- D : bousierplankkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec signature locale.

### 14348 bousiergatekit

- Role : Bousiers de domino : porte d acces avec erreurs explicites et reprise a la barre pour la famille bousier, acteur direct du volet 144.
- D : bousiersealkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec permissions explicites.

### 14349 bousierlogkit

- Role : Bousiers de domino : journal avec rotation et lecture rejouable pour la famille bousier, acteur direct du volet 144.
- D : bousiergatekit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec retention parametree.

### 14350 bousierpickkit

- Role : Bousiers de domino : echantillonneur selectif pondere pour la famille bousier, acteur direct du volet 144.
- D : bousierlogkit, aubepinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bousier gagne un mode differentiel avec poids ajustables.

## Lot 1436 (Buglosses de gradin) (monolithes 14351 a 14360) —

### 14351 buglossemarkkit

- Role : Buglosses de gradin : marqueur et recherche rapide par empreinte pour la famille buglosse, acteur direct du volet 144.
- D : learningkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec empreintes stables.

### 14352 buglosseguardkit

- Role : Buglosses de gradin : sentinelle a seuils avec reprise mesuree pour la famille buglosse, acteur direct du volet 144.
- D : buglossemarkkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec escalation encadree.

### 14353 buglosseledgerkit

- Role : Buglosses de gradin : etat des evenements horodate pour la famille buglosse, acteur direct du volet 144.
- D : buglosseguardkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec export nettoye.

### 14354 buglossedrillkit

- Role : Buglosses de gradin : exercice complet de bout en bout avec rapport pour la famille buglosse, acteur direct du volet 144.
- D : buglosseledgerkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec scenarios tournes.

### 14355 buglosseplankkit

- Role : Buglosses de gradin : cadre de resultats planifies et revus pour la famille buglosse, acteur direct du volet 144.
- D : buglossedrillkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec jalons coches.

### 14356 buglossesealkit

- Role : Buglosses de gradin : registre canonique signe pour la famille buglosse, acteur direct du volet 144.
- D : buglosseplankkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec signature locale.

### 14357 buglossegatekit

- Role : Buglosses de gradin : porte d acces avec erreurs explicites et reprise a la barre pour la famille buglosse, acteur direct du volet 144.
- D : buglossesealkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec permissions explicites.

### 14358 buglosselogkit

- Role : Buglosses de gradin : journal avec rotation et lecture rejouable pour la famille buglosse, acteur direct du volet 144.
- D : buglossegatekit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec retention parametree.

### 14359 buglossepickkit

- Role : Buglosses de gradin : echantillonneur selectif pondere pour la famille buglosse, acteur direct du volet 144.
- D : buglosselogkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec poids ajustables.

### 14360 buglossefoldkit

- Role : Buglosses de gradin : pliage de cas identiques avec consommation pour la famille buglosse, acteur direct du volet 144.
- D : buglossepickkit, auronefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille buglosse gagne un mode differentiel avec prises finies.

## Lot 1437 (Cacaos de fresque) (monolithes 14361 a 14370) —

### 14361 cacaoguardkit

- Role : Cacaos de fresque : sentinelle a seuils avec reprise mesuree pour la famille cacao, acteur direct du volet 144.
- D : learningkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec escalation encadree.

### 14362 cacaoledgerkit

- Role : Cacaos de fresque : etat des evenements horodate pour la famille cacao, acteur direct du volet 144.
- D : cacaoguardkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec export nettoye.

### 14363 cacaodrillkit

- Role : Cacaos de fresque : exercice complet de bout en bout avec rapport pour la famille cacao, acteur direct du volet 144.
- D : cacaoledgerkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec scenarios tournes.

### 14364 cacaoplankkit

- Role : Cacaos de fresque : cadre de resultats planifies et revus pour la famille cacao, acteur direct du volet 144.
- D : cacaodrillkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec jalons coches.

### 14365 cacaosealkit

- Role : Cacaos de fresque : registre canonique signe pour la famille cacao, acteur direct du volet 144.
- D : cacaoplankkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec signature locale.

### 14366 cacaogatekit

- Role : Cacaos de fresque : porte d acces avec erreurs explicites et reprise a la barre pour la famille cacao, acteur direct du volet 144.
- D : cacaosealkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec permissions explicites.

### 14367 cacaologkit

- Role : Cacaos de fresque : journal avec rotation et lecture rejouable pour la famille cacao, acteur direct du volet 144.
- D : cacaogatekit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec retention parametree.

### 14368 cacaopickkit

- Role : Cacaos de fresque : echantillonneur selectif pondere pour la famille cacao, acteur direct du volet 144.
- D : cacaologkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec poids ajustables.

### 14369 cacaofoldkit

- Role : Cacaos de fresque : pliage de cas identiques avec consommation pour la famille cacao, acteur direct du volet 144.
- D : cacaopickkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec prises finies.

### 14370 cacaomarkkit

- Role : Cacaos de fresque : marqueur et recherche rapide par empreinte pour la famille cacao, acteur direct du volet 144.
- D : cacaofoldkit, avellanemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cacao gagne un mode differentiel avec empreintes stables.

## Lot 1438 (Calaments de gabion) (monolithes 14371 a 14380) —

### 14371 calamentledgerkit

- Role : Calaments de gabion : etat des evenements horodate pour la famille calament, acteur direct du volet 144.
- D : learningkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec export nettoye.

### 14372 calamentdrillkit

- Role : Calaments de gabion : exercice complet de bout en bout avec rapport pour la famille calament, acteur direct du volet 144.
- D : calamentledgerkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec scenarios tournes.

### 14373 calamentplankkit

- Role : Calaments de gabion : cadre de resultats planifies et revus pour la famille calament, acteur direct du volet 144.
- D : calamentdrillkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec jalons coches.

### 14374 calamentsealkit

- Role : Calaments de gabion : registre canonique signe pour la famille calament, acteur direct du volet 144.
- D : calamentplankkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec signature locale.

### 14375 calamentgatekit

- Role : Calaments de gabion : porte d acces avec erreurs explicites et reprise a la barre pour la famille calament, acteur direct du volet 144.
- D : calamentsealkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec permissions explicites.

### 14376 calamentlogkit

- Role : Calaments de gabion : journal avec rotation et lecture rejouable pour la famille calament, acteur direct du volet 144.
- D : calamentgatekit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec retention parametree.

### 14377 calamentpickkit

- Role : Calaments de gabion : echantillonneur selectif pondere pour la famille calament, acteur direct du volet 144.
- D : calamentlogkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec poids ajustables.

### 14378 calamentfoldkit

- Role : Calaments de gabion : pliage de cas identiques avec consommation pour la famille calament, acteur direct du volet 144.
- D : calamentpickkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec prises finies.

### 14379 calamentmarkkit

- Role : Calaments de gabion : marqueur et recherche rapide par empreinte pour la famille calament, acteur direct du volet 144.
- D : calamentfoldkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec empreintes stables.

### 14380 calamentguardkit

- Role : Calaments de gabion : sentinelle a seuils avec reprise mesuree pour la famille calament, acteur direct du volet 144.
- D : calamentmarkkit, badianeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calament gagne un mode differentiel avec escalation encadree.

## Lot 1439 (Camelines de hauban) (monolithes 14381 a 14390) —

### 14381 camelinedrillkit

- Role : Camelines de hauban : exercice complet de bout en bout avec rapport pour la famille cameline, acteur direct du volet 144.
- D : learningkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec scenarios tournes.

### 14382 camelineplankkit

- Role : Camelines de hauban : cadre de resultats planifies et revus pour la famille cameline, acteur direct du volet 144.
- D : camelinedrillkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec jalons coches.

### 14383 camelinesealkit

- Role : Camelines de hauban : registre canonique signe pour la famille cameline, acteur direct du volet 144.
- D : camelineplankkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec signature locale.

### 14384 camelinegatekit

- Role : Camelines de hauban : porte d acces avec erreurs explicites et reprise a la barre pour la famille cameline, acteur direct du volet 144.
- D : camelinesealkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec permissions explicites.

### 14385 camelinelogkit

- Role : Camelines de hauban : journal avec rotation et lecture rejouable pour la famille cameline, acteur direct du volet 144.
- D : camelinegatekit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec retention parametree.

### 14386 camelinepickkit

- Role : Camelines de hauban : echantillonneur selectif pondere pour la famille cameline, acteur direct du volet 144.
- D : camelinelogkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec poids ajustables.

### 14387 camelinefoldkit

- Role : Camelines de hauban : pliage de cas identiques avec consommation pour la famille cameline, acteur direct du volet 144.
- D : camelinepickkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec prises finies.

### 14388 camelinemarkkit

- Role : Camelines de hauban : marqueur et recherche rapide par empreinte pour la famille cameline, acteur direct du volet 144.
- D : camelinefoldkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec empreintes stables.

### 14389 camelineguardkit

- Role : Camelines de hauban : sentinelle a seuils avec reprise mesuree pour la famille cameline, acteur direct du volet 144.
- D : camelinemarkkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec escalation encadree.

### 14390 camelineledgerkit

- Role : Camelines de hauban : etat des evenements horodate pour la famille cameline, acteur direct du volet 144.
- D : camelineguardkit, bastringueledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cameline gagne un mode differentiel avec export nettoye.

## Lot 1440 (gouvernance bilan des 14400) (monolithes 14391 a 14400) —

### 14391 capillaireplankkit

- Role : gouvernance bilan des 14400 : cadre de resultats planifies et revus pour la famille capillaire, acteur direct du volet 144.
- D : learningkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec jalons coches.

### 14392 capillairesealkit

- Role : gouvernance bilan des 14400 : registre canonique signe pour la famille capillaire, acteur direct du volet 144.
- D : capillaireplankkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec signature locale.

### 14393 capillairegatekit

- Role : gouvernance bilan des 14400 : porte d acces avec erreurs explicites et reprise a la barre pour la famille capillaire, acteur direct du volet 144.
- D : capillairesealkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec permissions explicites.

### 14394 capillairelogkit

- Role : gouvernance bilan des 14400 : journal avec rotation et lecture rejouable pour la famille capillaire, acteur direct du volet 144.
- D : capillairegatekit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec retention parametree.

### 14395 capillairepickkit

- Role : gouvernance bilan des 14400 : echantillonneur selectif pondere pour la famille capillaire, acteur direct du volet 144.
- D : capillairelogkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec poids ajustables.

### 14396 capillairefoldkit

- Role : gouvernance bilan des 14400 : pliage de cas identiques avec consommation pour la famille capillaire, acteur direct du volet 144.
- D : capillairepickkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec prises finies.

### 14397 capillairemarkkit

- Role : gouvernance bilan des 14400 : marqueur et recherche rapide par empreinte pour la famille capillaire, acteur direct du volet 144.
- D : capillairefoldkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec empreintes stables.

### 14398 capillaireguardkit

- Role : gouvernance bilan des 14400 : sentinelle a seuils avec reprise mesuree pour la famille capillaire, acteur direct du volet 144.
- D : capillairemarkkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec escalation encadree.

### 14399 capillaireledgerkit

- Role : gouvernance bilan des 14400 : etat des evenements horodate pour la famille capillaire, acteur direct du volet 144.
- D : capillaireguardkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec export nettoye.

### 14400 capillairedrillkit

- Role : gouvernance bilan des 14400 : exercice complet de bout en bout avec rapport pour la famille capillaire, acteur direct du volet 144.
- D : capillaireledgerkit, benoitedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille capillaire gagne un mode differentiel avec scenarios tournes.  
Fin du volet 144 (14301 a 14400).