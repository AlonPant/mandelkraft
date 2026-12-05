# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 290 (28901 a 29000)

Volet 290 : 100 monolithes numerotes de 28901 a 29000, dependances et noms verifies mecaniquement contre les volets 1 a 289 (volets 1 a 289), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 289, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 29000.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 289 issus des canvases livres, ranges de 2890 a 2900 avec rappel des volets 1 a 289 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

lambrequin|Lambrequins de porte fenetres  
laminoir|Laminoirs de bande  
lemming|Lemmings de toundra de migration  
leopard|Leopards de clause  
levure|Levures de levain  
libellule|Libellules de roseliere  
libraire|Libraires de etalage de rue  
linceul|Linceuls de chambre mortuaire  
litchi|Litchis de corbeille de fruits  
lithium|Lithiums de pile de batterie

## Lot 2890 (Lambrequins de porte fenetres) (monolithes 28901 a 28910) —

### 28901 lambrequinsealkit

- Role : Lambrequins de porte fenetres : registre canonique signe pour la famille lambrequin, acteur direct du volet 290.
- D : learningkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec signature locale.

### 28902 lambrequingatekit

- Role : Lambrequins de porte fenetres : porte d acces avec erreurs explicites et reprise a la barre pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinsealkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec permissions explicites.

### 28903 lambrequinlogkit

- Role : Lambrequins de porte fenetres : journal avec rotation et lecture rejouable pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequingatekit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec retention parametree.

### 28904 lambrequinpickkit

- Role : Lambrequins de porte fenetres : echantillonneur selectif pondere pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinlogkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec poids ajustables.

### 28905 lambrequinfoldkit

- Role : Lambrequins de porte fenetres : pliage de cas identiques avec consommation pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinpickkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec prises finies.

### 28906 lambrequinmarkkit

- Role : Lambrequins de porte fenetres : marqueur et recherche rapide par empreinte pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinfoldkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec empreintes stables.

### 28907 lambrequinguardkit

- Role : Lambrequins de porte fenetres : sentinelle a seuils avec reprise mesuree pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinmarkkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec escalation encadree.

### 28908 lambrequinledgerkit

- Role : Lambrequins de porte fenetres : etat des evenements horodate pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinguardkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec export nettoye.

### 28909 lambrequindrillkit

- Role : Lambrequins de porte fenetres : exercice complet de bout en bout avec rapport pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequinledgerkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec scenarios tournes.

### 28910 lambrequinplankkit

- Role : Lambrequins de porte fenetres : cadre de resultats planifies et revus pour la famille lambrequin, acteur direct du volet 290.
- D : lambrequindrillkit, kaleidoscopeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lambrequin gagne un mode differentiel avec jalons coches.

## Lot 2891 (Laminoirs de bande) (monolithes 28911 a 28920) —

### 28911 laminoirgatekit

- Role : Laminoirs de bande : porte d acces avec erreurs explicites et reprise a la barre pour la famille laminoir, acteur direct du volet 290.
- D : learningkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec permissions explicites.

### 28912 laminoirlogkit

- Role : Laminoirs de bande : journal avec rotation et lecture rejouable pour la famille laminoir, acteur direct du volet 290.
- D : laminoirgatekit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec retention parametree.

### 28913 laminoirpickkit

- Role : Laminoirs de bande : echantillonneur selectif pondere pour la famille laminoir, acteur direct du volet 290.
- D : laminoirlogkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec poids ajustables.

### 28914 laminoirfoldkit

- Role : Laminoirs de bande : pliage de cas identiques avec consommation pour la famille laminoir, acteur direct du volet 290.
- D : laminoirpickkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec prises finies.

### 28915 laminoirmarkkit

- Role : Laminoirs de bande : marqueur et recherche rapide par empreinte pour la famille laminoir, acteur direct du volet 290.
- D : laminoirfoldkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec empreintes stables.

### 28916 laminoirguardkit

- Role : Laminoirs de bande : sentinelle a seuils avec reprise mesuree pour la famille laminoir, acteur direct du volet 290.
- D : laminoirmarkkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec escalation encadree.

### 28917 laminoirledgerkit

- Role : Laminoirs de bande : etat des evenements horodate pour la famille laminoir, acteur direct du volet 290.
- D : laminoirguardkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec export nettoye.

### 28918 laminoirdrillkit

- Role : Laminoirs de bande : exercice complet de bout en bout avec rapport pour la famille laminoir, acteur direct du volet 290.
- D : laminoirledgerkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec scenarios tournes.

### 28919 laminoirplankkit

- Role : Laminoirs de bande : cadre de resultats planifies et revus pour la famille laminoir, acteur direct du volet 290.
- D : laminoirdrillkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec jalons coches.

### 28920 laminoirsealkit

- Role : Laminoirs de bande : registre canonique signe pour la famille laminoir, acteur direct du volet 290.
- D : laminoirplankkit, kangourousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille laminoir gagne un mode differentiel avec signature locale.

## Lot 2892 (Lemmings de toundra de migration) (monolithes 28921 a 28930) —

### 28921 lemminglogkit

- Role : Lemmings de toundra de migration : journal avec rotation et lecture rejouable pour la famille lemming, acteur direct du volet 290.
- D : learningkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec retention parametree.

### 28922 lemmingpickkit

- Role : Lemmings de toundra de migration : echantillonneur selectif pondere pour la famille lemming, acteur direct du volet 290.
- D : lemminglogkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec poids ajustables.

### 28923 lemmingfoldkit

- Role : Lemmings de toundra de migration : pliage de cas identiques avec consommation pour la famille lemming, acteur direct du volet 290.
- D : lemmingpickkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec prises finies.

### 28924 lemmingmarkkit

- Role : Lemmings de toundra de migration : marqueur et recherche rapide par empreinte pour la famille lemming, acteur direct du volet 290.
- D : lemmingfoldkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec empreintes stables.

### 28925 lemmingguardkit

- Role : Lemmings de toundra de migration : sentinelle a seuils avec reprise mesuree pour la famille lemming, acteur direct du volet 290.
- D : lemmingmarkkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec escalation encadree.

### 28926 lemmingledgerkit

- Role : Lemmings de toundra de migration : etat des evenements horodate pour la famille lemming, acteur direct du volet 290.
- D : lemmingguardkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec export nettoye.

### 28927 lemmingdrillkit

- Role : Lemmings de toundra de migration : exercice complet de bout en bout avec rapport pour la famille lemming, acteur direct du volet 290.
- D : lemmingledgerkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec scenarios tournes.

### 28928 lemmingplankkit

- Role : Lemmings de toundra de migration : cadre de resultats planifies et revus pour la famille lemming, acteur direct du volet 290.
- D : lemmingdrillkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec jalons coches.

### 28929 lemmingsealkit

- Role : Lemmings de toundra de migration : registre canonique signe pour la famille lemming, acteur direct du volet 290.
- D : lemmingplankkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec signature locale.

### 28930 lemminggatekit

- Role : Lemmings de toundra de migration : porte d acces avec erreurs explicites et reprise a la barre pour la famille lemming, acteur direct du volet 290.
- D : lemmingsealkit, kapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lemming gagne un mode differentiel avec permissions explicites.

## Lot 2893 (Leopards de clause) (monolithes 28931 a 28940) —

### 28931 leopardpickkit

- Role : Leopards de clause : echantillonneur selectif pondere pour la famille leopard, acteur direct du volet 290.
- D : learningkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec poids ajustables.

### 28932 leopardfoldkit

- Role : Leopards de clause : pliage de cas identiques avec consommation pour la famille leopard, acteur direct du volet 290.
- D : leopardpickkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec prises finies.

### 28933 leopardmarkkit

- Role : Leopards de clause : marqueur et recherche rapide par empreinte pour la famille leopard, acteur direct du volet 290.
- D : leopardfoldkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec empreintes stables.

### 28934 leopardguardkit

- Role : Leopards de clause : sentinelle a seuils avec reprise mesuree pour la famille leopard, acteur direct du volet 290.
- D : leopardmarkkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec escalation encadree.

### 28935 leopardledgerkit

- Role : Leopards de clause : etat des evenements horodate pour la famille leopard, acteur direct du volet 290.
- D : leopardguardkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec export nettoye.

### 28936 leoparddrillkit

- Role : Leopards de clause : exercice complet de bout en bout avec rapport pour la famille leopard, acteur direct du volet 290.
- D : leopardledgerkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec scenarios tournes.

### 28937 leopardplankkit

- Role : Leopards de clause : cadre de resultats planifies et revus pour la famille leopard, acteur direct du volet 290.
- D : leoparddrillkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec jalons coches.

### 28938 leopardsealkit

- Role : Leopards de clause : registre canonique signe pour la famille leopard, acteur direct du volet 290.
- D : leopardplankkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec signature locale.

### 28939 leopardgatekit

- Role : Leopards de clause : porte d acces avec erreurs explicites et reprise a la barre pour la famille leopard, acteur direct du volet 290.
- D : leopardsealkit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec permissions explicites.

### 28940 leopardlogkit

- Role : Leopards de clause : journal avec rotation et lecture rejouable pour la famille leopard, acteur direct du volet 290.
- D : leopardgatekit, karmalogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille leopard gagne un mode differentiel avec retention parametree.

## Lot 2894 (Levures de levain) (monolithes 28941 a 28950) —

### 28941 levurefoldkit

- Role : Levures de levain : pliage de cas identiques avec consommation pour la famille levure, acteur direct du volet 290.
- D : learningkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec prises finies.

### 28942 levuremarkkit

- Role : Levures de levain : marqueur et recherche rapide par empreinte pour la famille levure, acteur direct du volet 290.
- D : levurefoldkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec empreintes stables.

### 28943 levureguardkit

- Role : Levures de levain : sentinelle a seuils avec reprise mesuree pour la famille levure, acteur direct du volet 290.
- D : levuremarkkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec escalation encadree.

### 28944 levureledgerkit

- Role : Levures de levain : etat des evenements horodate pour la famille levure, acteur direct du volet 290.
- D : levureguardkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec export nettoye.

### 28945 levuredrillkit

- Role : Levures de levain : exercice complet de bout en bout avec rapport pour la famille levure, acteur direct du volet 290.
- D : levureledgerkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec scenarios tournes.

### 28946 levureplankkit

- Role : Levures de levain : cadre de resultats planifies et revus pour la famille levure, acteur direct du volet 290.
- D : levuredrillkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec jalons coches.

### 28947 levuresealkit

- Role : Levures de levain : registre canonique signe pour la famille levure, acteur direct du volet 290.
- D : levureplankkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec signature locale.

### 28948 levuregatekit

- Role : Levures de levain : porte d acces avec erreurs explicites et reprise a la barre pour la famille levure, acteur direct du volet 290.
- D : levuresealkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec permissions explicites.

### 28949 levurelogkit

- Role : Levures de levain : journal avec rotation et lecture rejouable pour la famille levure, acteur direct du volet 290.
- D : levuregatekit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec retention parametree.

### 28950 levurepickkit

- Role : Levures de levain : echantillonneur selectif pondere pour la famille levure, acteur direct du volet 290.
- D : levurelogkit, ketchpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levure gagne un mode differentiel avec poids ajustables.

## Lot 2895 (Libellules de roseliere) (monolithes 28951 a 28960) —

### 28951 libellulemarkkit

- Role : Libellules de roseliere : marqueur et recherche rapide par empreinte pour la famille libellule, acteur direct du volet 290.
- D : learningkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec empreintes stables.

### 28952 libelluleguardkit

- Role : Libellules de roseliere : sentinelle a seuils avec reprise mesuree pour la famille libellule, acteur direct du volet 290.
- D : libellulemarkkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec escalation encadree.

### 28953 libelluleledgerkit

- Role : Libellules de roseliere : etat des evenements horodate pour la famille libellule, acteur direct du volet 290.
- D : libelluleguardkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec export nettoye.

### 28954 libelluledrillkit

- Role : Libellules de roseliere : exercice complet de bout en bout avec rapport pour la famille libellule, acteur direct du volet 290.
- D : libelluleledgerkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec scenarios tournes.

### 28955 libelluleplankkit

- Role : Libellules de roseliere : cadre de resultats planifies et revus pour la famille libellule, acteur direct du volet 290.
- D : libelluledrillkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec jalons coches.

### 28956 libellulesealkit

- Role : Libellules de roseliere : registre canonique signe pour la famille libellule, acteur direct du volet 290.
- D : libelluleplankkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec signature locale.

### 28957 libellulegatekit

- Role : Libellules de roseliere : porte d acces avec erreurs explicites et reprise a la barre pour la famille libellule, acteur direct du volet 290.
- D : libellulesealkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec permissions explicites.

### 28958 libellulelogkit

- Role : Libellules de roseliere : journal avec rotation et lecture rejouable pour la famille libellule, acteur direct du volet 290.
- D : libellulegatekit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec retention parametree.

### 28959 libellulepickkit

- Role : Libellules de roseliere : echantillonneur selectif pondere pour la famille libellule, acteur direct du volet 290.
- D : libellulelogkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec poids ajustables.

### 28960 libellulefoldkit

- Role : Libellules de roseliere : pliage de cas identiques avec consommation pour la famille libellule, acteur direct du volet 290.
- D : libellulepickkit, kilofoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libellule gagne un mode differentiel avec prises finies.

## Lot 2896 (Libraires de etalage de rue) (monolithes 28961 a 28970) —

### 28961 libraireguardkit

- Role : Libraires de etalage de rue : sentinelle a seuils avec reprise mesuree pour la famille libraire, acteur direct du volet 290.
- D : learningkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec escalation encadree.

### 28962 libraireledgerkit

- Role : Libraires de etalage de rue : etat des evenements horodate pour la famille libraire, acteur direct du volet 290.
- D : libraireguardkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec export nettoye.

### 28963 librairedrillkit

- Role : Libraires de etalage de rue : exercice complet de bout en bout avec rapport pour la famille libraire, acteur direct du volet 290.
- D : libraireledgerkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec scenarios tournes.

### 28964 libraireplankkit

- Role : Libraires de etalage de rue : cadre de resultats planifies et revus pour la famille libraire, acteur direct du volet 290.
- D : librairedrillkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec jalons coches.

### 28965 librairesealkit

- Role : Libraires de etalage de rue : registre canonique signe pour la famille libraire, acteur direct du volet 290.
- D : libraireplankkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec signature locale.

### 28966 librairegatekit

- Role : Libraires de etalage de rue : porte d acces avec erreurs explicites et reprise a la barre pour la famille libraire, acteur direct du volet 290.
- D : librairesealkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec permissions explicites.

### 28967 librairelogkit

- Role : Libraires de etalage de rue : journal avec rotation et lecture rejouable pour la famille libraire, acteur direct du volet 290.
- D : librairegatekit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec retention parametree.

### 28968 librairepickkit

- Role : Libraires de etalage de rue : echantillonneur selectif pondere pour la famille libraire, acteur direct du volet 290.
- D : librairelogkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec poids ajustables.

### 28969 librairefoldkit

- Role : Libraires de etalage de rue : pliage de cas identiques avec consommation pour la famille libraire, acteur direct du volet 290.
- D : librairepickkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec prises finies.

### 28970 librairemarkkit

- Role : Libraires de etalage de rue : marqueur et recherche rapide par empreinte pour la famille libraire, acteur direct du volet 290.
- D : librairefoldkit, kiltmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille libraire gagne un mode differentiel avec empreintes stables.

## Lot 2897 (Linceuls de chambre mortuaire) (monolithes 28971 a 28980) —

### 28971 linceulledgerkit

- Role : Linceuls de chambre mortuaire : etat des evenements horodate pour la famille linceul, acteur direct du volet 290.
- D : learningkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec export nettoye.

### 28972 linceuldrillkit

- Role : Linceuls de chambre mortuaire : exercice complet de bout en bout avec rapport pour la famille linceul, acteur direct du volet 290.
- D : linceulledgerkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec scenarios tournes.

### 28973 linceulplankkit

- Role : Linceuls de chambre mortuaire : cadre de resultats planifies et revus pour la famille linceul, acteur direct du volet 290.
- D : linceuldrillkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec jalons coches.

### 28974 linceulsealkit

- Role : Linceuls de chambre mortuaire : registre canonique signe pour la famille linceul, acteur direct du volet 290.
- D : linceulplankkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec signature locale.

### 28975 linceulgatekit

- Role : Linceuls de chambre mortuaire : porte d acces avec erreurs explicites et reprise a la barre pour la famille linceul, acteur direct du volet 290.
- D : linceulsealkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec permissions explicites.

### 28976 linceullogkit

- Role : Linceuls de chambre mortuaire : journal avec rotation et lecture rejouable pour la famille linceul, acteur direct du volet 290.
- D : linceulgatekit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec retention parametree.

### 28977 linceulpickkit

- Role : Linceuls de chambre mortuaire : echantillonneur selectif pondere pour la famille linceul, acteur direct du volet 290.
- D : linceullogkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec poids ajustables.

### 28978 linceulfoldkit

- Role : Linceuls de chambre mortuaire : pliage de cas identiques avec consommation pour la famille linceul, acteur direct du volet 290.
- D : linceulpickkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec prises finies.

### 28979 linceulmarkkit

- Role : Linceuls de chambre mortuaire : marqueur et recherche rapide par empreinte pour la famille linceul, acteur direct du volet 290.
- D : linceulfoldkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec empreintes stables.

### 28980 linceulguardkit

- Role : Linceuls de chambre mortuaire : sentinelle a seuils avec reprise mesuree pour la famille linceul, acteur direct du volet 290.
- D : linceulmarkkit, kirschguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille linceul gagne un mode differentiel avec escalation encadree.

## Lot 2898 (Litchis de corbeille de fruits) (monolithes 28981 a 28990) —

### 28981 litchidrillkit

- Role : Litchis de corbeille de fruits : exercice complet de bout en bout avec rapport pour la famille litchi, acteur direct du volet 290.
- D : learningkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec scenarios tournes.

### 28982 litchiplankkit

- Role : Litchis de corbeille de fruits : cadre de resultats planifies et revus pour la famille litchi, acteur direct du volet 290.
- D : litchidrillkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec jalons coches.

### 28983 litchisealkit

- Role : Litchis de corbeille de fruits : registre canonique signe pour la famille litchi, acteur direct du volet 290.
- D : litchiplankkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec signature locale.

### 28984 litchigatekit

- Role : Litchis de corbeille de fruits : porte d acces avec erreurs explicites et reprise a la barre pour la famille litchi, acteur direct du volet 290.
- D : litchisealkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec permissions explicites.

### 28985 litchilogkit

- Role : Litchis de corbeille de fruits : journal avec rotation et lecture rejouable pour la famille litchi, acteur direct du volet 290.
- D : litchigatekit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec retention parametree.

### 28986 litchipickkit

- Role : Litchis de corbeille de fruits : echantillonneur selectif pondere pour la famille litchi, acteur direct du volet 290.
- D : litchilogkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec poids ajustables.

### 28987 litchifoldkit

- Role : Litchis de corbeille de fruits : pliage de cas identiques avec consommation pour la famille litchi, acteur direct du volet 290.
- D : litchipickkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec prises finies.

### 28988 litchimarkkit

- Role : Litchis de corbeille de fruits : marqueur et recherche rapide par empreinte pour la famille litchi, acteur direct du volet 290.
- D : litchifoldkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec empreintes stables.

### 28989 litchiguardkit

- Role : Litchis de corbeille de fruits : sentinelle a seuils avec reprise mesuree pour la famille litchi, acteur direct du volet 290.
- D : litchimarkkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec escalation encadree.

### 28990 litchiledgerkit

- Role : Litchis de corbeille de fruits : etat des evenements horodate pour la famille litchi, acteur direct du volet 290.
- D : litchiguardkit, koalaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille litchi gagne un mode differentiel avec export nettoye.

## Lot 2899 (Lithiums de pile de batterie) (monolithes 28991 a 29000) —

### 28991 lithiumplankkit

- Role : Lithiums de pile de batterie : cadre de resultats planifies et revus pour la famille lithium, acteur direct du volet 290.
- D : learningkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec jalons coches.

### 28992 lithiumsealkit

- Role : Lithiums de pile de batterie : registre canonique signe pour la famille lithium, acteur direct du volet 290.
- D : lithiumplankkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec signature locale.

### 28993 lithiumgatekit

- Role : Lithiums de pile de batterie : porte d acces avec erreurs explicites et reprise a la barre pour la famille lithium, acteur direct du volet 290.
- D : lithiumsealkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec permissions explicites.

### 28994 lithiumlogkit

- Role : Lithiums de pile de batterie : journal avec rotation et lecture rejouable pour la famille lithium, acteur direct du volet 290.
- D : lithiumgatekit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec retention parametree.

### 28995 lithiumpickkit

- Role : Lithiums de pile de batterie : echantillonneur selectif pondere pour la famille lithium, acteur direct du volet 290.
- D : lithiumlogkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec poids ajustables.

### 28996 lithiumfoldkit

- Role : Lithiums de pile de batterie : pliage de cas identiques avec consommation pour la famille lithium, acteur direct du volet 290.
- D : lithiumpickkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec prises finies.

### 28997 lithiummarkkit

- Role : Lithiums de pile de batterie : marqueur et recherche rapide par empreinte pour la famille lithium, acteur direct du volet 290.
- D : lithiumfoldkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec empreintes stables.

### 28998 lithiumguardkit

- Role : Lithiums de pile de batterie : sentinelle a seuils avec reprise mesuree pour la famille lithium, acteur direct du volet 290.
- D : lithiummarkkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec escalation encadree.

### 28999 lithiumledgerkit

- Role : Lithiums de pile de batterie : etat des evenements horodate pour la famille lithium, acteur direct du volet 290.
- D : lithiumguardkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, levure, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec export nettoye.

### 29000 lithiumdrillkit

- Role : Lithiums de pile de batterie : exercice complet de bout en bout avec rapport pour la famille lithium, acteur direct du volet 290.
- D : lithiumledgerkit, krakendrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, levure, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lithium gagne un mode differentiel avec scenarios tournes.  
Fin du volet 290 (28901 a 29000).