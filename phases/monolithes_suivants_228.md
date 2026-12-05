# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 228 (22701 a 22800)

Volet 228 : 100 monolithes numerotes de 22701 a 22800, dependances et noms verifies mecaniquement contre les volets 1 a 227 (volets 1 a 227), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 227, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 22800.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 227 issus des canvases livres, ranges de 2271 a 2280 avec rappel des volets 1 a 227 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

loges|Loges de vestiaire  
longere|Longeres de tuile  
lorcha|Lorchas de jonque  
lorgnon|Lorgnons de binocle  
lotus|Lotus de bassin  
loustic|Loustics de blague  
louve|Louves de meute  
lucarne|Lucarnes de toit  
lunette|Lunettes de telescope  
lycee|Lycees de cantine

## Lot 2271 (Loges de vestiaire) (monolithes 22701 a 22710) —

### 22701 logessealkit

- Role : Loges de vestiaire : registre canonique signe pour la famille loges, acteur direct du volet 228.
- D : learningkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec signature locale.

### 22702 logesgatekit

- Role : Loges de vestiaire : porte d acces avec erreurs explicites et reprise a la barre pour la famille loges, acteur direct du volet 228.
- D : logessealkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec permissions explicites.

### 22703 logeslogkit

- Role : Loges de vestiaire : journal avec rotation et lecture rejouable pour la famille loges, acteur direct du volet 228.
- D : logesgatekit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec retention parametree.

### 22704 logespickkit

- Role : Loges de vestiaire : echantillonneur selectif pondere pour la famille loges, acteur direct du volet 228.
- D : logeslogkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec poids ajustables.

### 22705 logesfoldkit

- Role : Loges de vestiaire : pliage de cas identiques avec consommation pour la famille loges, acteur direct du volet 228.
- D : logespickkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec prises finies.

### 22706 logesmarkkit

- Role : Loges de vestiaire : marqueur et recherche rapide par empreinte pour la famille loges, acteur direct du volet 228.
- D : logesfoldkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec empreintes stables.

### 22707 logesguardkit

- Role : Loges de vestiaire : sentinelle a seuils avec reprise mesuree pour la famille loges, acteur direct du volet 228.
- D : logesmarkkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec escalation encadree.

### 22708 logesledgerkit

- Role : Loges de vestiaire : etat des evenements horodate pour la famille loges, acteur direct du volet 228.
- D : logesguardkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec export nettoye.

### 22709 logesdrillkit

- Role : Loges de vestiaire : exercice complet de bout en bout avec rapport pour la famille loges, acteur direct du volet 228.
- D : logesledgerkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec scenarios tournes.

### 22710 logesplankkit

- Role : Loges de vestiaire : cadre de resultats planifies et revus pour la famille loges, acteur direct du volet 228.
- D : logesdrillkit, limonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loges gagne un mode differentiel avec jalons coches.

## Lot 2272 (Longeres de tuile) (monolithes 22711 a 22720) —

### 22711 longeregatekit

- Role : Longeres de tuile : porte d acces avec erreurs explicites et reprise a la barre pour la famille longere, acteur direct du volet 228.
- D : learningkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec permissions explicites.

### 22712 longerelogkit

- Role : Longeres de tuile : journal avec rotation et lecture rejouable pour la famille longere, acteur direct du volet 228.
- D : longeregatekit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec retention parametree.

### 22713 longerepickkit

- Role : Longeres de tuile : echantillonneur selectif pondere pour la famille longere, acteur direct du volet 228.
- D : longerelogkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec poids ajustables.

### 22714 longerefoldkit

- Role : Longeres de tuile : pliage de cas identiques avec consommation pour la famille longere, acteur direct du volet 228.
- D : longerepickkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec prises finies.

### 22715 longeremarkkit

- Role : Longeres de tuile : marqueur et recherche rapide par empreinte pour la famille longere, acteur direct du volet 228.
- D : longerefoldkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec empreintes stables.

### 22716 longereguardkit

- Role : Longeres de tuile : sentinelle a seuils avec reprise mesuree pour la famille longere, acteur direct du volet 228.
- D : longeremarkkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec escalation encadree.

### 22717 longereledgerkit

- Role : Longeres de tuile : etat des evenements horodate pour la famille longere, acteur direct du volet 228.
- D : longereguardkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec export nettoye.

### 22718 longeredrillkit

- Role : Longeres de tuile : exercice complet de bout en bout avec rapport pour la famille longere, acteur direct du volet 228.
- D : longereledgerkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec scenarios tournes.

### 22719 longereplankkit

- Role : Longeres de tuile : cadre de resultats planifies et revus pour la famille longere, acteur direct du volet 228.
- D : longeredrillkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec jalons coches.

### 22720 longeresealkit

- Role : Longeres de tuile : registre canonique signe pour la famille longere, acteur direct du volet 228.
- D : longereplankkit, linteausealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille longere gagne un mode differentiel avec signature locale.

## Lot 2273 (Lorchas de jonque) (monolithes 22721 a 22730) —

### 22721 lorchalogkit

- Role : Lorchas de jonque : journal avec rotation et lecture rejouable pour la famille lorcha, acteur direct du volet 228.
- D : learningkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec retention parametree.

### 22722 lorchapickkit

- Role : Lorchas de jonque : echantillonneur selectif pondere pour la famille lorcha, acteur direct du volet 228.
- D : lorchalogkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec poids ajustables.

### 22723 lorchafoldkit

- Role : Lorchas de jonque : pliage de cas identiques avec consommation pour la famille lorcha, acteur direct du volet 228.
- D : lorchapickkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec prises finies.

### 22724 lorchamarkkit

- Role : Lorchas de jonque : marqueur et recherche rapide par empreinte pour la famille lorcha, acteur direct du volet 228.
- D : lorchafoldkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec empreintes stables.

### 22725 lorchaguardkit

- Role : Lorchas de jonque : sentinelle a seuils avec reprise mesuree pour la famille lorcha, acteur direct du volet 228.
- D : lorchamarkkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec escalation encadree.

### 22726 lorchaledgerkit

- Role : Lorchas de jonque : etat des evenements horodate pour la famille lorcha, acteur direct du volet 228.
- D : lorchaguardkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec export nettoye.

### 22727 lorchadrillkit

- Role : Lorchas de jonque : exercice complet de bout en bout avec rapport pour la famille lorcha, acteur direct du volet 228.
- D : lorchaledgerkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec scenarios tournes.

### 22728 lorchaplankkit

- Role : Lorchas de jonque : cadre de resultats planifies et revus pour la famille lorcha, acteur direct du volet 228.
- D : lorchadrillkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec jalons coches.

### 22729 lorchasealkit

- Role : Lorchas de jonque : registre canonique signe pour la famille lorcha, acteur direct du volet 228.
- D : lorchaplankkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec signature locale.

### 22730 lorchagatekit

- Role : Lorchas de jonque : porte d acces avec erreurs explicites et reprise a la barre pour la famille lorcha, acteur direct du volet 228.
- D : lorchasealkit, liquidegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorcha gagne un mode differentiel avec permissions explicites.

## Lot 2274 (Lorgnons de binocle) (monolithes 22731 a 22740) —

### 22731 lorgnonpickkit

- Role : Lorgnons de binocle : echantillonneur selectif pondere pour la famille lorgnon, acteur direct du volet 228.
- D : learningkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec poids ajustables.

### 22732 lorgnonfoldkit

- Role : Lorgnons de binocle : pliage de cas identiques avec consommation pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonpickkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec prises finies.

### 22733 lorgnonmarkkit

- Role : Lorgnons de binocle : marqueur et recherche rapide par empreinte pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonfoldkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec empreintes stables.

### 22734 lorgnonguardkit

- Role : Lorgnons de binocle : sentinelle a seuils avec reprise mesuree pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonmarkkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec escalation encadree.

### 22735 lorgnonledgerkit

- Role : Lorgnons de binocle : etat des evenements horodate pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonguardkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec export nettoye.

### 22736 lorgnondrillkit

- Role : Lorgnons de binocle : exercice complet de bout en bout avec rapport pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonledgerkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec scenarios tournes.

### 22737 lorgnonplankkit

- Role : Lorgnons de binocle : cadre de resultats planifies et revus pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnondrillkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec jalons coches.

### 22738 lorgnonsealkit

- Role : Lorgnons de binocle : registre canonique signe pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonplankkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec signature locale.

### 22739 lorgnongatekit

- Role : Lorgnons de binocle : porte d acces avec erreurs explicites et reprise a la barre pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnonsealkit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec permissions explicites.

### 22740 lorgnonlogkit

- Role : Lorgnons de binocle : journal avec rotation et lecture rejouable pour la famille lorgnon, acteur direct du volet 228.
- D : lorgnongatekit, lisierelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lorgnon gagne un mode differentiel avec retention parametree.

## Lot 2275 (Lotus de bassin) (monolithes 22741 a 22750) —

### 22741 lotusfoldkit

- Role : Lotus de bassin : pliage de cas identiques avec consommation pour la famille lotus, acteur direct du volet 228.
- D : learningkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec prises finies.

### 22742 lotusmarkkit

- Role : Lotus de bassin : marqueur et recherche rapide par empreinte pour la famille lotus, acteur direct du volet 228.
- D : lotusfoldkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec empreintes stables.

### 22743 lotusguardkit

- Role : Lotus de bassin : sentinelle a seuils avec reprise mesuree pour la famille lotus, acteur direct du volet 228.
- D : lotusmarkkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec escalation encadree.

### 22744 lotusledgerkit

- Role : Lotus de bassin : etat des evenements horodate pour la famille lotus, acteur direct du volet 228.
- D : lotusguardkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec export nettoye.

### 22745 lotusdrillkit

- Role : Lotus de bassin : exercice complet de bout en bout avec rapport pour la famille lotus, acteur direct du volet 228.
- D : lotusledgerkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec scenarios tournes.

### 22746 lotusplankkit

- Role : Lotus de bassin : cadre de resultats planifies et revus pour la famille lotus, acteur direct du volet 228.
- D : lotusdrillkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec jalons coches.

### 22747 lotussealkit

- Role : Lotus de bassin : registre canonique signe pour la famille lotus, acteur direct du volet 228.
- D : lotusplankkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec signature locale.

### 22748 lotusgatekit

- Role : Lotus de bassin : porte d acces avec erreurs explicites et reprise a la barre pour la famille lotus, acteur direct du volet 228.
- D : lotussealkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec permissions explicites.

### 22749 lotuslogkit

- Role : Lotus de bassin : journal avec rotation et lecture rejouable pour la famille lotus, acteur direct du volet 228.
- D : lotusgatekit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec retention parametree.

### 22750 lotuspickkit

- Role : Lotus de bassin : echantillonneur selectif pondere pour la famille lotus, acteur direct du volet 228.
- D : lotuslogkit, lissagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lotus gagne un mode differentiel avec poids ajustables.

## Lot 2276 (Loustics de blague) (monolithes 22751 a 22760) —

### 22751 lousticmarkkit

- Role : Loustics de blague : marqueur et recherche rapide par empreinte pour la famille loustic, acteur direct du volet 228.
- D : learningkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec empreintes stables.

### 22752 lousticguardkit

- Role : Loustics de blague : sentinelle a seuils avec reprise mesuree pour la famille loustic, acteur direct du volet 228.
- D : lousticmarkkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec escalation encadree.

### 22753 lousticledgerkit

- Role : Loustics de blague : etat des evenements horodate pour la famille loustic, acteur direct du volet 228.
- D : lousticguardkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec export nettoye.

### 22754 lousticdrillkit

- Role : Loustics de blague : exercice complet de bout en bout avec rapport pour la famille loustic, acteur direct du volet 228.
- D : lousticledgerkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec scenarios tournes.

### 22755 lousticplankkit

- Role : Loustics de blague : cadre de resultats planifies et revus pour la famille loustic, acteur direct du volet 228.
- D : lousticdrillkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec jalons coches.

### 22756 lousticsealkit

- Role : Loustics de blague : registre canonique signe pour la famille loustic, acteur direct du volet 228.
- D : lousticplankkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec signature locale.

### 22757 lousticgatekit

- Role : Loustics de blague : porte d acces avec erreurs explicites et reprise a la barre pour la famille loustic, acteur direct du volet 228.
- D : lousticsealkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec permissions explicites.

### 22758 lousticlogkit

- Role : Loustics de blague : journal avec rotation et lecture rejouable pour la famille loustic, acteur direct du volet 228.
- D : lousticgatekit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec retention parametree.

### 22759 lousticpickkit

- Role : Loustics de blague : echantillonneur selectif pondere pour la famille loustic, acteur direct du volet 228.
- D : lousticlogkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec poids ajustables.

### 22760 lousticfoldkit

- Role : Loustics de blague : pliage de cas identiques avec consommation pour la famille loustic, acteur direct du volet 228.
- D : lousticpickkit, litierefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille loustic gagne un mode differentiel avec prises finies.

## Lot 2277 (Louves de meute) (monolithes 22761 a 22770) —

### 22761 louveguardkit

- Role : Louves de meute : sentinelle a seuils avec reprise mesuree pour la famille louve, acteur direct du volet 228.
- D : learningkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec escalation encadree.

### 22762 louveledgerkit

- Role : Louves de meute : etat des evenements horodate pour la famille louve, acteur direct du volet 228.
- D : louveguardkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec export nettoye.

### 22763 louvedrillkit

- Role : Louves de meute : exercice complet de bout en bout avec rapport pour la famille louve, acteur direct du volet 228.
- D : louveledgerkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec scenarios tournes.

### 22764 louveplankkit

- Role : Louves de meute : cadre de resultats planifies et revus pour la famille louve, acteur direct du volet 228.
- D : louvedrillkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec jalons coches.

### 22765 louvesealkit

- Role : Louves de meute : registre canonique signe pour la famille louve, acteur direct du volet 228.
- D : louveplankkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec signature locale.

### 22766 louvegatekit

- Role : Louves de meute : porte d acces avec erreurs explicites et reprise a la barre pour la famille louve, acteur direct du volet 228.
- D : louvesealkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec permissions explicites.

### 22767 louvelogkit

- Role : Louves de meute : journal avec rotation et lecture rejouable pour la famille louve, acteur direct du volet 228.
- D : louvegatekit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec retention parametree.

### 22768 louvepickkit

- Role : Louves de meute : echantillonneur selectif pondere pour la famille louve, acteur direct du volet 228.
- D : louvelogkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec poids ajustables.

### 22769 louvefoldkit

- Role : Louves de meute : pliage de cas identiques avec consommation pour la famille louve, acteur direct du volet 228.
- D : louvepickkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec prises finies.

### 22770 louvemarkkit

- Role : Louves de meute : marqueur et recherche rapide par empreinte pour la famille louve, acteur direct du volet 228.
- D : louvefoldkit, livrablesmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille louve gagne un mode differentiel avec empreintes stables.

## Lot 2278 (Lucarnes de toit) (monolithes 22771 a 22780) —

### 22771 lucarneledgerkit

- Role : Lucarnes de toit : etat des evenements horodate pour la famille lucarne, acteur direct du volet 228.
- D : learningkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec export nettoye.

### 22772 lucarnedrillkit

- Role : Lucarnes de toit : exercice complet de bout en bout avec rapport pour la famille lucarne, acteur direct du volet 228.
- D : lucarneledgerkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec scenarios tournes.

### 22773 lucarneplankkit

- Role : Lucarnes de toit : cadre de resultats planifies et revus pour la famille lucarne, acteur direct du volet 228.
- D : lucarnedrillkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec jalons coches.

### 22774 lucarnesealkit

- Role : Lucarnes de toit : registre canonique signe pour la famille lucarne, acteur direct du volet 228.
- D : lucarneplankkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec signature locale.

### 22775 lucarnegatekit

- Role : Lucarnes de toit : porte d acces avec erreurs explicites et reprise a la barre pour la famille lucarne, acteur direct du volet 228.
- D : lucarnesealkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec permissions explicites.

### 22776 lucarnelogkit

- Role : Lucarnes de toit : journal avec rotation et lecture rejouable pour la famille lucarne, acteur direct du volet 228.
- D : lucarnegatekit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec retention parametree.

### 22777 lucarnepickkit

- Role : Lucarnes de toit : echantillonneur selectif pondere pour la famille lucarne, acteur direct du volet 228.
- D : lucarnelogkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec poids ajustables.

### 22778 lucarnefoldkit

- Role : Lucarnes de toit : pliage de cas identiques avec consommation pour la famille lucarne, acteur direct du volet 228.
- D : lucarnepickkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec prises finies.

### 22779 lucarnemarkkit

- Role : Lucarnes de toit : marqueur et recherche rapide par empreinte pour la famille lucarne, acteur direct du volet 228.
- D : lucarnefoldkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec empreintes stables.

### 22780 lucarneguardkit

- Role : Lucarnes de toit : sentinelle a seuils avec reprise mesuree pour la famille lucarne, acteur direct du volet 228.
- D : lucarnemarkkit, livraisonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lucarne gagne un mode differentiel avec escalation encadree.

## Lot 2279 (Lunettes de telescope) (monolithes 22781 a 22790) —

### 22781 lunettedrillkit

- Role : Lunettes de telescope : exercice complet de bout en bout avec rapport pour la famille lunette, acteur direct du volet 228.
- D : learningkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec scenarios tournes.

### 22782 lunetteplankkit

- Role : Lunettes de telescope : cadre de resultats planifies et revus pour la famille lunette, acteur direct du volet 228.
- D : lunettedrillkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec jalons coches.

### 22783 lunettesealkit

- Role : Lunettes de telescope : registre canonique signe pour la famille lunette, acteur direct du volet 228.
- D : lunetteplankkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec signature locale.

### 22784 lunettegatekit

- Role : Lunettes de telescope : porte d acces avec erreurs explicites et reprise a la barre pour la famille lunette, acteur direct du volet 228.
- D : lunettesealkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec permissions explicites.

### 22785 lunettelogkit

- Role : Lunettes de telescope : journal avec rotation et lecture rejouable pour la famille lunette, acteur direct du volet 228.
- D : lunettegatekit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec retention parametree.

### 22786 lunettepickkit

- Role : Lunettes de telescope : echantillonneur selectif pondere pour la famille lunette, acteur direct du volet 228.
- D : lunettelogkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec poids ajustables.

### 22787 lunettefoldkit

- Role : Lunettes de telescope : pliage de cas identiques avec consommation pour la famille lunette, acteur direct du volet 228.
- D : lunettepickkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec prises finies.

### 22788 lunettemarkkit

- Role : Lunettes de telescope : marqueur et recherche rapide par empreinte pour la famille lunette, acteur direct du volet 228.
- D : lunettefoldkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec empreintes stables.

### 22789 lunetteguardkit

- Role : Lunettes de telescope : sentinelle a seuils avec reprise mesuree pour la famille lunette, acteur direct du volet 228.
- D : lunettemarkkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec escalation encadree.

### 22790 lunetteledgerkit

- Role : Lunettes de telescope : etat des evenements horodate pour la famille lunette, acteur direct du volet 228.
- D : lunetteguardkit, livreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lunette gagne un mode differentiel avec export nettoye.

## Lot 2280 (Lycees de cantine) (monolithes 22791 a 22800) —

### 22791 lyceeplankkit

- Role : Lycees de cantine : cadre de resultats planifies et revus pour la famille lycee, acteur direct du volet 228.
- D : learningkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec jalons coches.

### 22792 lyceesealkit

- Role : Lycees de cantine : registre canonique signe pour la famille lycee, acteur direct du volet 228.
- D : lyceeplankkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec signature locale.

### 22793 lyceegatekit

- Role : Lycees de cantine : porte d acces avec erreurs explicites et reprise a la barre pour la famille lycee, acteur direct du volet 228.
- D : lyceesealkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec permissions explicites.

### 22794 lyceelogkit

- Role : Lycees de cantine : journal avec rotation et lecture rejouable pour la famille lycee, acteur direct du volet 228.
- D : lyceegatekit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec retention parametree.

### 22795 lyceepickkit

- Role : Lycees de cantine : echantillonneur selectif pondere pour la famille lycee, acteur direct du volet 228.
- D : lyceelogkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec poids ajustables.

### 22796 lyceefoldkit

- Role : Lycees de cantine : pliage de cas identiques avec consommation pour la famille lycee, acteur direct du volet 228.
- D : lyceepickkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec prises finies.

### 22797 lyceemarkkit

- Role : Lycees de cantine : marqueur et recherche rapide par empreinte pour la famille lycee, acteur direct du volet 228.
- D : lyceefoldkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec empreintes stables.

### 22798 lyceeguardkit

- Role : Lycees de cantine : sentinelle a seuils avec reprise mesuree pour la famille lycee, acteur direct du volet 228.
- D : lyceemarkkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec escalation encadree.

### 22799 lyceeledgerkit

- Role : Lycees de cantine : etat des evenements horodate pour la famille lycee, acteur direct du volet 228.
- D : lyceeguardkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec export nettoye.

### 22800 lyceedrillkit

- Role : Lycees de cantine : exercice complet de bout en bout avec rapport pour la famille lycee, acteur direct du volet 228.
- D : lyceeledgerkit, localisationdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lycee gagne un mode differentiel avec scenarios tournes.  
Fin du volet 228 (22701 a 22800).