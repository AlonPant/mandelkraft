# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 289 (28801 a 28900)

Volet 289 : 100 monolithes numerotes de 28801 a 28900, dependances et noms verifies mecaniquement contre les volets 1 a 288 (volets 1 a 288), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 288, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 28900.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 288 issus des canvases livres, ranges de 2880 a 2890 avec rappel des volets 1 a 288 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

kaleidoscope|Kaleidoscopes de mire  
kangourou|Kangourous de brousse  
kapok|Kapoks de vergue  
karma|Karmas de roue  
ketch|Ketchs de folie  
kilo|Kilos de balance  
kilt|Kilts de clan  
kirsch|Kirschs de flacon de cave  
koala|Koalas de gommier  
kraken|Krakens de abysse

## Lot 2880 (Kaleidoscopes de mire) (monolithes 28801 a 28810) —

### 28801 kaleidoscopesealkit

- Role : Kaleidoscopes de mire : registre canonique signe pour la famille kaleidoscope, acteur direct du volet 289.
- D : learningkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec signature locale.

### 28802 kaleidoscopegatekit

- Role : Kaleidoscopes de mire : porte d acces avec erreurs explicites et reprise a la barre pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopesealkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec permissions explicites.

### 28803 kaleidoscopelogkit

- Role : Kaleidoscopes de mire : journal avec rotation et lecture rejouable pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopegatekit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec retention parametree.

### 28804 kaleidoscopepickkit

- Role : Kaleidoscopes de mire : echantillonneur selectif pondere pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopelogkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec poids ajustables.

### 28805 kaleidoscopefoldkit

- Role : Kaleidoscopes de mire : pliage de cas identiques avec consommation pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopepickkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec prises finies.

### 28806 kaleidoscopemarkkit

- Role : Kaleidoscopes de mire : marqueur et recherche rapide par empreinte pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopefoldkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec empreintes stables.

### 28807 kaleidoscopeguardkit

- Role : Kaleidoscopes de mire : sentinelle a seuils avec reprise mesuree pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopemarkkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec escalation encadree.

### 28808 kaleidoscopeledgerkit

- Role : Kaleidoscopes de mire : etat des evenements horodate pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopeguardkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec export nettoye.

### 28809 kaleidoscopedrillkit

- Role : Kaleidoscopes de mire : exercice complet de bout en bout avec rapport pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopeledgerkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec scenarios tournes.

### 28810 kaleidoscopeplankkit

- Role : Kaleidoscopes de mire : cadre de resultats planifies et revus pour la famille kaleidoscope, acteur direct du volet 289.
- D : kaleidoscopedrillkit, jadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kaleidoscope gagne un mode differentiel avec jalons coches.

## Lot 2881 (Kangourous de brousse) (monolithes 28811 a 28820) —

### 28811 kangourougatekit

- Role : Kangourous de brousse : porte d acces avec erreurs explicites et reprise a la barre pour la famille kangourou, acteur direct du volet 289.
- D : learningkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec permissions explicites.

### 28812 kangouroulogkit

- Role : Kangourous de brousse : journal avec rotation et lecture rejouable pour la famille kangourou, acteur direct du volet 289.
- D : kangourougatekit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec retention parametree.

### 28813 kangouroupickkit

- Role : Kangourous de brousse : echantillonneur selectif pondere pour la famille kangourou, acteur direct du volet 289.
- D : kangouroulogkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec poids ajustables.

### 28814 kangouroufoldkit

- Role : Kangourous de brousse : pliage de cas identiques avec consommation pour la famille kangourou, acteur direct du volet 289.
- D : kangouroupickkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec prises finies.

### 28815 kangouroumarkkit

- Role : Kangourous de brousse : marqueur et recherche rapide par empreinte pour la famille kangourou, acteur direct du volet 289.
- D : kangouroufoldkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec empreintes stables.

### 28816 kangourouguardkit

- Role : Kangourous de brousse : sentinelle a seuils avec reprise mesuree pour la famille kangourou, acteur direct du volet 289.
- D : kangouroumarkkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec escalation encadree.

### 28817 kangourouledgerkit

- Role : Kangourous de brousse : etat des evenements horodate pour la famille kangourou, acteur direct du volet 289.
- D : kangourouguardkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec export nettoye.

### 28818 kangouroudrillkit

- Role : Kangourous de brousse : exercice complet de bout en bout avec rapport pour la famille kangourou, acteur direct du volet 289.
- D : kangourouledgerkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec scenarios tournes.

### 28819 kangourouplankkit

- Role : Kangourous de brousse : cadre de resultats planifies et revus pour la famille kangourou, acteur direct du volet 289.
- D : kangouroudrillkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec jalons coches.

### 28820 kangourousealkit

- Role : Kangourous de brousse : registre canonique signe pour la famille kangourou, acteur direct du volet 289.
- D : kangourouplankkit, jaguarsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kangourou gagne un mode differentiel avec signature locale.

## Lot 2882 (Kapoks de vergue) (monolithes 28821 a 28830) —

### 28821 kapoklogkit

- Role : Kapoks de vergue : journal avec rotation et lecture rejouable pour la famille kapok, acteur direct du volet 289.
- D : learningkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec retention parametree.

### 28822 kapokpickkit

- Role : Kapoks de vergue : echantillonneur selectif pondere pour la famille kapok, acteur direct du volet 289.
- D : kapoklogkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec poids ajustables.

### 28823 kapokfoldkit

- Role : Kapoks de vergue : pliage de cas identiques avec consommation pour la famille kapok, acteur direct du volet 289.
- D : kapokpickkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec prises finies.

### 28824 kapokmarkkit

- Role : Kapoks de vergue : marqueur et recherche rapide par empreinte pour la famille kapok, acteur direct du volet 289.
- D : kapokfoldkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec empreintes stables.

### 28825 kapokguardkit

- Role : Kapoks de vergue : sentinelle a seuils avec reprise mesuree pour la famille kapok, acteur direct du volet 289.
- D : kapokmarkkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec escalation encadree.

### 28826 kapokledgerkit

- Role : Kapoks de vergue : etat des evenements horodate pour la famille kapok, acteur direct du volet 289.
- D : kapokguardkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec export nettoye.

### 28827 kapokdrillkit

- Role : Kapoks de vergue : exercice complet de bout en bout avec rapport pour la famille kapok, acteur direct du volet 289.
- D : kapokledgerkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec scenarios tournes.

### 28828 kapokplankkit

- Role : Kapoks de vergue : cadre de resultats planifies et revus pour la famille kapok, acteur direct du volet 289.
- D : kapokdrillkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec jalons coches.

### 28829 kapoksealkit

- Role : Kapoks de vergue : registre canonique signe pour la famille kapok, acteur direct du volet 289.
- D : kapokplankkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec signature locale.

### 28830 kapokgatekit

- Role : Kapoks de vergue : porte d acces avec erreurs explicites et reprise a la barre pour la famille kapok, acteur direct du volet 289.
- D : kapoksealkit, jarregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kapok gagne un mode differentiel avec permissions explicites.

## Lot 2883 (Karmas de roue) (monolithes 28831 a 28840) —

### 28831 karmapickkit

- Role : Karmas de roue : echantillonneur selectif pondere pour la famille karma, acteur direct du volet 289.
- D : learningkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec poids ajustables.

### 28832 karmafoldkit

- Role : Karmas de roue : pliage de cas identiques avec consommation pour la famille karma, acteur direct du volet 289.
- D : karmapickkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec prises finies.

### 28833 karmamarkkit

- Role : Karmas de roue : marqueur et recherche rapide par empreinte pour la famille karma, acteur direct du volet 289.
- D : karmafoldkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec empreintes stables.

### 28834 karmaguardkit

- Role : Karmas de roue : sentinelle a seuils avec reprise mesuree pour la famille karma, acteur direct du volet 289.
- D : karmamarkkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec escalation encadree.

### 28835 karmaledgerkit

- Role : Karmas de roue : etat des evenements horodate pour la famille karma, acteur direct du volet 289.
- D : karmaguardkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec export nettoye.

### 28836 karmadrillkit

- Role : Karmas de roue : exercice complet de bout en bout avec rapport pour la famille karma, acteur direct du volet 289.
- D : karmaledgerkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec scenarios tournes.

### 28837 karmaplankkit

- Role : Karmas de roue : cadre de resultats planifies et revus pour la famille karma, acteur direct du volet 289.
- D : karmadrillkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec jalons coches.

### 28838 karmasealkit

- Role : Karmas de roue : registre canonique signe pour la famille karma, acteur direct du volet 289.
- D : karmaplankkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec signature locale.

### 28839 karmagatekit

- Role : Karmas de roue : porte d acces avec erreurs explicites et reprise a la barre pour la famille karma, acteur direct du volet 289.
- D : karmasealkit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec permissions explicites.

### 28840 karmalogkit

- Role : Karmas de roue : journal avec rotation et lecture rejouable pour la famille karma, acteur direct du volet 289.
- D : karmagatekit, jetonlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille karma gagne un mode differentiel avec retention parametree.

## Lot 2884 (Ketchs de folie) (monolithes 28841 a 28850) —

### 28841 ketchfoldkit

- Role : Ketchs de folie : pliage de cas identiques avec consommation pour la famille ketch, acteur direct du volet 289.
- D : learningkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec prises finies.

### 28842 ketchmarkkit

- Role : Ketchs de folie : marqueur et recherche rapide par empreinte pour la famille ketch, acteur direct du volet 289.
- D : ketchfoldkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec empreintes stables.

### 28843 ketchguardkit

- Role : Ketchs de folie : sentinelle a seuils avec reprise mesuree pour la famille ketch, acteur direct du volet 289.
- D : ketchmarkkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec escalation encadree.

### 28844 ketchledgerkit

- Role : Ketchs de folie : etat des evenements horodate pour la famille ketch, acteur direct du volet 289.
- D : ketchguardkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec export nettoye.

### 28845 ketchdrillkit

- Role : Ketchs de folie : exercice complet de bout en bout avec rapport pour la famille ketch, acteur direct du volet 289.
- D : ketchledgerkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec scenarios tournes.

### 28846 ketchplankkit

- Role : Ketchs de folie : cadre de resultats planifies et revus pour la famille ketch, acteur direct du volet 289.
- D : ketchdrillkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec jalons coches.

### 28847 ketchsealkit

- Role : Ketchs de folie : registre canonique signe pour la famille ketch, acteur direct du volet 289.
- D : ketchplankkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec signature locale.

### 28848 ketchgatekit

- Role : Ketchs de folie : porte d acces avec erreurs explicites et reprise a la barre pour la famille ketch, acteur direct du volet 289.
- D : ketchsealkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec permissions explicites.

### 28849 ketchlogkit

- Role : Ketchs de folie : journal avec rotation et lecture rejouable pour la famille ketch, acteur direct du volet 289.
- D : ketchgatekit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec retention parametree.

### 28850 ketchpickkit

- Role : Ketchs de folie : echantillonneur selectif pondere pour la famille ketch, acteur direct du volet 289.
- D : ketchlogkit, joaillierpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ketch gagne un mode differentiel avec poids ajustables.

## Lot 2885 (Kilos de balance) (monolithes 28851 a 28860) —

### 28851 kilomarkkit

- Role : Kilos de balance : marqueur et recherche rapide par empreinte pour la famille kilo, acteur direct du volet 289.
- D : learningkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec empreintes stables.

### 28852 kiloguardkit

- Role : Kilos de balance : sentinelle a seuils avec reprise mesuree pour la famille kilo, acteur direct du volet 289.
- D : kilomarkkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec escalation encadree.

### 28853 kiloledgerkit

- Role : Kilos de balance : etat des evenements horodate pour la famille kilo, acteur direct du volet 289.
- D : kiloguardkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec export nettoye.

### 28854 kilodrillkit

- Role : Kilos de balance : exercice complet de bout en bout avec rapport pour la famille kilo, acteur direct du volet 289.
- D : kiloledgerkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec scenarios tournes.

### 28855 kiloplankkit

- Role : Kilos de balance : cadre de resultats planifies et revus pour la famille kilo, acteur direct du volet 289.
- D : kilodrillkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec jalons coches.

### 28856 kilosealkit

- Role : Kilos de balance : registre canonique signe pour la famille kilo, acteur direct du volet 289.
- D : kiloplankkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec signature locale.

### 28857 kilogatekit

- Role : Kilos de balance : porte d acces avec erreurs explicites et reprise a la barre pour la famille kilo, acteur direct du volet 289.
- D : kilosealkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec permissions explicites.

### 28858 kilologkit

- Role : Kilos de balance : journal avec rotation et lecture rejouable pour la famille kilo, acteur direct du volet 289.
- D : kilogatekit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec retention parametree.

### 28859 kilopickkit

- Role : Kilos de balance : echantillonneur selectif pondere pour la famille kilo, acteur direct du volet 289.
- D : kilologkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec poids ajustables.

### 28860 kilofoldkit

- Role : Kilos de balance : pliage de cas identiques avec consommation pour la famille kilo, acteur direct du volet 289.
- D : kilopickkit, joubarbefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilo gagne un mode differentiel avec prises finies.

## Lot 2886 (Kilts de clan) (monolithes 28861 a 28870) —

### 28861 kiltguardkit

- Role : Kilts de clan : sentinelle a seuils avec reprise mesuree pour la famille kilt, acteur direct du volet 289.
- D : learningkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec escalation encadree.

### 28862 kiltledgerkit

- Role : Kilts de clan : etat des evenements horodate pour la famille kilt, acteur direct du volet 289.
- D : kiltguardkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec export nettoye.

### 28863 kiltdrillkit

- Role : Kilts de clan : exercice complet de bout en bout avec rapport pour la famille kilt, acteur direct du volet 289.
- D : kiltledgerkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec scenarios tournes.

### 28864 kiltplankkit

- Role : Kilts de clan : cadre de resultats planifies et revus pour la famille kilt, acteur direct du volet 289.
- D : kiltdrillkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec jalons coches.

### 28865 kiltsealkit

- Role : Kilts de clan : registre canonique signe pour la famille kilt, acteur direct du volet 289.
- D : kiltplankkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec signature locale.

### 28866 kiltgatekit

- Role : Kilts de clan : porte d acces avec erreurs explicites et reprise a la barre pour la famille kilt, acteur direct du volet 289.
- D : kiltsealkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec permissions explicites.

### 28867 kiltlogkit

- Role : Kilts de clan : journal avec rotation et lecture rejouable pour la famille kilt, acteur direct du volet 289.
- D : kiltgatekit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec retention parametree.

### 28868 kiltpickkit

- Role : Kilts de clan : echantillonneur selectif pondere pour la famille kilt, acteur direct du volet 289.
- D : kiltlogkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec poids ajustables.

### 28869 kiltfoldkit

- Role : Kilts de clan : pliage de cas identiques avec consommation pour la famille kilt, acteur direct du volet 289.
- D : kiltpickkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec prises finies.

### 28870 kiltmarkkit

- Role : Kilts de clan : marqueur et recherche rapide par empreinte pour la famille kilt, acteur direct du volet 289.
- D : kiltfoldkit, jougmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kilt gagne un mode differentiel avec empreintes stables.

## Lot 2887 (Kirschs de flacon de cave) (monolithes 28871 a 28880) —

### 28871 kirschledgerkit

- Role : Kirschs de flacon de cave : etat des evenements horodate pour la famille kirsch, acteur direct du volet 289.
- D : learningkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec export nettoye.

### 28872 kirschdrillkit

- Role : Kirschs de flacon de cave : exercice complet de bout en bout avec rapport pour la famille kirsch, acteur direct du volet 289.
- D : kirschledgerkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec scenarios tournes.

### 28873 kirschplankkit

- Role : Kirschs de flacon de cave : cadre de resultats planifies et revus pour la famille kirsch, acteur direct du volet 289.
- D : kirschdrillkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec jalons coches.

### 28874 kirschsealkit

- Role : Kirschs de flacon de cave : registre canonique signe pour la famille kirsch, acteur direct du volet 289.
- D : kirschplankkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec signature locale.

### 28875 kirschgatekit

- Role : Kirschs de flacon de cave : porte d acces avec erreurs explicites et reprise a la barre pour la famille kirsch, acteur direct du volet 289.
- D : kirschsealkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec permissions explicites.

### 28876 kirschlogkit

- Role : Kirschs de flacon de cave : journal avec rotation et lecture rejouable pour la famille kirsch, acteur direct du volet 289.
- D : kirschgatekit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec retention parametree.

### 28877 kirschpickkit

- Role : Kirschs de flacon de cave : echantillonneur selectif pondere pour la famille kirsch, acteur direct du volet 289.
- D : kirschlogkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec poids ajustables.

### 28878 kirschfoldkit

- Role : Kirschs de flacon de cave : pliage de cas identiques avec consommation pour la famille kirsch, acteur direct du volet 289.
- D : kirschpickkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec prises finies.

### 28879 kirschmarkkit

- Role : Kirschs de flacon de cave : marqueur et recherche rapide par empreinte pour la famille kirsch, acteur direct du volet 289.
- D : kirschfoldkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec empreintes stables.

### 28880 kirschguardkit

- Role : Kirschs de flacon de cave : sentinelle a seuils avec reprise mesuree pour la famille kirsch, acteur direct du volet 289.
- D : kirschmarkkit, jubileguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kirsch gagne un mode differentiel avec escalation encadree.

## Lot 2888 (Koalas de gommier) (monolithes 28881 a 28890) —

### 28881 koaladrillkit

- Role : Koalas de gommier : exercice complet de bout en bout avec rapport pour la famille koala, acteur direct du volet 289.
- D : learningkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec scenarios tournes.

### 28882 koalaplankkit

- Role : Koalas de gommier : cadre de resultats planifies et revus pour la famille koala, acteur direct du volet 289.
- D : koaladrillkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec jalons coches.

### 28883 koalasealkit

- Role : Koalas de gommier : registre canonique signe pour la famille koala, acteur direct du volet 289.
- D : koalaplankkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec signature locale.

### 28884 koalagatekit

- Role : Koalas de gommier : porte d acces avec erreurs explicites et reprise a la barre pour la famille koala, acteur direct du volet 289.
- D : koalasealkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec permissions explicites.

### 28885 koalalogkit

- Role : Koalas de gommier : journal avec rotation et lecture rejouable pour la famille koala, acteur direct du volet 289.
- D : koalagatekit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec retention parametree.

### 28886 koalapickkit

- Role : Koalas de gommier : echantillonneur selectif pondere pour la famille koala, acteur direct du volet 289.
- D : koalalogkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec poids ajustables.

### 28887 koalafoldkit

- Role : Koalas de gommier : pliage de cas identiques avec consommation pour la famille koala, acteur direct du volet 289.
- D : koalapickkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec prises finies.

### 28888 koalamarkkit

- Role : Koalas de gommier : marqueur et recherche rapide par empreinte pour la famille koala, acteur direct du volet 289.
- D : koalafoldkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec empreintes stables.

### 28889 koalaguardkit

- Role : Koalas de gommier : sentinelle a seuils avec reprise mesuree pour la famille koala, acteur direct du volet 289.
- D : koalamarkkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec escalation encadree.

### 28890 koalaledgerkit

- Role : Koalas de gommier : etat des evenements horodate pour la famille koala, acteur direct du volet 289.
- D : koalaguardkit, juryledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille koala gagne un mode differentiel avec export nettoye.

## Lot 2889 (Krakens de abysse) (monolithes 28891 a 28900) —

### 28891 krakenplankkit

- Role : Krakens de abysse : cadre de resultats planifies et revus pour la famille kraken, acteur direct du volet 289.
- D : learningkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec jalons coches.

### 28892 krakensealkit

- Role : Krakens de abysse : registre canonique signe pour la famille kraken, acteur direct du volet 289.
- D : krakenplankkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec signature locale.

### 28893 krakengatekit

- Role : Krakens de abysse : porte d acces avec erreurs explicites et reprise a la barre pour la famille kraken, acteur direct du volet 289.
- D : krakensealkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec permissions explicites.

### 28894 krakenlogkit

- Role : Krakens de abysse : journal avec rotation et lecture rejouable pour la famille kraken, acteur direct du volet 289.
- D : krakengatekit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec retention parametree.

### 28895 krakenpickkit

- Role : Krakens de abysse : echantillonneur selectif pondere pour la famille kraken, acteur direct du volet 289.
- D : krakenlogkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec poids ajustables.

### 28896 krakenfoldkit

- Role : Krakens de abysse : pliage de cas identiques avec consommation pour la famille kraken, acteur direct du volet 289.
- D : krakenpickkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec prises finies.

### 28897 krakenmarkkit

- Role : Krakens de abysse : marqueur et recherche rapide par empreinte pour la famille kraken, acteur direct du volet 289.
- D : krakenfoldkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec empreintes stables.

### 28898 krakenguardkit

- Role : Krakens de abysse : sentinelle a seuils avec reprise mesuree pour la famille kraken, acteur direct du volet 289.
- D : krakenmarkkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec escalation encadree.

### 28899 krakenledgerkit

- Role : Krakens de abysse : etat des evenements horodate pour la famille kraken, acteur direct du volet 289.
- D : krakenguardkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ketch, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec export nettoye.

### 28900 krakendrillkit

- Role : Krakens de abysse : exercice complet de bout en bout avec rapport pour la famille kraken, acteur direct du volet 289.
- D : krakenledgerkit, jutedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ketch, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille kraken gagne un mode differentiel avec scenarios tournes.  
Fin du volet 289 (28801 a 28900).