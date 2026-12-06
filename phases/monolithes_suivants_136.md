# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 136 (13501 a 13600)

Volet 136 : 100 monolithes numerotes de 13501 a 13600, dependances et noms verifies mecaniquement contre les volets 1 a 135 (volets 1 a 135), les precints dump et learningkit.
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.
Regles : la completion du volet exige la completion totale des volets 1 a 135, volet par volet, lot par lot, kit par kit.
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.
Regles : la completion du volet exige la completion totale avant bilan des 13600.
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 135 issus des canvases livres, ranges de 1351 a 1360 avec rappel des volets 1 a 135 et des precints dump.

## Createur de familles de themes (prefixe|theme) —
goudron|Goudrons de laque
goujon|Goujons de lavis
grenat|Grenats de lavoir
griffure|Griffures de liege
hellebore|Hellebores de lumiere
henne|Hennes de manteau
horde|Hordes de maquette
ibis|Ibis de marbre
iodure|Iodures de moire
iridium|Iridiums de molette

## Lot 1351 (Goudrons de laque) (monolithes 13501 a 13510) —
### 13501 goudronsealkit
- Role : Goudrons de laque : registre canonique signe pour la famille goudron, acteur direct du volet 136.
- D : learningkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec signature locale.
### 13502 goudrongatekit
- Role : Goudrons de laque : porte d acces avec erreurs explicites et reprise a la barre pour la famille goudron, acteur direct du volet 136.
- D : goudronsealkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec permissions explicites.
### 13503 goudronlogkit
- Role : Goudrons de laque : journal avec rotation et lecture rejouable pour la famille goudron, acteur direct du volet 136.
- D : goudrongatekit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec retention parametree.
### 13504 goudronpickkit
- Role : Goudrons de laque : echantillonneur selectif pondere pour la famille goudron, acteur direct du volet 136.
- D : goudronlogkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec poids ajustables.
### 13505 goudronfoldkit
- Role : Goudrons de laque : pliage de cas identiques avec consommation pour la famille goudron, acteur direct du volet 136.
- D : goudronpickkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec prises finies.
### 13506 goudronmarkkit
- Role : Goudrons de laque : marqueur et recherche rapide par empreinte pour la famille goudron, acteur direct du volet 136.
- D : goudronfoldkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec empreintes stables.
### 13507 goudronguardkit
- Role : Goudrons de laque : sentinelle a seuils avec reprise mesuree pour la famille goudron, acteur direct du volet 136.
- D : goudronmarkkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec escalation encadree.
### 13508 goudronledgerkit
- Role : Goudrons de laque : etat des evenements horodate pour la famille goudron, acteur direct du volet 136.
- D : goudronguardkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec export nettoye.
### 13509 goudrondrillkit
- Role : Goudrons de laque : exercice complet de bout en bout avec rapport pour la famille goudron, acteur direct du volet 136.
- D : goudronledgerkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec scenarios tournes.
### 13510 goudronplankkit
- Role : Goudrons de laque : cadre de resultats planifies et revus pour la famille goudron, acteur direct du volet 136.
- D : goudrondrillkit, flottageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goudron gagne un mode differentiel avec jalons coches.
## Lot 1352 (Goujons de lavis) (monolithes 13511 a 13520) —
### 13511 goujongatekit
- Role : Goujons de lavis : porte d acces avec erreurs explicites et reprise a la barre pour la famille goujon, acteur direct du volet 136.
- D : learningkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec permissions explicites.
### 13512 goujonlogkit
- Role : Goujons de lavis : journal avec rotation et lecture rejouable pour la famille goujon, acteur direct du volet 136.
- D : goujongatekit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec retention parametree.
### 13513 goujonpickkit
- Role : Goujons de lavis : echantillonneur selectif pondere pour la famille goujon, acteur direct du volet 136.
- D : goujonlogkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec poids ajustables.
### 13514 goujonfoldkit
- Role : Goujons de lavis : pliage de cas identiques avec consommation pour la famille goujon, acteur direct du volet 136.
- D : goujonpickkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec prises finies.
### 13515 goujonmarkkit
- Role : Goujons de lavis : marqueur et recherche rapide par empreinte pour la famille goujon, acteur direct du volet 136.
- D : goujonfoldkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec empreintes stables.
### 13516 goujonguardkit
- Role : Goujons de lavis : sentinelle a seuils avec reprise mesuree pour la famille goujon, acteur direct du volet 136.
- D : goujonmarkkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec escalation encadree.
### 13517 goujonledgerkit
- Role : Goujons de lavis : etat des evenements horodate pour la famille goujon, acteur direct du volet 136.
- D : goujonguardkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec export nettoye.
### 13518 goujondrillkit
- Role : Goujons de lavis : exercice complet de bout en bout avec rapport pour la famille goujon, acteur direct du volet 136.
- D : goujonledgerkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec scenarios tournes.
### 13519 goujonplankkit
- Role : Goujons de lavis : cadre de resultats planifies et revus pour la famille goujon, acteur direct du volet 136.
- D : goujondrillkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec jalons coches.
### 13520 goujonsealkit
- Role : Goujons de lavis : registre canonique signe pour la famille goujon, acteur direct du volet 136.
- D : goujonplankkit, frittesealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille goujon gagne un mode differentiel avec signature locale.
## Lot 1353 (Grenats de lavoir) (monolithes 13521 a 13530) —
### 13521 grenatlogkit
- Role : Grenats de lavoir : journal avec rotation et lecture rejouable pour la famille grenat, acteur direct du volet 136.
- D : learningkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec retention parametree.
### 13522 grenatpickkit
- Role : Grenats de lavoir : echantillonneur selectif pondere pour la famille grenat, acteur direct du volet 136.
- D : grenatlogkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec poids ajustables.
### 13523 grenatfoldkit
- Role : Grenats de lavoir : pliage de cas identiques avec consommation pour la famille grenat, acteur direct du volet 136.
- D : grenatpickkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec prises finies.
### 13524 grenatmarkkit
- Role : Grenats de lavoir : marqueur et recherche rapide par empreinte pour la famille grenat, acteur direct du volet 136.
- D : grenatfoldkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec empreintes stables.
### 13525 grenatguardkit
- Role : Grenats de lavoir : sentinelle a seuils avec reprise mesuree pour la famille grenat, acteur direct du volet 136.
- D : grenatmarkkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec escalation encadree.
### 13526 grenatledgerkit
- Role : Grenats de lavoir : etat des evenements horodate pour la famille grenat, acteur direct du volet 136.
- D : grenatguardkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec export nettoye.
### 13527 grenatdrillkit
- Role : Grenats de lavoir : exercice complet de bout en bout avec rapport pour la famille grenat, acteur direct du volet 136.
- D : grenatledgerkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec scenarios tournes.
### 13528 grenatplankkit
- Role : Grenats de lavoir : cadre de resultats planifies et revus pour la famille grenat, acteur direct du volet 136.
- D : grenatdrillkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec jalons coches.
### 13529 grenatsealkit
- Role : Grenats de lavoir : registre canonique signe pour la famille grenat, acteur direct du volet 136.
- D : grenatplankkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec signature locale.
### 13530 grenatgatekit
- Role : Grenats de lavoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille grenat, acteur direct du volet 136.
- D : grenatsealkit, gadouegatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grenat gagne un mode differentiel avec permissions explicites.
## Lot 1354 (Griffures de liege) (monolithes 13531 a 13540) —
### 13531 griffurepickkit
- Role : Griffures de liege : echantillonneur selectif pondere pour la famille griffure, acteur direct du volet 136.
- D : learningkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec poids ajustables.
### 13532 griffurefoldkit
- Role : Griffures de liege : pliage de cas identiques avec consommation pour la famille griffure, acteur direct du volet 136.
- D : griffurepickkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec prises finies.
### 13533 griffuremarkkit
- Role : Griffures de liege : marqueur et recherche rapide par empreinte pour la famille griffure, acteur direct du volet 136.
- D : griffurefoldkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec empreintes stables.
### 13534 griffureguardkit
- Role : Griffures de liege : sentinelle a seuils avec reprise mesuree pour la famille griffure, acteur direct du volet 136.
- D : griffuremarkkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec escalation encadree.
### 13535 griffureledgerkit
- Role : Griffures de liege : etat des evenements horodate pour la famille griffure, acteur direct du volet 136.
- D : griffureguardkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec export nettoye.
### 13536 griffuredrillkit
- Role : Griffures de liege : exercice complet de bout en bout avec rapport pour la famille griffure, acteur direct du volet 136.
- D : griffureledgerkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec scenarios tournes.
### 13537 griffureplankkit
- Role : Griffures de liege : cadre de resultats planifies et revus pour la famille griffure, acteur direct du volet 136.
- D : griffuredrillkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec jalons coches.
### 13538 griffuresealkit
- Role : Griffures de liege : registre canonique signe pour la famille griffure, acteur direct du volet 136.
- D : griffureplankkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec signature locale.
### 13539 griffuregatekit
- Role : Griffures de liege : porte d acces avec erreurs explicites et reprise a la barre pour la famille griffure, acteur direct du volet 136.
- D : griffuresealkit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec permissions explicites.
### 13540 griffurelogkit
- Role : Griffures de liege : journal avec rotation et lecture rejouable pour la famille griffure, acteur direct du volet 136.
- D : griffuregatekit, gaiaclogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille griffure gagne un mode differentiel avec retention parametree.
## Lot 1355 (Hellebores de lumiere) (monolithes 13541 a 13550) —
### 13541 helleborefoldkit
- Role : Hellebores de lumiere : pliage de cas identiques avec consommation pour la famille hellebore, acteur direct du volet 136.
- D : learningkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec prises finies.
### 13542 helleboremarkkit
- Role : Hellebores de lumiere : marqueur et recherche rapide par empreinte pour la famille hellebore, acteur direct du volet 136.
- D : helleborefoldkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec empreintes stables.
### 13543 helleboreguardkit
- Role : Hellebores de lumiere : sentinelle a seuils avec reprise mesuree pour la famille hellebore, acteur direct du volet 136.
- D : helleboremarkkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec escalation encadree.
### 13544 helleboreledgerkit
- Role : Hellebores de lumiere : etat des evenements horodate pour la famille hellebore, acteur direct du volet 136.
- D : helleboreguardkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec export nettoye.
### 13545 helleboredrillkit
- Role : Hellebores de lumiere : exercice complet de bout en bout avec rapport pour la famille hellebore, acteur direct du volet 136.
- D : helleboreledgerkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec scenarios tournes.
### 13546 helleboreplankkit
- Role : Hellebores de lumiere : cadre de resultats planifies et revus pour la famille hellebore, acteur direct du volet 136.
- D : helleboredrillkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec jalons coches.
### 13547 helleboresealkit
- Role : Hellebores de lumiere : registre canonique signe pour la famille hellebore, acteur direct du volet 136.
- D : helleboreplankkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec signature locale.
### 13548 helleboregatekit
- Role : Hellebores de lumiere : porte d acces avec erreurs explicites et reprise a la barre pour la famille hellebore, acteur direct du volet 136.
- D : helleboresealkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec permissions explicites.
### 13549 helleborelogkit
- Role : Hellebores de lumiere : journal avec rotation et lecture rejouable pour la famille hellebore, acteur direct du volet 136.
- D : helleboregatekit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec retention parametree.
### 13550 helleborepickkit
- Role : Hellebores de lumiere : echantillonneur selectif pondere pour la famille hellebore, acteur direct du volet 136.
- D : helleborelogkit, galbanumpickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hellebore gagne un mode differentiel avec poids ajustables.
## Lot 1356 (Hennes de manteau) (monolithes 13551 a 13560) —
### 13551 hennemarkkit
- Role : Hennes de manteau : marqueur et recherche rapide par empreinte pour la famille henne, acteur direct du volet 136.
- D : learningkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec empreintes stables.
### 13552 henneguardkit
- Role : Hennes de manteau : sentinelle a seuils avec reprise mesuree pour la famille henne, acteur direct du volet 136.
- D : hennemarkkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec escalation encadree.
### 13553 henneledgerkit
- Role : Hennes de manteau : etat des evenements horodate pour la famille henne, acteur direct du volet 136.
- D : henneguardkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec export nettoye.
### 13554 hennedrillkit
- Role : Hennes de manteau : exercice complet de bout en bout avec rapport pour la famille henne, acteur direct du volet 136.
- D : henneledgerkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec scenarios tournes.
### 13555 henneplankkit
- Role : Hennes de manteau : cadre de resultats planifies et revus pour la famille henne, acteur direct du volet 136.
- D : hennedrillkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec jalons coches.
### 13556 hennesealkit
- Role : Hennes de manteau : registre canonique signe pour la famille henne, acteur direct du volet 136.
- D : henneplankkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec signature locale.
### 13557 hennegatekit
- Role : Hennes de manteau : porte d acces avec erreurs explicites et reprise a la barre pour la famille henne, acteur direct du volet 136.
- D : hennesealkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec permissions explicites.
### 13558 hennelogkit
- Role : Hennes de manteau : journal avec rotation et lecture rejouable pour la famille henne, acteur direct du volet 136.
- D : hennegatekit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec retention parametree.
### 13559 hennepickkit
- Role : Hennes de manteau : echantillonneur selectif pondere pour la famille henne, acteur direct du volet 136.
- D : hennelogkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec poids ajustables.
### 13560 hennefoldkit
- Role : Hennes de manteau : pliage de cas identiques avec consommation pour la famille henne, acteur direct du volet 136.
- D : hennepickkit, galuchatfoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille henne gagne un mode differentiel avec prises finies.
## Lot 1357 (Hordes de maquette) (monolithes 13561 a 13570) —
### 13561 hordeguardkit
- Role : Hordes de maquette : sentinelle a seuils avec reprise mesuree pour la famille horde, acteur direct du volet 136.
- D : learningkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec escalation encadree.
### 13562 hordeledgerkit
- Role : Hordes de maquette : etat des evenements horodate pour la famille horde, acteur direct du volet 136.
- D : hordeguardkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec export nettoye.
### 13563 hordedrillkit
- Role : Hordes de maquette : exercice complet de bout en bout avec rapport pour la famille horde, acteur direct du volet 136.
- D : hordeledgerkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec scenarios tournes.
### 13564 hordeplankkit
- Role : Hordes de maquette : cadre de resultats planifies et revus pour la famille horde, acteur direct du volet 136.
- D : hordedrillkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec jalons coches.
### 13565 hordesealkit
- Role : Hordes de maquette : registre canonique signe pour la famille horde, acteur direct du volet 136.
- D : hordeplankkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec signature locale.
### 13566 hordegatekit
- Role : Hordes de maquette : porte d acces avec erreurs explicites et reprise a la barre pour la famille horde, acteur direct du volet 136.
- D : hordesealkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec permissions explicites.
### 13567 hordelogkit
- Role : Hordes de maquette : journal avec rotation et lecture rejouable pour la famille horde, acteur direct du volet 136.
- D : hordegatekit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec retention parametree.
### 13568 hordepickkit
- Role : Hordes de maquette : echantillonneur selectif pondere pour la famille horde, acteur direct du volet 136.
- D : hordelogkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec poids ajustables.
### 13569 hordefoldkit
- Role : Hordes de maquette : pliage de cas identiques avec consommation pour la famille horde, acteur direct du volet 136.
- D : hordepickkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec prises finies.
### 13570 hordemarkkit
- Role : Hordes de maquette : marqueur et recherche rapide par empreinte pour la famille horde, acteur direct du volet 136.
- D : hordefoldkit, gaudriolemarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille horde gagne un mode differentiel avec empreintes stables.
## Lot 1358 (Ibis de marbre) (monolithes 13571 a 13580) —
### 13571 ibisledgerkit
- Role : Ibis de marbre : etat des evenements horodate pour la famille ibis, acteur direct du volet 136.
- D : learningkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec export nettoye.
### 13572 ibisdrillkit
- Role : Ibis de marbre : exercice complet de bout en bout avec rapport pour la famille ibis, acteur direct du volet 136.
- D : ibisledgerkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec scenarios tournes.
### 13573 ibisplankkit
- Role : Ibis de marbre : cadre de resultats planifies et revus pour la famille ibis, acteur direct du volet 136.
- D : ibisdrillkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec jalons coches.
### 13574 ibissealkit
- Role : Ibis de marbre : registre canonique signe pour la famille ibis, acteur direct du volet 136.
- D : ibisplankkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec signature locale.
### 13575 ibisgatekit
- Role : Ibis de marbre : porte d acces avec erreurs explicites et reprise a la barre pour la famille ibis, acteur direct du volet 136.
- D : ibissealkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec permissions explicites.
### 13576 ibislogkit
- Role : Ibis de marbre : journal avec rotation et lecture rejouable pour la famille ibis, acteur direct du volet 136.
- D : ibisgatekit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec retention parametree.
### 13577 ibispickkit
- Role : Ibis de marbre : echantillonneur selectif pondere pour la famille ibis, acteur direct du volet 136.
- D : ibislogkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec poids ajustables.
### 13578 ibisfoldkit
- Role : Ibis de marbre : pliage de cas identiques avec consommation pour la famille ibis, acteur direct du volet 136.
- D : ibispickkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec prises finies.
### 13579 ibismarkkit
- Role : Ibis de marbre : marqueur et recherche rapide par empreinte pour la famille ibis, acteur direct du volet 136.
- D : ibisfoldkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec empreintes stables.
### 13580 ibisguardkit
- Role : Ibis de marbre : sentinelle a seuils avec reprise mesuree pour la famille ibis, acteur direct du volet 136.
- D : ibismarkkit, girofleguardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ibis gagne un mode differentiel avec escalation encadree.
## Lot 1359 (Iodures de moire) (monolithes 13581 a 13590) —
### 13581 ioduredrillkit
- Role : Iodures de moire : exercice complet de bout en bout avec rapport pour la famille iodure, acteur direct du volet 136.
- D : learningkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec scenarios tournes.
### 13582 iodureplankkit
- Role : Iodures de moire : cadre de resultats planifies et revus pour la famille iodure, acteur direct du volet 136.
- D : ioduredrillkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec jalons coches.
### 13583 ioduresealkit
- Role : Iodures de moire : registre canonique signe pour la famille iodure, acteur direct du volet 136.
- D : iodureplankkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec signature locale.
### 13584 ioduregatekit
- Role : Iodures de moire : porte d acces avec erreurs explicites et reprise a la barre pour la famille iodure, acteur direct du volet 136.
- D : ioduresealkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec permissions explicites.
### 13585 iodurelogkit
- Role : Iodures de moire : journal avec rotation et lecture rejouable pour la famille iodure, acteur direct du volet 136.
- D : ioduregatekit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec retention parametree.
### 13586 iodurepickkit
- Role : Iodures de moire : echantillonneur selectif pondere pour la famille iodure, acteur direct du volet 136.
- D : iodurelogkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec poids ajustables.
### 13587 iodurefoldkit
- Role : Iodures de moire : pliage de cas identiques avec consommation pour la famille iodure, acteur direct du volet 136.
- D : iodurepickkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec prises finies.
### 13588 ioduremarkkit
- Role : Iodures de moire : marqueur et recherche rapide par empreinte pour la famille iodure, acteur direct du volet 136.
- D : iodurefoldkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec empreintes stables.
### 13589 iodureguardkit
- Role : Iodures de moire : sentinelle a seuils avec reprise mesuree pour la famille iodure, acteur direct du volet 136.
- D : ioduremarkkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec escalation encadree.
### 13590 iodureledgerkit
- Role : Iodures de moire : etat des evenements horodate pour la famille iodure, acteur direct du volet 136.
- D : iodureguardkit, globigerineledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iodure gagne un mode differentiel avec export nettoye.
## Lot 1360 (gouvernance bilan des 13600) (monolithes 13591 a 13600) —
### 13591 iridiumplankkit
- Role : Iridiums de molette : cadre de resultats planifies et revus pour la famille iridium, acteur direct du volet 136.
- D : learningkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec jalons coches.
### 13592 iridiumsealkit
- Role : Iridiums de molette : registre canonique signe pour la famille iridium, acteur direct du volet 136.
- D : iridiumplankkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec signature locale.
### 13593 iridiumgatekit
- Role : Iridiums de molette : porte d acces avec erreurs explicites et reprise a la barre pour la famille iridium, acteur direct du volet 136.
- D : iridiumsealkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec permissions explicites.
### 13594 iridiumlogkit
- Role : Iridiums de molette : journal avec rotation et lecture rejouable pour la famille iridium, acteur direct du volet 136.
- D : iridiumgatekit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec retention parametree.
### 13595 iridiumpickkit
- Role : Iridiums de molette : echantillonneur selectif pondere pour la famille iridium, acteur direct du volet 136.
- D : iridiumlogkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec poids ajustables.
### 13596 iridiumfoldkit
- Role : Iridiums de molette : pliage de cas identiques avec consommation pour la famille iridium, acteur direct du volet 136.
- D : iridiumpickkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec prises finies.
### 13597 iridiummarkkit
- Role : Iridiums de molette : marqueur et recherche rapide par empreinte pour la famille iridium, acteur direct du volet 136.
- D : iridiumfoldkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec empreintes stables.
### 13598 iridiumguardkit
- Role : Iridiums de molette : sentinelle a seuils avec reprise mesuree pour la famille iridium, acteur direct du volet 136.
- D : iridiummarkkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec escalation encadree.
### 13599 iridiumledgerkit
- Role : Iridiums de molette : etat des evenements horodate pour la famille iridium, acteur direct du volet 136.
- D : iridiumguardkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec export nettoye.
### 13600 iridiumdrillkit
- Role : Iridiums de molette : exercice complet de bout en bout avec rapport pour la famille iridium, acteur direct du volet 136.
- D : iridiumledgerkit, goitredrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille iridium gagne un mode differentiel avec scenarios tournes.
Fin du volet 136 (13501 a 13600).