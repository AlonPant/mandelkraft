# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 235 (23401 a 23500)

Volet 235 : 100 monolithes numerotes de 23401 a 23500, dependances et noms verifies mecaniquement contre les volets 1 a 234 (volets 1 a 234), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 234, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 23500.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 234 issus des canvases livres, ranges de 2341 a 2350 avec rappel des volets 1 a 234 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

mecanicien|Mecaniciens de garage  
meche|Meches de tariere  
melon|Melons de sucrier  
memoire|Memoires de tampon  
menagere|Menageres de couvert  
meneau|Meneaux de croisee  
menestrel|Menestrels de troubadour  
mercenaire|Mercenaires de solde  
meridien|Meridiens de gnomon  
meslin|Meslins de mouture

## Lot 2341 (Mecaniciens de garage) (monolithes 23401 a 23410) —

### 23401 mecaniciensealkit

- Role : Mecaniciens de garage : registre canonique signe pour la famille mecanicien, acteur direct du volet 235.
- D : learningkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec signature locale.

### 23402 mecaniciengatekit

- Role : Mecaniciens de garage : porte d acces avec erreurs explicites et reprise a la barre pour la famille mecanicien, acteur direct du volet 235.
- D : mecaniciensealkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec permissions explicites.

### 23403 mecanicienlogkit

- Role : Mecaniciens de garage : journal avec rotation et lecture rejouable pour la famille mecanicien, acteur direct du volet 235.
- D : mecaniciengatekit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec retention parametree.

### 23404 mecanicienpickkit

- Role : Mecaniciens de garage : echantillonneur selectif pondere pour la famille mecanicien, acteur direct du volet 235.
- D : mecanicienlogkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec poids ajustables.

### 23405 mecanicienfoldkit

- Role : Mecaniciens de garage : pliage de cas identiques avec consommation pour la famille mecanicien, acteur direct du volet 235.
- D : mecanicienpickkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec prises finies.

### 23406 mecanicienmarkkit

- Role : Mecaniciens de garage : marqueur et recherche rapide par empreinte pour la famille mecanicien, acteur direct du volet 235.
- D : mecanicienfoldkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec empreintes stables.

### 23407 mecanicienguardkit

- Role : Mecaniciens de garage : sentinelle a seuils avec reprise mesuree pour la famille mecanicien, acteur direct du volet 235.
- D : mecanicienmarkkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec escalation encadree.

### 23408 mecanicienledgerkit

- Role : Mecaniciens de garage : etat des evenements horodate pour la famille mecanicien, acteur direct du volet 235.
- D : mecanicienguardkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec export nettoye.

### 23409 mecaniciendrillkit

- Role : Mecaniciens de garage : exercice complet de bout en bout avec rapport pour la famille mecanicien, acteur direct du volet 235.
- D : mecanicienledgerkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec scenarios tournes.

### 23410 mecanicienplankkit

- Role : Mecaniciens de garage : cadre de resultats planifies et revus pour la famille mecanicien, acteur direct du volet 235.
- D : mecaniciendrillkit, marquageplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mecanicien gagne un mode differentiel avec jalons coches.

## Lot 2342 (Meches de tariere) (monolithes 23411 a 23420) —

### 23411 mechegatekit

- Role : Meches de tariere : porte d acces avec erreurs explicites et reprise a la barre pour la famille meche, acteur direct du volet 235.
- D : learningkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec permissions explicites.

### 23412 mechelogkit

- Role : Meches de tariere : journal avec rotation et lecture rejouable pour la famille meche, acteur direct du volet 235.
- D : mechegatekit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec retention parametree.

### 23413 mechepickkit

- Role : Meches de tariere : echantillonneur selectif pondere pour la famille meche, acteur direct du volet 235.
- D : mechelogkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec poids ajustables.

### 23414 mechefoldkit

- Role : Meches de tariere : pliage de cas identiques avec consommation pour la famille meche, acteur direct du volet 235.
- D : mechepickkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec prises finies.

### 23415 mechemarkkit

- Role : Meches de tariere : marqueur et recherche rapide par empreinte pour la famille meche, acteur direct du volet 235.
- D : mechefoldkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec empreintes stables.

### 23416 mecheguardkit

- Role : Meches de tariere : sentinelle a seuils avec reprise mesuree pour la famille meche, acteur direct du volet 235.
- D : mechemarkkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec escalation encadree.

### 23417 mecheledgerkit

- Role : Meches de tariere : etat des evenements horodate pour la famille meche, acteur direct du volet 235.
- D : mecheguardkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec export nettoye.

### 23418 mechedrillkit

- Role : Meches de tariere : exercice complet de bout en bout avec rapport pour la famille meche, acteur direct du volet 235.
- D : mecheledgerkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec scenarios tournes.

### 23419 mecheplankkit

- Role : Meches de tariere : cadre de resultats planifies et revus pour la famille meche, acteur direct du volet 235.
- D : mechedrillkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec jalons coches.

### 23420 mechesealkit

- Role : Meches de tariere : registre canonique signe pour la famille meche, acteur direct du volet 235.
- D : mecheplankkit, marqueteriesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meche gagne un mode differentiel avec signature locale.

## Lot 2343 (Melons de sucrier) (monolithes 23421 a 23430) —

### 23421 melonlogkit

- Role : Melons de sucrier : journal avec rotation et lecture rejouable pour la famille melon, acteur direct du volet 235.
- D : learningkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec retention parametree.

### 23422 melonpickkit

- Role : Melons de sucrier : echantillonneur selectif pondere pour la famille melon, acteur direct du volet 235.
- D : melonlogkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec poids ajustables.

### 23423 melonfoldkit

- Role : Melons de sucrier : pliage de cas identiques avec consommation pour la famille melon, acteur direct du volet 235.
- D : melonpickkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec prises finies.

### 23424 melonmarkkit

- Role : Melons de sucrier : marqueur et recherche rapide par empreinte pour la famille melon, acteur direct du volet 235.
- D : melonfoldkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec empreintes stables.

### 23425 melonguardkit

- Role : Melons de sucrier : sentinelle a seuils avec reprise mesuree pour la famille melon, acteur direct du volet 235.
- D : melonmarkkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec escalation encadree.

### 23426 melonledgerkit

- Role : Melons de sucrier : etat des evenements horodate pour la famille melon, acteur direct du volet 235.
- D : melonguardkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec export nettoye.

### 23427 melondrillkit

- Role : Melons de sucrier : exercice complet de bout en bout avec rapport pour la famille melon, acteur direct du volet 235.
- D : melonledgerkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec scenarios tournes.

### 23428 melonplankkit

- Role : Melons de sucrier : cadre de resultats planifies et revus pour la famille melon, acteur direct du volet 235.
- D : melondrillkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec jalons coches.

### 23429 melonsealkit

- Role : Melons de sucrier : registre canonique signe pour la famille melon, acteur direct du volet 235.
- D : melonplankkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec signature locale.

### 23430 melongatekit

- Role : Melons de sucrier : porte d acces avec erreurs explicites et reprise a la barre pour la famille melon, acteur direct du volet 235.
- D : melonsealkit, marqueurgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille melon gagne un mode differentiel avec permissions explicites.

## Lot 2344 (Memoires de tampon) (monolithes 23431 a 23440) —

### 23431 memoirepickkit

- Role : Memoires de tampon : echantillonneur selectif pondere pour la famille memoire, acteur direct du volet 235.
- D : learningkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec poids ajustables.

### 23432 memoirefoldkit

- Role : Memoires de tampon : pliage de cas identiques avec consommation pour la famille memoire, acteur direct du volet 235.
- D : memoirepickkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec prises finies.

### 23433 memoiremarkkit

- Role : Memoires de tampon : marqueur et recherche rapide par empreinte pour la famille memoire, acteur direct du volet 235.
- D : memoirefoldkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec empreintes stables.

### 23434 memoireguardkit

- Role : Memoires de tampon : sentinelle a seuils avec reprise mesuree pour la famille memoire, acteur direct du volet 235.
- D : memoiremarkkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec escalation encadree.

### 23435 memoireledgerkit

- Role : Memoires de tampon : etat des evenements horodate pour la famille memoire, acteur direct du volet 235.
- D : memoireguardkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec export nettoye.

### 23436 memoiredrillkit

- Role : Memoires de tampon : exercice complet de bout en bout avec rapport pour la famille memoire, acteur direct du volet 235.
- D : memoireledgerkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec scenarios tournes.

### 23437 memoireplankkit

- Role : Memoires de tampon : cadre de resultats planifies et revus pour la famille memoire, acteur direct du volet 235.
- D : memoiredrillkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec jalons coches.

### 23438 memoiresealkit

- Role : Memoires de tampon : registre canonique signe pour la famille memoire, acteur direct du volet 235.
- D : memoireplankkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec signature locale.

### 23439 memoiregatekit

- Role : Memoires de tampon : porte d acces avec erreurs explicites et reprise a la barre pour la famille memoire, acteur direct du volet 235.
- D : memoiresealkit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec permissions explicites.

### 23440 memoirelogkit

- Role : Memoires de tampon : journal avec rotation et lecture rejouable pour la famille memoire, acteur direct du volet 235.
- D : memoiregatekit, marteaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille memoire gagne un mode differentiel avec retention parametree.

## Lot 2345 (Menageres de couvert) (monolithes 23441 a 23450) —

### 23441 menagerefoldkit

- Role : Menageres de couvert : pliage de cas identiques avec consommation pour la famille menagere, acteur direct du volet 235.
- D : learningkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec prises finies.

### 23442 menageremarkkit

- Role : Menageres de couvert : marqueur et recherche rapide par empreinte pour la famille menagere, acteur direct du volet 235.
- D : menagerefoldkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec empreintes stables.

### 23443 menagereguardkit

- Role : Menageres de couvert : sentinelle a seuils avec reprise mesuree pour la famille menagere, acteur direct du volet 235.
- D : menageremarkkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec escalation encadree.

### 23444 menagereledgerkit

- Role : Menageres de couvert : etat des evenements horodate pour la famille menagere, acteur direct du volet 235.
- D : menagereguardkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec export nettoye.

### 23445 menageredrillkit

- Role : Menageres de couvert : exercice complet de bout en bout avec rapport pour la famille menagere, acteur direct du volet 235.
- D : menagereledgerkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec scenarios tournes.

### 23446 menagereplankkit

- Role : Menageres de couvert : cadre de resultats planifies et revus pour la famille menagere, acteur direct du volet 235.
- D : menageredrillkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec jalons coches.

### 23447 menageresealkit

- Role : Menageres de couvert : registre canonique signe pour la famille menagere, acteur direct du volet 235.
- D : menagereplankkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec signature locale.

### 23448 menageregatekit

- Role : Menageres de couvert : porte d acces avec erreurs explicites et reprise a la barre pour la famille menagere, acteur direct du volet 235.
- D : menageresealkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec permissions explicites.

### 23449 menagerelogkit

- Role : Menageres de couvert : journal avec rotation et lecture rejouable pour la famille menagere, acteur direct du volet 235.
- D : menageregatekit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec retention parametree.

### 23450 menagerepickkit

- Role : Menageres de couvert : echantillonneur selectif pondere pour la famille menagere, acteur direct du volet 235.
- D : menagerelogkit, masquepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menagere gagne un mode differentiel avec poids ajustables.

## Lot 2346 (Meneaux de croisee) (monolithes 23451 a 23460) —

### 23451 meneaumarkkit

- Role : Meneaux de croisee : marqueur et recherche rapide par empreinte pour la famille meneau, acteur direct du volet 235.
- D : learningkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec empreintes stables.

### 23452 meneauguardkit

- Role : Meneaux de croisee : sentinelle a seuils avec reprise mesuree pour la famille meneau, acteur direct du volet 235.
- D : meneaumarkkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec escalation encadree.

### 23453 meneauledgerkit

- Role : Meneaux de croisee : etat des evenements horodate pour la famille meneau, acteur direct du volet 235.
- D : meneauguardkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec export nettoye.

### 23454 meneaudrillkit

- Role : Meneaux de croisee : exercice complet de bout en bout avec rapport pour la famille meneau, acteur direct du volet 235.
- D : meneauledgerkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec scenarios tournes.

### 23455 meneauplankkit

- Role : Meneaux de croisee : cadre de resultats planifies et revus pour la famille meneau, acteur direct du volet 235.
- D : meneaudrillkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec jalons coches.

### 23456 meneausealkit

- Role : Meneaux de croisee : registre canonique signe pour la famille meneau, acteur direct du volet 235.
- D : meneauplankkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec signature locale.

### 23457 meneaugatekit

- Role : Meneaux de croisee : porte d acces avec erreurs explicites et reprise a la barre pour la famille meneau, acteur direct du volet 235.
- D : meneausealkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec permissions explicites.

### 23458 meneaulogkit

- Role : Meneaux de croisee : journal avec rotation et lecture rejouable pour la famille meneau, acteur direct du volet 235.
- D : meneaugatekit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec retention parametree.

### 23459 meneaupickkit

- Role : Meneaux de croisee : echantillonneur selectif pondere pour la famille meneau, acteur direct du volet 235.
- D : meneaulogkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec poids ajustables.

### 23460 meneaufoldkit

- Role : Meneaux de croisee : pliage de cas identiques avec consommation pour la famille meneau, acteur direct du volet 235.
- D : meneaupickkit, massiffoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meneau gagne un mode differentiel avec prises finies.

## Lot 2347 (Menestrels de troubadour) (monolithes 23461 a 23470) —

### 23461 menestrelguardkit

- Role : Menestrels de troubadour : sentinelle a seuils avec reprise mesuree pour la famille menestrel, acteur direct du volet 235.
- D : learningkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec escalation encadree.

### 23462 menestrelledgerkit

- Role : Menestrels de troubadour : etat des evenements horodate pour la famille menestrel, acteur direct du volet 235.
- D : menestrelguardkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec export nettoye.

### 23463 menestreldrillkit

- Role : Menestrels de troubadour : exercice complet de bout en bout avec rapport pour la famille menestrel, acteur direct du volet 235.
- D : menestrelledgerkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec scenarios tournes.

### 23464 menestrelplankkit

- Role : Menestrels de troubadour : cadre de resultats planifies et revus pour la famille menestrel, acteur direct du volet 235.
- D : menestreldrillkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec jalons coches.

### 23465 menestrelsealkit

- Role : Menestrels de troubadour : registre canonique signe pour la famille menestrel, acteur direct du volet 235.
- D : menestrelplankkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec signature locale.

### 23466 menestrelgatekit

- Role : Menestrels de troubadour : porte d acces avec erreurs explicites et reprise a la barre pour la famille menestrel, acteur direct du volet 235.
- D : menestrelsealkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec permissions explicites.

### 23467 menestrellogkit

- Role : Menestrels de troubadour : journal avec rotation et lecture rejouable pour la famille menestrel, acteur direct du volet 235.
- D : menestrelgatekit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec retention parametree.

### 23468 menestrelpickkit

- Role : Menestrels de troubadour : echantillonneur selectif pondere pour la famille menestrel, acteur direct du volet 235.
- D : menestrellogkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec poids ajustables.

### 23469 menestrelfoldkit

- Role : Menestrels de troubadour : pliage de cas identiques avec consommation pour la famille menestrel, acteur direct du volet 235.
- D : menestrelpickkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec prises finies.

### 23470 menestrelmarkkit

- Role : Menestrels de troubadour : marqueur et recherche rapide par empreinte pour la famille menestrel, acteur direct du volet 235.
- D : menestrelfoldkit, mathematicienmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menestrel gagne un mode differentiel avec empreintes stables.

## Lot 2348 (Mercenaires de solde) (monolithes 23471 a 23480) —

### 23471 mercenaireledgerkit

- Role : Mercenaires de solde : etat des evenements horodate pour la famille mercenaire, acteur direct du volet 235.
- D : learningkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec export nettoye.

### 23472 mercenairedrillkit

- Role : Mercenaires de solde : exercice complet de bout en bout avec rapport pour la famille mercenaire, acteur direct du volet 235.
- D : mercenaireledgerkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec scenarios tournes.

### 23473 mercenaireplankkit

- Role : Mercenaires de solde : cadre de resultats planifies et revus pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairedrillkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec jalons coches.

### 23474 mercenairesealkit

- Role : Mercenaires de solde : registre canonique signe pour la famille mercenaire, acteur direct du volet 235.
- D : mercenaireplankkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec signature locale.

### 23475 mercenairegatekit

- Role : Mercenaires de solde : porte d acces avec erreurs explicites et reprise a la barre pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairesealkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec permissions explicites.

### 23476 mercenairelogkit

- Role : Mercenaires de solde : journal avec rotation et lecture rejouable pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairegatekit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec retention parametree.

### 23477 mercenairepickkit

- Role : Mercenaires de solde : echantillonneur selectif pondere pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairelogkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec poids ajustables.

### 23478 mercenairefoldkit

- Role : Mercenaires de solde : pliage de cas identiques avec consommation pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairepickkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec prises finies.

### 23479 mercenairemarkkit

- Role : Mercenaires de solde : marqueur et recherche rapide par empreinte pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairefoldkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec empreintes stables.

### 23480 mercenaireguardkit

- Role : Mercenaires de solde : sentinelle a seuils avec reprise mesuree pour la famille mercenaire, acteur direct du volet 235.
- D : mercenairemarkkit, matinguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mercenaire gagne un mode differentiel avec escalation encadree.

## Lot 2349 (Meridiens de gnomon) (monolithes 23481 a 23490) —

### 23481 meridiendrillkit

- Role : Meridiens de gnomon : exercice complet de bout en bout avec rapport pour la famille meridien, acteur direct du volet 235.
- D : learningkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec scenarios tournes.

### 23482 meridienplankkit

- Role : Meridiens de gnomon : cadre de resultats planifies et revus pour la famille meridien, acteur direct du volet 235.
- D : meridiendrillkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec jalons coches.

### 23483 meridiensealkit

- Role : Meridiens de gnomon : registre canonique signe pour la famille meridien, acteur direct du volet 235.
- D : meridienplankkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec signature locale.

### 23484 meridiengatekit

- Role : Meridiens de gnomon : porte d acces avec erreurs explicites et reprise a la barre pour la famille meridien, acteur direct du volet 235.
- D : meridiensealkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec permissions explicites.

### 23485 meridienlogkit

- Role : Meridiens de gnomon : journal avec rotation et lecture rejouable pour la famille meridien, acteur direct du volet 235.
- D : meridiengatekit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec retention parametree.

### 23486 meridienpickkit

- Role : Meridiens de gnomon : echantillonneur selectif pondere pour la famille meridien, acteur direct du volet 235.
- D : meridienlogkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec poids ajustables.

### 23487 meridienfoldkit

- Role : Meridiens de gnomon : pliage de cas identiques avec consommation pour la famille meridien, acteur direct du volet 235.
- D : meridienpickkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec prises finies.

### 23488 meridienmarkkit

- Role : Meridiens de gnomon : marqueur et recherche rapide par empreinte pour la famille meridien, acteur direct du volet 235.
- D : meridienfoldkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec empreintes stables.

### 23489 meridienguardkit

- Role : Meridiens de gnomon : sentinelle a seuils avec reprise mesuree pour la famille meridien, acteur direct du volet 235.
- D : meridienmarkkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec escalation encadree.

### 23490 meridienledgerkit

- Role : Meridiens de gnomon : etat des evenements horodate pour la famille meridien, acteur direct du volet 235.
- D : meridienguardkit, matriceledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meridien gagne un mode differentiel avec export nettoye.

## Lot 2350 (Meslins de mouture) (monolithes 23491 a 23500) —

### 23491 meslinplankkit

- Role : Meslins de mouture : cadre de resultats planifies et revus pour la famille meslin, acteur direct du volet 235.
- D : learningkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec jalons coches.

### 23492 meslinsealkit

- Role : Meslins de mouture : registre canonique signe pour la famille meslin, acteur direct du volet 235.
- D : meslinplankkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec signature locale.

### 23493 meslingatekit

- Role : Meslins de mouture : porte d acces avec erreurs explicites et reprise a la barre pour la famille meslin, acteur direct du volet 235.
- D : meslinsealkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec permissions explicites.

### 23494 meslinlogkit

- Role : Meslins de mouture : journal avec rotation et lecture rejouable pour la famille meslin, acteur direct du volet 235.
- D : meslingatekit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec retention parametree.

### 23495 meslinpickkit

- Role : Meslins de mouture : echantillonneur selectif pondere pour la famille meslin, acteur direct du volet 235.
- D : meslinlogkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec poids ajustables.

### 23496 meslinfoldkit

- Role : Meslins de mouture : pliage de cas identiques avec consommation pour la famille meslin, acteur direct du volet 235.
- D : meslinpickkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec prises finies.

### 23497 meslinmarkkit

- Role : Meslins de mouture : marqueur et recherche rapide par empreinte pour la famille meslin, acteur direct du volet 235.
- D : meslinfoldkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec empreintes stables.

### 23498 meslinguardkit

- Role : Meslins de mouture : sentinelle a seuils avec reprise mesuree pour la famille meslin, acteur direct du volet 235.
- D : meslinmarkkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec escalation encadree.

### 23499 meslinledgerkit

- Role : Meslins de mouture : etat des evenements horodate pour la famille meslin, acteur direct du volet 235.
- D : meslinguardkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec export nettoye.

### 23500 meslindrillkit

- Role : Meslins de mouture : exercice complet de bout en bout avec rapport pour la famille meslin, acteur direct du volet 235.
- D : meslinledgerkit, maturationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meslin gagne un mode differentiel avec scenarios tournes.  
Fin du volet 235 (23401 a 23500).