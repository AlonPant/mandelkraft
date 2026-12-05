# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 151 (15001 a 15100)

Volet 151 : 100 monolithes numerotes de 15001 a 15100, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 15100.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 1501 a 1510 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

orchis|Orchis de palissade  
ormeau|Ormeaux de quenouille  
oxalis|Oxalis de raccord  
panais|Panais de ruche  
paquerette|Paquerettes de sachet  
passerage|Passerages de treillis  
pastanague|Pastanagues de verin  
petasite|Petasites de volume  
pimprenelle|Pimprenelles de zephyr  
pirole|Piroles de taloche

## Lot 1501 (Orchis de palissade) (monolithes 15001 a 15010) —

### 15001 orchissealkit

- Role : Orchis de palissade : registre canonique signe pour la famille orchis, acteur direct du volet 151.
- D : learningkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec signature locale.

### 15002 orchisgatekit

- Role : Orchis de palissade : porte d acces avec erreurs explicites et reprise a la barre pour la famille orchis, acteur direct du volet 151.
- D : orchissealkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec permissions explicites.

### 15003 orchislogkit

- Role : Orchis de palissade : journal avec rotation et lecture rejouable pour la famille orchis, acteur direct du volet 151.
- D : orchisgatekit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec retention parametree.

### 15004 orchispickkit

- Role : Orchis de palissade : echantillonneur selectif pondere pour la famille orchis, acteur direct du volet 151.
- D : orchislogkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec poids ajustables.

### 15005 orchisfoldkit

- Role : Orchis de palissade : pliage de cas identiques avec consommation pour la famille orchis, acteur direct du volet 151.
- D : orchispickkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec prises finies.

### 15006 orchismarkkit

- Role : Orchis de palissade : marqueur et recherche rapide par empreinte pour la famille orchis, acteur direct du volet 151.
- D : orchisfoldkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec empreintes stables.

### 15007 orchisguardkit

- Role : Orchis de palissade : sentinelle a seuils avec reprise mesuree pour la famille orchis, acteur direct du volet 151.
- D : orchismarkkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec escalation encadree.

### 15008 orchisledgerkit

- Role : Orchis de palissade : etat des evenements horodate pour la famille orchis, acteur direct du volet 151.
- D : orchisguardkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec export nettoye.

### 15009 orchisdrillkit

- Role : Orchis de palissade : exercice complet de bout en bout avec rapport pour la famille orchis, acteur direct du volet 151.
- D : orchisledgerkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec scenarios tournes.

### 15010 orchisplankkit

- Role : Orchis de palissade : cadre de resultats planifies et revus pour la famille orchis, acteur direct du volet 151.
- D : orchisdrillkit, marrubeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille orchis gagne un mode differentiel avec jalons coches.

## Lot 1502 (Ormeaux de quenouille) (monolithes 15011 a 15020) —

### 15011 ormeaugatekit

- Role : Ormeaux de quenouille : porte d acces avec erreurs explicites et reprise a la barre pour la famille ormeau, acteur direct du volet 151.
- D : learningkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec permissions explicites.

### 15012 ormeaulogkit

- Role : Ormeaux de quenouille : journal avec rotation et lecture rejouable pour la famille ormeau, acteur direct du volet 151.
- D : ormeaugatekit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec retention parametree.

### 15013 ormeaupickkit

- Role : Ormeaux de quenouille : echantillonneur selectif pondere pour la famille ormeau, acteur direct du volet 151.
- D : ormeaulogkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec poids ajustables.

### 15014 ormeaufoldkit

- Role : Ormeaux de quenouille : pliage de cas identiques avec consommation pour la famille ormeau, acteur direct du volet 151.
- D : ormeaupickkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec prises finies.

### 15015 ormeaumarkkit

- Role : Ormeaux de quenouille : marqueur et recherche rapide par empreinte pour la famille ormeau, acteur direct du volet 151.
- D : ormeaufoldkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec empreintes stables.

### 15016 ormeauguardkit

- Role : Ormeaux de quenouille : sentinelle a seuils avec reprise mesuree pour la famille ormeau, acteur direct du volet 151.
- D : ormeaumarkkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec escalation encadree.

### 15017 ormeauledgerkit

- Role : Ormeaux de quenouille : etat des evenements horodate pour la famille ormeau, acteur direct du volet 151.
- D : ormeauguardkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec export nettoye.

### 15018 ormeaudrillkit

- Role : Ormeaux de quenouille : exercice complet de bout en bout avec rapport pour la famille ormeau, acteur direct du volet 151.
- D : ormeauledgerkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec scenarios tournes.

### 15019 ormeauplankkit

- Role : Ormeaux de quenouille : cadre de resultats planifies et revus pour la famille ormeau, acteur direct du volet 151.
- D : ormeaudrillkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec jalons coches.

### 15020 ormeausealkit

- Role : Ormeaux de quenouille : registre canonique signe pour la famille ormeau, acteur direct du volet 151.
- D : ormeauplankkit, melezesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ormeau gagne un mode differentiel avec signature locale.

## Lot 1503 (Oxalis de raccord) (monolithes 15021 a 15030) —

### 15021 oxalislogkit

- Role : Oxalis de raccord : journal avec rotation et lecture rejouable pour la famille oxalis, acteur direct du volet 151.
- D : learningkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec retention parametree.

### 15022 oxalispickkit

- Role : Oxalis de raccord : echantillonneur selectif pondere pour la famille oxalis, acteur direct du volet 151.
- D : oxalislogkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec poids ajustables.

### 15023 oxalisfoldkit

- Role : Oxalis de raccord : pliage de cas identiques avec consommation pour la famille oxalis, acteur direct du volet 151.
- D : oxalispickkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec prises finies.

### 15024 oxalismarkkit

- Role : Oxalis de raccord : marqueur et recherche rapide par empreinte pour la famille oxalis, acteur direct du volet 151.
- D : oxalisfoldkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec empreintes stables.

### 15025 oxalisguardkit

- Role : Oxalis de raccord : sentinelle a seuils avec reprise mesuree pour la famille oxalis, acteur direct du volet 151.
- D : oxalismarkkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec escalation encadree.

### 15026 oxalisledgerkit

- Role : Oxalis de raccord : etat des evenements horodate pour la famille oxalis, acteur direct du volet 151.
- D : oxalisguardkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec export nettoye.

### 15027 oxalisdrillkit

- Role : Oxalis de raccord : exercice complet de bout en bout avec rapport pour la famille oxalis, acteur direct du volet 151.
- D : oxalisledgerkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec scenarios tournes.

### 15028 oxalisplankkit

- Role : Oxalis de raccord : cadre de resultats planifies et revus pour la famille oxalis, acteur direct du volet 151.
- D : oxalisdrillkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec jalons coches.

### 15029 oxalissealkit

- Role : Oxalis de raccord : registre canonique signe pour la famille oxalis, acteur direct du volet 151.
- D : oxalisplankkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec signature locale.

### 15030 oxalisgatekit

- Role : Oxalis de raccord : porte d acces avec erreurs explicites et reprise a la barre pour la famille oxalis, acteur direct du volet 151.
- D : oxalissealkit, myrtegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oxalis gagne un mode differentiel avec permissions explicites.

## Lot 1504 (Panais de ruche) (monolithes 15031 a 15040) —

### 15031 panaispickkit

- Role : Panais de ruche : echantillonneur selectif pondere pour la famille panais, acteur direct du volet 151.
- D : learningkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec poids ajustables.

### 15032 panaisfoldkit

- Role : Panais de ruche : pliage de cas identiques avec consommation pour la famille panais, acteur direct du volet 151.
- D : panaispickkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec prises finies.

### 15033 panaismarkkit

- Role : Panais de ruche : marqueur et recherche rapide par empreinte pour la famille panais, acteur direct du volet 151.
- D : panaisfoldkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec empreintes stables.

### 15034 panaisguardkit

- Role : Panais de ruche : sentinelle a seuils avec reprise mesuree pour la famille panais, acteur direct du volet 151.
- D : panaismarkkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec escalation encadree.

### 15035 panaisledgerkit

- Role : Panais de ruche : etat des evenements horodate pour la famille panais, acteur direct du volet 151.
- D : panaisguardkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec export nettoye.

### 15036 panaisdrillkit

- Role : Panais de ruche : exercice complet de bout en bout avec rapport pour la famille panais, acteur direct du volet 151.
- D : panaisledgerkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec scenarios tournes.

### 15037 panaisplankkit

- Role : Panais de ruche : cadre de resultats planifies et revus pour la famille panais, acteur direct du volet 151.
- D : panaisdrillkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec jalons coches.

### 15038 panaissealkit

- Role : Panais de ruche : registre canonique signe pour la famille panais, acteur direct du volet 151.
- D : panaisplankkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec signature locale.

### 15039 panaisgatekit

- Role : Panais de ruche : porte d acces avec erreurs explicites et reprise a la barre pour la famille panais, acteur direct du volet 151.
- D : panaissealkit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec permissions explicites.

### 15040 panaislogkit

- Role : Panais de ruche : journal avec rotation et lecture rejouable pour la famille panais, acteur direct du volet 151.
- D : panaisgatekit, navellelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille panais gagne un mode differentiel avec retention parametree.

## Lot 1505 (Paquerettes de sachet) (monolithes 15041 a 15050) —

### 15041 paquerettefoldkit

- Role : Paquerettes de sachet : pliage de cas identiques avec consommation pour la famille paquerette, acteur direct du volet 151.
- D : learningkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec prises finies.

### 15042 paquerettemarkkit

- Role : Paquerettes de sachet : marqueur et recherche rapide par empreinte pour la famille paquerette, acteur direct du volet 151.
- D : paquerettefoldkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec empreintes stables.

### 15043 paqueretteguardkit

- Role : Paquerettes de sachet : sentinelle a seuils avec reprise mesuree pour la famille paquerette, acteur direct du volet 151.
- D : paquerettemarkkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec escalation encadree.

### 15044 paqueretteledgerkit

- Role : Paquerettes de sachet : etat des evenements horodate pour la famille paquerette, acteur direct du volet 151.
- D : paqueretteguardkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec export nettoye.

### 15045 paquerettedrillkit

- Role : Paquerettes de sachet : exercice complet de bout en bout avec rapport pour la famille paquerette, acteur direct du volet 151.
- D : paqueretteledgerkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec scenarios tournes.

### 15046 paqueretteplankkit

- Role : Paquerettes de sachet : cadre de resultats planifies et revus pour la famille paquerette, acteur direct du volet 151.
- D : paquerettedrillkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec jalons coches.

### 15047 paquerettesealkit

- Role : Paquerettes de sachet : registre canonique signe pour la famille paquerette, acteur direct du volet 151.
- D : paqueretteplankkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec signature locale.

### 15048 paquerettegatekit

- Role : Paquerettes de sachet : porte d acces avec erreurs explicites et reprise a la barre pour la famille paquerette, acteur direct du volet 151.
- D : paquerettesealkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec permissions explicites.

### 15049 paquerettelogkit

- Role : Paquerettes de sachet : journal avec rotation et lecture rejouable pour la famille paquerette, acteur direct du volet 151.
- D : paquerettegatekit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec retention parametree.

### 15050 paquerettepickkit

- Role : Paquerettes de sachet : echantillonneur selectif pondere pour la famille paquerette, acteur direct du volet 151.
- D : paquerettelogkit, nerprunpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paquerette gagne un mode differentiel avec poids ajustables.

## Lot 1506 (Passerages de treillis) (monolithes 15051 a 15060) —

### 15051 passeragemarkkit

- Role : Passerages de treillis : marqueur et recherche rapide par empreinte pour la famille passerage, acteur direct du volet 151.
- D : learningkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec empreintes stables.

### 15052 passerageguardkit

- Role : Passerages de treillis : sentinelle a seuils avec reprise mesuree pour la famille passerage, acteur direct du volet 151.
- D : passeragemarkkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec escalation encadree.

### 15053 passerageledgerkit

- Role : Passerages de treillis : etat des evenements horodate pour la famille passerage, acteur direct du volet 151.
- D : passerageguardkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec export nettoye.

### 15054 passeragedrillkit

- Role : Passerages de treillis : exercice complet de bout en bout avec rapport pour la famille passerage, acteur direct du volet 151.
- D : passerageledgerkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec scenarios tournes.

### 15055 passerageplankkit

- Role : Passerages de treillis : cadre de resultats planifies et revus pour la famille passerage, acteur direct du volet 151.
- D : passeragedrillkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec jalons coches.

### 15056 passeragesealkit

- Role : Passerages de treillis : registre canonique signe pour la famille passerage, acteur direct du volet 151.
- D : passerageplankkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec signature locale.

### 15057 passeragegatekit

- Role : Passerages de treillis : porte d acces avec erreurs explicites et reprise a la barre pour la famille passerage, acteur direct du volet 151.
- D : passeragesealkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec permissions explicites.

### 15058 passeragelogkit

- Role : Passerages de treillis : journal avec rotation et lecture rejouable pour la famille passerage, acteur direct du volet 151.
- D : passeragegatekit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec retention parametree.

### 15059 passeragepickkit

- Role : Passerages de treillis : echantillonneur selectif pondere pour la famille passerage, acteur direct du volet 151.
- D : passeragelogkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec poids ajustables.

### 15060 passeragefoldkit

- Role : Passerages de treillis : pliage de cas identiques avec consommation pour la famille passerage, acteur direct du volet 151.
- D : passeragepickkit, niaoulifoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille passerage gagne un mode differentiel avec prises finies.

## Lot 1507 (Pastanagues de verin) (monolithes 15061 a 15070) —

### 15061 pastanagueguardkit

- Role : Pastanagues de verin : sentinelle a seuils avec reprise mesuree pour la famille pastanague, acteur direct du volet 151.
- D : learningkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec escalation encadree.

### 15062 pastanagueledgerkit

- Role : Pastanagues de verin : etat des evenements horodate pour la famille pastanague, acteur direct du volet 151.
- D : pastanagueguardkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec export nettoye.

### 15063 pastanaguedrillkit

- Role : Pastanagues de verin : exercice complet de bout en bout avec rapport pour la famille pastanague, acteur direct du volet 151.
- D : pastanagueledgerkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec scenarios tournes.

### 15064 pastanagueplankkit

- Role : Pastanagues de verin : cadre de resultats planifies et revus pour la famille pastanague, acteur direct du volet 151.
- D : pastanaguedrillkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec jalons coches.

### 15065 pastanaguesealkit

- Role : Pastanagues de verin : registre canonique signe pour la famille pastanague, acteur direct du volet 151.
- D : pastanagueplankkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec signature locale.

### 15066 pastanaguegatekit

- Role : Pastanagues de verin : porte d acces avec erreurs explicites et reprise a la barre pour la famille pastanague, acteur direct du volet 151.
- D : pastanaguesealkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec permissions explicites.

### 15067 pastanaguelogkit

- Role : Pastanagues de verin : journal avec rotation et lecture rejouable pour la famille pastanague, acteur direct du volet 151.
- D : pastanaguegatekit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec retention parametree.

### 15068 pastanaguepickkit

- Role : Pastanagues de verin : echantillonneur selectif pondere pour la famille pastanague, acteur direct du volet 151.
- D : pastanaguelogkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec poids ajustables.

### 15069 pastanaguefoldkit

- Role : Pastanagues de verin : pliage de cas identiques avec consommation pour la famille pastanague, acteur direct du volet 151.
- D : pastanaguepickkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec prises finies.

### 15070 pastanaguemarkkit

- Role : Pastanagues de verin : marqueur et recherche rapide par empreinte pour la famille pastanague, acteur direct du volet 151.
- D : pastanaguefoldkit, noisettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pastanague gagne un mode differentiel avec empreintes stables.

## Lot 1508 (Petasites de volume) (monolithes 15071 a 15080) —

### 15071 petasiteledgerkit

- Role : Petasites de volume : etat des evenements horodate pour la famille petasite, acteur direct du volet 151.
- D : learningkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec export nettoye.

### 15072 petasitedrillkit

- Role : Petasites de volume : exercice complet de bout en bout avec rapport pour la famille petasite, acteur direct du volet 151.
- D : petasiteledgerkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec scenarios tournes.

### 15073 petasiteplankkit

- Role : Petasites de volume : cadre de resultats planifies et revus pour la famille petasite, acteur direct du volet 151.
- D : petasitedrillkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec jalons coches.

### 15074 petasitesealkit

- Role : Petasites de volume : registre canonique signe pour la famille petasite, acteur direct du volet 151.
- D : petasiteplankkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec signature locale.

### 15075 petasitegatekit

- Role : Petasites de volume : porte d acces avec erreurs explicites et reprise a la barre pour la famille petasite, acteur direct du volet 151.
- D : petasitesealkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec permissions explicites.

### 15076 petasitelogkit

- Role : Petasites de volume : journal avec rotation et lecture rejouable pour la famille petasite, acteur direct du volet 151.
- D : petasitegatekit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec retention parametree.

### 15077 petasitepickkit

- Role : Petasites de volume : echantillonneur selectif pondere pour la famille petasite, acteur direct du volet 151.
- D : petasitelogkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec poids ajustables.

### 15078 petasitefoldkit

- Role : Petasites de volume : pliage de cas identiques avec consommation pour la famille petasite, acteur direct du volet 151.
- D : petasitepickkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec prises finies.

### 15079 petasitemarkkit

- Role : Petasites de volume : marqueur et recherche rapide par empreinte pour la famille petasite, acteur direct du volet 151.
- D : petasitefoldkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec empreintes stables.

### 15080 petasiteguardkit

- Role : Petasites de volume : sentinelle a seuils avec reprise mesuree pour la famille petasite, acteur direct du volet 151.
- D : petasitemarkkit, noyerguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille petasite gagne un mode differentiel avec escalation encadree.

## Lot 1509 (Pimprenelles de zephyr) (monolithes 15081 a 15090) —

### 15081 pimprenelledrillkit

- Role : Pimprenelles de zephyr : exercice complet de bout en bout avec rapport pour la famille pimprenelle, acteur direct du volet 151.
- D : learningkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec scenarios tournes.

### 15082 pimprenelleplankkit

- Role : Pimprenelles de zephyr : cadre de resultats planifies et revus pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenelledrillkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec jalons coches.

### 15083 pimprenellesealkit

- Role : Pimprenelles de zephyr : registre canonique signe pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenelleplankkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec signature locale.

### 15084 pimprenellegatekit

- Role : Pimprenelles de zephyr : porte d acces avec erreurs explicites et reprise a la barre pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenellesealkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec permissions explicites.

### 15085 pimprenellelogkit

- Role : Pimprenelles de zephyr : journal avec rotation et lecture rejouable pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenellegatekit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec retention parametree.

### 15086 pimprenellepickkit

- Role : Pimprenelles de zephyr : echantillonneur selectif pondere pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenellelogkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec poids ajustables.

### 15087 pimprenellefoldkit

- Role : Pimprenelles de zephyr : pliage de cas identiques avec consommation pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenellepickkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec prises finies.

### 15088 pimprenellemarkkit

- Role : Pimprenelles de zephyr : marqueur et recherche rapide par empreinte pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenellefoldkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec empreintes stables.

### 15089 pimprenelleguardkit

- Role : Pimprenelles de zephyr : sentinelle a seuils avec reprise mesuree pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenellemarkkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec escalation encadree.

### 15090 pimprenelleledgerkit

- Role : Pimprenelles de zephyr : etat des evenements horodate pour la famille pimprenelle, acteur direct du volet 151.
- D : pimprenelleguardkit, oenantheledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pimprenelle gagne un mode differentiel avec export nettoye.

## Lot 1510 (gouvernance bilan des 15100) (monolithes 15091 a 15100) —

### 15091 piroleplankkit

- Role : gouvernance bilan des 15100 : cadre de resultats planifies et revus pour la famille pirole, acteur direct du volet 151.
- D : learningkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec jalons coches.

### 15092 pirolesealkit

- Role : gouvernance bilan des 15100 : registre canonique signe pour la famille pirole, acteur direct du volet 151.
- D : piroleplankkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec signature locale.

### 15093 pirolegatekit

- Role : gouvernance bilan des 15100 : porte d acces avec erreurs explicites et reprise a la barre pour la famille pirole, acteur direct du volet 151.
- D : pirolesealkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec permissions explicites.

### 15094 pirolelogkit

- Role : gouvernance bilan des 15100 : journal avec rotation et lecture rejouable pour la famille pirole, acteur direct du volet 151.
- D : pirolegatekit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec retention parametree.

### 15095 pirolepickkit

- Role : gouvernance bilan des 15100 : echantillonneur selectif pondere pour la famille pirole, acteur direct du volet 151.
- D : pirolelogkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec poids ajustables.

### 15096 pirolefoldkit

- Role : gouvernance bilan des 15100 : pliage de cas identiques avec consommation pour la famille pirole, acteur direct du volet 151.
- D : pirolepickkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec prises finies.

### 15097 pirolemarkkit

- Role : gouvernance bilan des 15100 : marqueur et recherche rapide par empreinte pour la famille pirole, acteur direct du volet 151.
- D : pirolefoldkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec empreintes stables.

### 15098 piroleguardkit

- Role : gouvernance bilan des 15100 : sentinelle a seuils avec reprise mesuree pour la famille pirole, acteur direct du volet 151.
- D : pirolemarkkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec escalation encadree.

### 15099 piroleledgerkit

- Role : gouvernance bilan des 15100 : etat des evenements horodate pour la famille pirole, acteur direct du volet 151.
- D : piroleguardkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec export nettoye.

### 15100 piroledrillkit

- Role : gouvernance bilan des 15100 : exercice complet de bout en bout avec rapport pour la famille pirole, acteur direct du volet 151.
- D : piroleledgerkit, opoponaxdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pirole gagne un mode differentiel avec scenarios tournes.  
Fin du volet 151 (15001 a 15100).