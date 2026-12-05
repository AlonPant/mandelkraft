# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 263 (26201 a 26300)

Volet 263 : 100 monolithes numerotes de 26201 a 26300, dependances et noms verifies mecaniquement contre les volets 1 a 262 (volets 1 a 262), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 262, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26300.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 262 issus des canvases livres, ranges de 2620 a 2630 avec rappel des volets 1 a 262 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

sauciere|Saucieres de buffet  
saumon|Saumons de fleuve  
savane|Savanes de baobab  
saveur|Saveurs de terroir  
savon|Savons de marseille  
scorie|Scories de haut fourneau  
scorpion|Scorpions de massif  
sellerie|Selleries de harnais  
selva|Selvas de canopee  
sentier|Sentiers de chamois

## Lot 2620 (Saucieres de buffet) (monolithes 26201 a 26210) —

### 26201 saucieresealkit

- Role : Saucieres de buffet : registre canonique signe pour la famille sauciere, acteur direct du volet 263.
- D : learningkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec signature locale.

### 26202 saucieregatekit

- Role : Saucieres de buffet : porte d acces avec erreurs explicites et reprise a la barre pour la famille sauciere, acteur direct du volet 263.
- D : saucieresealkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec permissions explicites.

### 26203 saucierelogkit

- Role : Saucieres de buffet : journal avec rotation et lecture rejouable pour la famille sauciere, acteur direct du volet 263.
- D : saucieregatekit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec retention parametree.

### 26204 saucierepickkit

- Role : Saucieres de buffet : echantillonneur selectif pondere pour la famille sauciere, acteur direct du volet 263.
- D : saucierelogkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec poids ajustables.

### 26205 saucierefoldkit

- Role : Saucieres de buffet : pliage de cas identiques avec consommation pour la famille sauciere, acteur direct du volet 263.
- D : saucierepickkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec prises finies.

### 26206 saucieremarkkit

- Role : Saucieres de buffet : marqueur et recherche rapide par empreinte pour la famille sauciere, acteur direct du volet 263.
- D : saucierefoldkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec empreintes stables.

### 26207 sauciereguardkit

- Role : Saucieres de buffet : sentinelle a seuils avec reprise mesuree pour la famille sauciere, acteur direct du volet 263.
- D : saucieremarkkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec escalation encadree.

### 26208 sauciereledgerkit

- Role : Saucieres de buffet : etat des evenements horodate pour la famille sauciere, acteur direct du volet 263.
- D : sauciereguardkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec export nettoye.

### 26209 saucieredrillkit

- Role : Saucieres de buffet : exercice complet de bout en bout avec rapport pour la famille sauciere, acteur direct du volet 263.
- D : sauciereledgerkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec scenarios tournes.

### 26210 sauciereplankkit

- Role : Saucieres de buffet : cadre de resultats planifies et revus pour la famille sauciere, acteur direct du volet 263.
- D : saucieredrillkit, sableplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sauciere gagne un mode differentiel avec jalons coches.

## Lot 2621 (Saumons de fleuve) (monolithes 26211 a 26220) —

### 26211 saumongatekit

- Role : Saumons de fleuve : porte d acces avec erreurs explicites et reprise a la barre pour la famille saumon, acteur direct du volet 263.
- D : learningkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec permissions explicites.

### 26212 saumonlogkit

- Role : Saumons de fleuve : journal avec rotation et lecture rejouable pour la famille saumon, acteur direct du volet 263.
- D : saumongatekit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec retention parametree.

### 26213 saumonpickkit

- Role : Saumons de fleuve : echantillonneur selectif pondere pour la famille saumon, acteur direct du volet 263.
- D : saumonlogkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec poids ajustables.

### 26214 saumonfoldkit

- Role : Saumons de fleuve : pliage de cas identiques avec consommation pour la famille saumon, acteur direct du volet 263.
- D : saumonpickkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec prises finies.

### 26215 saumonmarkkit

- Role : Saumons de fleuve : marqueur et recherche rapide par empreinte pour la famille saumon, acteur direct du volet 263.
- D : saumonfoldkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec empreintes stables.

### 26216 saumonguardkit

- Role : Saumons de fleuve : sentinelle a seuils avec reprise mesuree pour la famille saumon, acteur direct du volet 263.
- D : saumonmarkkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec escalation encadree.

### 26217 saumonledgerkit

- Role : Saumons de fleuve : etat des evenements horodate pour la famille saumon, acteur direct du volet 263.
- D : saumonguardkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec export nettoye.

### 26218 saumondrillkit

- Role : Saumons de fleuve : exercice complet de bout en bout avec rapport pour la famille saumon, acteur direct du volet 263.
- D : saumonledgerkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec scenarios tournes.

### 26219 saumonplankkit

- Role : Saumons de fleuve : cadre de resultats planifies et revus pour la famille saumon, acteur direct du volet 263.
- D : saumondrillkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec jalons coches.

### 26220 saumonsealkit

- Role : Saumons de fleuve : registre canonique signe pour la famille saumon, acteur direct du volet 263.
- D : saumonplankkit, sabliersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saumon gagne un mode differentiel avec signature locale.

## Lot 2622 (Savanes de baobab) (monolithes 26221 a 26230) —

### 26221 savanelogkit

- Role : Savanes de baobab : journal avec rotation et lecture rejouable pour la famille savane, acteur direct du volet 263.
- D : learningkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec retention parametree.

### 26222 savanepickkit

- Role : Savanes de baobab : echantillonneur selectif pondere pour la famille savane, acteur direct du volet 263.
- D : savanelogkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec poids ajustables.

### 26223 savanefoldkit

- Role : Savanes de baobab : pliage de cas identiques avec consommation pour la famille savane, acteur direct du volet 263.
- D : savanepickkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec prises finies.

### 26224 savanemarkkit

- Role : Savanes de baobab : marqueur et recherche rapide par empreinte pour la famille savane, acteur direct du volet 263.
- D : savanefoldkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec empreintes stables.

### 26225 savaneguardkit

- Role : Savanes de baobab : sentinelle a seuils avec reprise mesuree pour la famille savane, acteur direct du volet 263.
- D : savanemarkkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec escalation encadree.

### 26226 savaneledgerkit

- Role : Savanes de baobab : etat des evenements horodate pour la famille savane, acteur direct du volet 263.
- D : savaneguardkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec export nettoye.

### 26227 savanedrillkit

- Role : Savanes de baobab : exercice complet de bout en bout avec rapport pour la famille savane, acteur direct du volet 263.
- D : savaneledgerkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec scenarios tournes.

### 26228 savaneplankkit

- Role : Savanes de baobab : cadre de resultats planifies et revus pour la famille savane, acteur direct du volet 263.
- D : savanedrillkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec jalons coches.

### 26229 savanesealkit

- Role : Savanes de baobab : registre canonique signe pour la famille savane, acteur direct du volet 263.
- D : savaneplankkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec signature locale.

### 26230 savanegatekit

- Role : Savanes de baobab : porte d acces avec erreurs explicites et reprise a la barre pour la famille savane, acteur direct du volet 263.
- D : savanesealkit, sabotgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savane gagne un mode differentiel avec permissions explicites.

## Lot 2623 (Saveurs de terroir) (monolithes 26231 a 26240) —

### 26231 saveurpickkit

- Role : Saveurs de terroir : echantillonneur selectif pondere pour la famille saveur, acteur direct du volet 263.
- D : learningkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec poids ajustables.

### 26232 saveurfoldkit

- Role : Saveurs de terroir : pliage de cas identiques avec consommation pour la famille saveur, acteur direct du volet 263.
- D : saveurpickkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec prises finies.

### 26233 saveurmarkkit

- Role : Saveurs de terroir : marqueur et recherche rapide par empreinte pour la famille saveur, acteur direct du volet 263.
- D : saveurfoldkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec empreintes stables.

### 26234 saveurguardkit

- Role : Saveurs de terroir : sentinelle a seuils avec reprise mesuree pour la famille saveur, acteur direct du volet 263.
- D : saveurmarkkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec escalation encadree.

### 26235 saveurledgerkit

- Role : Saveurs de terroir : etat des evenements horodate pour la famille saveur, acteur direct du volet 263.
- D : saveurguardkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec export nettoye.

### 26236 saveurdrillkit

- Role : Saveurs de terroir : exercice complet de bout en bout avec rapport pour la famille saveur, acteur direct du volet 263.
- D : saveurledgerkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec scenarios tournes.

### 26237 saveurplankkit

- Role : Saveurs de terroir : cadre de resultats planifies et revus pour la famille saveur, acteur direct du volet 263.
- D : saveurdrillkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec jalons coches.

### 26238 saveursealkit

- Role : Saveurs de terroir : registre canonique signe pour la famille saveur, acteur direct du volet 263.
- D : saveurplankkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec signature locale.

### 26239 saveurgatekit

- Role : Saveurs de terroir : porte d acces avec erreurs explicites et reprise a la barre pour la famille saveur, acteur direct du volet 263.
- D : saveursealkit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec permissions explicites.

### 26240 saveurlogkit

- Role : Saveurs de terroir : journal avec rotation et lecture rejouable pour la famille saveur, acteur direct du volet 263.
- D : saveurgatekit, sachetlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille saveur gagne un mode differentiel avec retention parametree.

## Lot 2624 (Savons de marseille) (monolithes 26241 a 26250) —

### 26241 savonfoldkit

- Role : Savons de marseille : pliage de cas identiques avec consommation pour la famille savon, acteur direct du volet 263.
- D : learningkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec prises finies.

### 26242 savonmarkkit

- Role : Savons de marseille : marqueur et recherche rapide par empreinte pour la famille savon, acteur direct du volet 263.
- D : savonfoldkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec empreintes stables.

### 26243 savonguardkit

- Role : Savons de marseille : sentinelle a seuils avec reprise mesuree pour la famille savon, acteur direct du volet 263.
- D : savonmarkkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec escalation encadree.

### 26244 savonledgerkit

- Role : Savons de marseille : etat des evenements horodate pour la famille savon, acteur direct du volet 263.
- D : savonguardkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec export nettoye.

### 26245 savondrillkit

- Role : Savons de marseille : exercice complet de bout en bout avec rapport pour la famille savon, acteur direct du volet 263.
- D : savonledgerkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec scenarios tournes.

### 26246 savonplankkit

- Role : Savons de marseille : cadre de resultats planifies et revus pour la famille savon, acteur direct du volet 263.
- D : savondrillkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec jalons coches.

### 26247 savonsealkit

- Role : Savons de marseille : registre canonique signe pour la famille savon, acteur direct du volet 263.
- D : savonplankkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec signature locale.

### 26248 savongatekit

- Role : Savons de marseille : porte d acces avec erreurs explicites et reprise a la barre pour la famille savon, acteur direct du volet 263.
- D : savonsealkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec permissions explicites.

### 26249 savonlogkit

- Role : Savons de marseille : journal avec rotation et lecture rejouable pour la famille savon, acteur direct du volet 263.
- D : savongatekit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec retention parametree.

### 26250 savonpickkit

- Role : Savons de marseille : echantillonneur selectif pondere pour la famille savon, acteur direct du volet 263.
- D : savonlogkit, sampanpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille savon gagne un mode differentiel avec poids ajustables.

## Lot 2625 (Scories de haut fourneau) (monolithes 26251 a 26260) —

### 26251 scoriemarkkit

- Role : Scories de haut fourneau : marqueur et recherche rapide par empreinte pour la famille scorie, acteur direct du volet 263.
- D : learningkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec empreintes stables.

### 26252 scorieguardkit

- Role : Scories de haut fourneau : sentinelle a seuils avec reprise mesuree pour la famille scorie, acteur direct du volet 263.
- D : scoriemarkkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec escalation encadree.

### 26253 scorieledgerkit

- Role : Scories de haut fourneau : etat des evenements horodate pour la famille scorie, acteur direct du volet 263.
- D : scorieguardkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec export nettoye.

### 26254 scoriedrillkit

- Role : Scories de haut fourneau : exercice complet de bout en bout avec rapport pour la famille scorie, acteur direct du volet 263.
- D : scorieledgerkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec scenarios tournes.

### 26255 scorieplankkit

- Role : Scories de haut fourneau : cadre de resultats planifies et revus pour la famille scorie, acteur direct du volet 263.
- D : scoriedrillkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec jalons coches.

### 26256 scoriesealkit

- Role : Scories de haut fourneau : registre canonique signe pour la famille scorie, acteur direct du volet 263.
- D : scorieplankkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec signature locale.

### 26257 scoriegatekit

- Role : Scories de haut fourneau : porte d acces avec erreurs explicites et reprise a la barre pour la famille scorie, acteur direct du volet 263.
- D : scoriesealkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec permissions explicites.

### 26258 scorielogkit

- Role : Scories de haut fourneau : journal avec rotation et lecture rejouable pour la famille scorie, acteur direct du volet 263.
- D : scoriegatekit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec retention parametree.

### 26259 scoriepickkit

- Role : Scories de haut fourneau : echantillonneur selectif pondere pour la famille scorie, acteur direct du volet 263.
- D : scorielogkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec poids ajustables.

### 26260 scoriefoldkit

- Role : Scories de haut fourneau : pliage de cas identiques avec consommation pour la famille scorie, acteur direct du volet 263.
- D : scoriepickkit, sanglierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorie gagne un mode differentiel avec prises finies.

## Lot 2626 (Scorpions de massif) (monolithes 26261 a 26270) —

### 26261 scorpionguardkit

- Role : Scorpions de massif : sentinelle a seuils avec reprise mesuree pour la famille scorpion, acteur direct du volet 263.
- D : learningkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec escalation encadree.

### 26262 scorpionledgerkit

- Role : Scorpions de massif : etat des evenements horodate pour la famille scorpion, acteur direct du volet 263.
- D : scorpionguardkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec export nettoye.

### 26263 scorpiondrillkit

- Role : Scorpions de massif : exercice complet de bout en bout avec rapport pour la famille scorpion, acteur direct du volet 263.
- D : scorpionledgerkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec scenarios tournes.

### 26264 scorpionplankkit

- Role : Scorpions de massif : cadre de resultats planifies et revus pour la famille scorpion, acteur direct du volet 263.
- D : scorpiondrillkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec jalons coches.

### 26265 scorpionsealkit

- Role : Scorpions de massif : registre canonique signe pour la famille scorpion, acteur direct du volet 263.
- D : scorpionplankkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec signature locale.

### 26266 scorpiongatekit

- Role : Scorpions de massif : porte d acces avec erreurs explicites et reprise a la barre pour la famille scorpion, acteur direct du volet 263.
- D : scorpionsealkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec permissions explicites.

### 26267 scorpionlogkit

- Role : Scorpions de massif : journal avec rotation et lecture rejouable pour la famille scorpion, acteur direct du volet 263.
- D : scorpiongatekit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec retention parametree.

### 26268 scorpionpickkit

- Role : Scorpions de massif : echantillonneur selectif pondere pour la famille scorpion, acteur direct du volet 263.
- D : scorpionlogkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec poids ajustables.

### 26269 scorpionfoldkit

- Role : Scorpions de massif : pliage de cas identiques avec consommation pour la famille scorpion, acteur direct du volet 263.
- D : scorpionpickkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec prises finies.

### 26270 scorpionmarkkit

- Role : Scorpions de massif : marqueur et recherche rapide par empreinte pour la famille scorpion, acteur direct du volet 263.
- D : scorpionfoldkit, sapinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille scorpion gagne un mode differentiel avec empreintes stables.

## Lot 2627 (Selleries de harnais) (monolithes 26271 a 26280) —

### 26271 sellerieledgerkit

- Role : Selleries de harnais : etat des evenements horodate pour la famille sellerie, acteur direct du volet 263.
- D : learningkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec export nettoye.

### 26272 selleriedrillkit

- Role : Selleries de harnais : exercice complet de bout en bout avec rapport pour la famille sellerie, acteur direct du volet 263.
- D : sellerieledgerkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec scenarios tournes.

### 26273 sellerieplankkit

- Role : Selleries de harnais : cadre de resultats planifies et revus pour la famille sellerie, acteur direct du volet 263.
- D : selleriedrillkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec jalons coches.

### 26274 selleriesealkit

- Role : Selleries de harnais : registre canonique signe pour la famille sellerie, acteur direct du volet 263.
- D : sellerieplankkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec signature locale.

### 26275 selleriegatekit

- Role : Selleries de harnais : porte d acces avec erreurs explicites et reprise a la barre pour la famille sellerie, acteur direct du volet 263.
- D : selleriesealkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec permissions explicites.

### 26276 sellerielogkit

- Role : Selleries de harnais : journal avec rotation et lecture rejouable pour la famille sellerie, acteur direct du volet 263.
- D : selleriegatekit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec retention parametree.

### 26277 selleriepickkit

- Role : Selleries de harnais : echantillonneur selectif pondere pour la famille sellerie, acteur direct du volet 263.
- D : sellerielogkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec poids ajustables.

### 26278 selleriefoldkit

- Role : Selleries de harnais : pliage de cas identiques avec consommation pour la famille sellerie, acteur direct du volet 263.
- D : selleriepickkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec prises finies.

### 26279 selleriemarkkit

- Role : Selleries de harnais : marqueur et recherche rapide par empreinte pour la famille sellerie, acteur direct du volet 263.
- D : selleriefoldkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec empreintes stables.

### 26280 sellerieguardkit

- Role : Selleries de harnais : sentinelle a seuils avec reprise mesuree pour la famille sellerie, acteur direct du volet 263.
- D : selleriemarkkit, sarcophageguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sellerie gagne un mode differentiel avec escalation encadree.

## Lot 2628 (Selvas de canopee) (monolithes 26281 a 26290) —

### 26281 selvadrillkit

- Role : Selvas de canopee : exercice complet de bout en bout avec rapport pour la famille selva, acteur direct du volet 263.
- D : learningkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec scenarios tournes.

### 26282 selvaplankkit

- Role : Selvas de canopee : cadre de resultats planifies et revus pour la famille selva, acteur direct du volet 263.
- D : selvadrillkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec jalons coches.

### 26283 selvasealkit

- Role : Selvas de canopee : registre canonique signe pour la famille selva, acteur direct du volet 263.
- D : selvaplankkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec signature locale.

### 26284 selvagatekit

- Role : Selvas de canopee : porte d acces avec erreurs explicites et reprise a la barre pour la famille selva, acteur direct du volet 263.
- D : selvasealkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec permissions explicites.

### 26285 selvalogkit

- Role : Selvas de canopee : journal avec rotation et lecture rejouable pour la famille selva, acteur direct du volet 263.
- D : selvagatekit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec retention parametree.

### 26286 selvapickkit

- Role : Selvas de canopee : echantillonneur selectif pondere pour la famille selva, acteur direct du volet 263.
- D : selvalogkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec poids ajustables.

### 26287 selvafoldkit

- Role : Selvas de canopee : pliage de cas identiques avec consommation pour la famille selva, acteur direct du volet 263.
- D : selvapickkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec prises finies.

### 26288 selvamarkkit

- Role : Selvas de canopee : marqueur et recherche rapide par empreinte pour la famille selva, acteur direct du volet 263.
- D : selvafoldkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec empreintes stables.

### 26289 selvaguardkit

- Role : Selvas de canopee : sentinelle a seuils avec reprise mesuree pour la famille selva, acteur direct du volet 263.
- D : selvamarkkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec escalation encadree.

### 26290 selvaledgerkit

- Role : Selvas de canopee : etat des evenements horodate pour la famille selva, acteur direct du volet 263.
- D : selvaguardkit, sardineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille selva gagne un mode differentiel avec export nettoye.

## Lot 2629 (Sentiers de chamois) (monolithes 26291 a 26300) —

### 26291 sentierplankkit

- Role : Sentiers de chamois : cadre de resultats planifies et revus pour la famille sentier, acteur direct du volet 263.
- D : learningkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec jalons coches.

### 26292 sentiersealkit

- Role : Sentiers de chamois : registre canonique signe pour la famille sentier, acteur direct du volet 263.
- D : sentierplankkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec signature locale.

### 26293 sentiergatekit

- Role : Sentiers de chamois : porte d acces avec erreurs explicites et reprise a la barre pour la famille sentier, acteur direct du volet 263.
- D : sentiersealkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec permissions explicites.

### 26294 sentierlogkit

- Role : Sentiers de chamois : journal avec rotation et lecture rejouable pour la famille sentier, acteur direct du volet 263.
- D : sentiergatekit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec retention parametree.

### 26295 sentierpickkit

- Role : Sentiers de chamois : echantillonneur selectif pondere pour la famille sentier, acteur direct du volet 263.
- D : sentierlogkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec poids ajustables.

### 26296 sentierfoldkit

- Role : Sentiers de chamois : pliage de cas identiques avec consommation pour la famille sentier, acteur direct du volet 263.
- D : sentierpickkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec prises finies.

### 26297 sentiermarkkit

- Role : Sentiers de chamois : marqueur et recherche rapide par empreinte pour la famille sentier, acteur direct du volet 263.
- D : sentierfoldkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec empreintes stables.

### 26298 sentierguardkit

- Role : Sentiers de chamois : sentinelle a seuils avec reprise mesuree pour la famille sentier, acteur direct du volet 263.
- D : sentiermarkkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec escalation encadree.

### 26299 sentierledgerkit

- Role : Sentiers de chamois : etat des evenements horodate pour la famille sentier, acteur direct du volet 263.
- D : sentierguardkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec export nettoye.

### 26300 sentierdrillkit

- Role : Sentiers de chamois : exercice complet de bout en bout avec rapport pour la famille sentier, acteur direct du volet 263.
- D : sentierledgerkit, sarmentsdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sentier gagne un mode differentiel avec scenarios tournes.  
Fin du volet 263 (26201 a 26300).