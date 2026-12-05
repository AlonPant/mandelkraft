# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 262 (26101 a 26200)

Volet 262 : 100 monolithes numerotes de 26101 a 26200, dependances et noms verifies mecaniquement contre les volets 1 a 261 (volets 1 a 261), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 261, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26200.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 261 issus des canvases livres, ranges de 2610 a 2620 avec rappel des volets 1 a 261 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

sable|Sables de rivage  
sablier|Sabliers de quai  
sabot|Sabots de cheval  
sachet|Sachets de herboriste  
sampan|Sampans de rade  
sanglier|Sangliers de hallier  
sapin|Sapins de sapiniere  
sarcophage|Sarcophages de crypte  
sardine|Sardines de boite  
sarments|Sarments de cep

## Lot 2610 (Sables de rivage) (monolithes 26101 a 26110) —

### 26101 sablesealkit

- Role : Sables de rivage : registre canonique signe pour la famille sable, acteur direct du volet 262.
- D : learningkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec signature locale.

### 26102 sablegatekit

- Role : Sables de rivage : porte d acces avec erreurs explicites et reprise a la barre pour la famille sable, acteur direct du volet 262.
- D : sablesealkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec permissions explicites.

### 26103 sablelogkit

- Role : Sables de rivage : journal avec rotation et lecture rejouable pour la famille sable, acteur direct du volet 262.
- D : sablegatekit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec retention parametree.

### 26104 sablepickkit

- Role : Sables de rivage : echantillonneur selectif pondere pour la famille sable, acteur direct du volet 262.
- D : sablelogkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec poids ajustables.

### 26105 sablefoldkit

- Role : Sables de rivage : pliage de cas identiques avec consommation pour la famille sable, acteur direct du volet 262.
- D : sablepickkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec prises finies.

### 26106 sablemarkkit

- Role : Sables de rivage : marqueur et recherche rapide par empreinte pour la famille sable, acteur direct du volet 262.
- D : sablefoldkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec empreintes stables.

### 26107 sableguardkit

- Role : Sables de rivage : sentinelle a seuils avec reprise mesuree pour la famille sable, acteur direct du volet 262.
- D : sablemarkkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec escalation encadree.

### 26108 sableledgerkit

- Role : Sables de rivage : etat des evenements horodate pour la famille sable, acteur direct du volet 262.
- D : sableguardkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec export nettoye.

### 26109 sabledrillkit

- Role : Sables de rivage : exercice complet de bout en bout avec rapport pour la famille sable, acteur direct du volet 262.
- D : sableledgerkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec scenarios tournes.

### 26110 sableplankkit

- Role : Sables de rivage : cadre de resultats planifies et revus pour la famille sable, acteur direct du volet 262.
- D : sabledrillkit, recolteplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sable gagne un mode differentiel avec jalons coches.

## Lot 2611 (Sabliers de quai) (monolithes 26111 a 26120) —

### 26111 sabliergatekit

- Role : Sabliers de quai : porte d acces avec erreurs explicites et reprise a la barre pour la famille sablier, acteur direct du volet 262.
- D : learningkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec permissions explicites.

### 26112 sablierlogkit

- Role : Sabliers de quai : journal avec rotation et lecture rejouable pour la famille sablier, acteur direct du volet 262.
- D : sabliergatekit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec retention parametree.

### 26113 sablierpickkit

- Role : Sabliers de quai : echantillonneur selectif pondere pour la famille sablier, acteur direct du volet 262.
- D : sablierlogkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec poids ajustables.

### 26114 sablierfoldkit

- Role : Sabliers de quai : pliage de cas identiques avec consommation pour la famille sablier, acteur direct du volet 262.
- D : sablierpickkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec prises finies.

### 26115 sabliermarkkit

- Role : Sabliers de quai : marqueur et recherche rapide par empreinte pour la famille sablier, acteur direct du volet 262.
- D : sablierfoldkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec empreintes stables.

### 26116 sablierguardkit

- Role : Sabliers de quai : sentinelle a seuils avec reprise mesuree pour la famille sablier, acteur direct du volet 262.
- D : sabliermarkkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec escalation encadree.

### 26117 sablierledgerkit

- Role : Sabliers de quai : etat des evenements horodate pour la famille sablier, acteur direct du volet 262.
- D : sablierguardkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec export nettoye.

### 26118 sablierdrillkit

- Role : Sabliers de quai : exercice complet de bout en bout avec rapport pour la famille sablier, acteur direct du volet 262.
- D : sablierledgerkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec scenarios tournes.

### 26119 sablierplankkit

- Role : Sabliers de quai : cadre de resultats planifies et revus pour la famille sablier, acteur direct du volet 262.
- D : sablierdrillkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec jalons coches.

### 26120 sabliersealkit

- Role : Sabliers de quai : registre canonique signe pour la famille sablier, acteur direct du volet 262.
- D : sablierplankkit, refugesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sablier gagne un mode differentiel avec signature locale.

## Lot 2612 (Sabots de cheval) (monolithes 26121 a 26130) —

### 26121 sabotlogkit

- Role : Sabots de cheval : journal avec rotation et lecture rejouable pour la famille sabot, acteur direct du volet 262.
- D : learningkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec retention parametree.

### 26122 sabotpickkit

- Role : Sabots de cheval : echantillonneur selectif pondere pour la famille sabot, acteur direct du volet 262.
- D : sabotlogkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec poids ajustables.

### 26123 sabotfoldkit

- Role : Sabots de cheval : pliage de cas identiques avec consommation pour la famille sabot, acteur direct du volet 262.
- D : sabotpickkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec prises finies.

### 26124 sabotmarkkit

- Role : Sabots de cheval : marqueur et recherche rapide par empreinte pour la famille sabot, acteur direct du volet 262.
- D : sabotfoldkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec empreintes stables.

### 26125 sabotguardkit

- Role : Sabots de cheval : sentinelle a seuils avec reprise mesuree pour la famille sabot, acteur direct du volet 262.
- D : sabotmarkkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec escalation encadree.

### 26126 sabotledgerkit

- Role : Sabots de cheval : etat des evenements horodate pour la famille sabot, acteur direct du volet 262.
- D : sabotguardkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec export nettoye.

### 26127 sabotdrillkit

- Role : Sabots de cheval : exercice complet de bout en bout avec rapport pour la famille sabot, acteur direct du volet 262.
- D : sabotledgerkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec scenarios tournes.

### 26128 sabotplankkit

- Role : Sabots de cheval : cadre de resultats planifies et revus pour la famille sabot, acteur direct du volet 262.
- D : sabotdrillkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec jalons coches.

### 26129 sabotsealkit

- Role : Sabots de cheval : registre canonique signe pour la famille sabot, acteur direct du volet 262.
- D : sabotplankkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec signature locale.

### 26130 sabotgatekit

- Role : Sabots de cheval : porte d acces avec erreurs explicites et reprise a la barre pour la famille sabot, acteur direct du volet 262.
- D : sabotsealkit, reliuregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sabot gagne un mode differentiel avec permissions explicites.

## Lot 2613 (Sachets de herboriste) (monolithes 26131 a 26140) —

### 26131 sachetpickkit

- Role : Sachets de herboriste : echantillonneur selectif pondere pour la famille sachet, acteur direct du volet 262.
- D : learningkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec poids ajustables.

### 26132 sachetfoldkit

- Role : Sachets de herboriste : pliage de cas identiques avec consommation pour la famille sachet, acteur direct du volet 262.
- D : sachetpickkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec prises finies.

### 26133 sachetmarkkit

- Role : Sachets de herboriste : marqueur et recherche rapide par empreinte pour la famille sachet, acteur direct du volet 262.
- D : sachetfoldkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec empreintes stables.

### 26134 sachetguardkit

- Role : Sachets de herboriste : sentinelle a seuils avec reprise mesuree pour la famille sachet, acteur direct du volet 262.
- D : sachetmarkkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec escalation encadree.

### 26135 sachetledgerkit

- Role : Sachets de herboriste : etat des evenements horodate pour la famille sachet, acteur direct du volet 262.
- D : sachetguardkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec export nettoye.

### 26136 sachetdrillkit

- Role : Sachets de herboriste : exercice complet de bout en bout avec rapport pour la famille sachet, acteur direct du volet 262.
- D : sachetledgerkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec scenarios tournes.

### 26137 sachetplankkit

- Role : Sachets de herboriste : cadre de resultats planifies et revus pour la famille sachet, acteur direct du volet 262.
- D : sachetdrillkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec jalons coches.

### 26138 sachetsealkit

- Role : Sachets de herboriste : registre canonique signe pour la famille sachet, acteur direct du volet 262.
- D : sachetplankkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec signature locale.

### 26139 sachetgatekit

- Role : Sachets de herboriste : porte d acces avec erreurs explicites et reprise a la barre pour la famille sachet, acteur direct du volet 262.
- D : sachetsealkit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec permissions explicites.

### 26140 sachetlogkit

- Role : Sachets de herboriste : journal avec rotation et lecture rejouable pour la famille sachet, acteur direct du volet 262.
- D : sachetgatekit, remorquelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sachet gagne un mode differentiel avec retention parametree.

## Lot 2614 (Sampans de rade) (monolithes 26141 a 26150) —

### 26141 sampanfoldkit

- Role : Sampans de rade : pliage de cas identiques avec consommation pour la famille sampan, acteur direct du volet 262.
- D : learningkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec prises finies.

### 26142 sampanmarkkit

- Role : Sampans de rade : marqueur et recherche rapide par empreinte pour la famille sampan, acteur direct du volet 262.
- D : sampanfoldkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec empreintes stables.

### 26143 sampanguardkit

- Role : Sampans de rade : sentinelle a seuils avec reprise mesuree pour la famille sampan, acteur direct du volet 262.
- D : sampanmarkkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec escalation encadree.

### 26144 sampanledgerkit

- Role : Sampans de rade : etat des evenements horodate pour la famille sampan, acteur direct du volet 262.
- D : sampanguardkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec export nettoye.

### 26145 sampandrillkit

- Role : Sampans de rade : exercice complet de bout en bout avec rapport pour la famille sampan, acteur direct du volet 262.
- D : sampanledgerkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec scenarios tournes.

### 26146 sampanplankkit

- Role : Sampans de rade : cadre de resultats planifies et revus pour la famille sampan, acteur direct du volet 262.
- D : sampandrillkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec jalons coches.

### 26147 sampansealkit

- Role : Sampans de rade : registre canonique signe pour la famille sampan, acteur direct du volet 262.
- D : sampanplankkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec signature locale.

### 26148 sampangatekit

- Role : Sampans de rade : porte d acces avec erreurs explicites et reprise a la barre pour la famille sampan, acteur direct du volet 262.
- D : sampansealkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec permissions explicites.

### 26149 sampanlogkit

- Role : Sampans de rade : journal avec rotation et lecture rejouable pour la famille sampan, acteur direct du volet 262.
- D : sampangatekit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec retention parametree.

### 26150 sampanpickkit

- Role : Sampans de rade : echantillonneur selectif pondere pour la famille sampan, acteur direct du volet 262.
- D : sampanlogkit, rempartpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sampan gagne un mode differentiel avec poids ajustables.

## Lot 2615 (Sangliers de hallier) (monolithes 26151 a 26160) —

### 26151 sangliermarkkit

- Role : Sangliers de hallier : marqueur et recherche rapide par empreinte pour la famille sanglier, acteur direct du volet 262.
- D : learningkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec empreintes stables.

### 26152 sanglierguardkit

- Role : Sangliers de hallier : sentinelle a seuils avec reprise mesuree pour la famille sanglier, acteur direct du volet 262.
- D : sangliermarkkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec escalation encadree.

### 26153 sanglierledgerkit

- Role : Sangliers de hallier : etat des evenements horodate pour la famille sanglier, acteur direct du volet 262.
- D : sanglierguardkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec export nettoye.

### 26154 sanglierdrillkit

- Role : Sangliers de hallier : exercice complet de bout en bout avec rapport pour la famille sanglier, acteur direct du volet 262.
- D : sanglierledgerkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec scenarios tournes.

### 26155 sanglierplankkit

- Role : Sangliers de hallier : cadre de resultats planifies et revus pour la famille sanglier, acteur direct du volet 262.
- D : sanglierdrillkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec jalons coches.

### 26156 sangliersealkit

- Role : Sangliers de hallier : registre canonique signe pour la famille sanglier, acteur direct du volet 262.
- D : sanglierplankkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec signature locale.

### 26157 sangliergatekit

- Role : Sangliers de hallier : porte d acces avec erreurs explicites et reprise a la barre pour la famille sanglier, acteur direct du volet 262.
- D : sangliersealkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec permissions explicites.

### 26158 sanglierlogkit

- Role : Sangliers de hallier : journal avec rotation et lecture rejouable pour la famille sanglier, acteur direct du volet 262.
- D : sangliergatekit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec retention parametree.

### 26159 sanglierpickkit

- Role : Sangliers de hallier : echantillonneur selectif pondere pour la famille sanglier, acteur direct du volet 262.
- D : sanglierlogkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec poids ajustables.

### 26160 sanglierfoldkit

- Role : Sangliers de hallier : pliage de cas identiques avec consommation pour la famille sanglier, acteur direct du volet 262.
- D : sanglierpickkit, rentefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sanglier gagne un mode differentiel avec prises finies.

## Lot 2616 (Sapins de sapiniere) (monolithes 26161 a 26170) —

### 26161 sapinguardkit

- Role : Sapins de sapiniere : sentinelle a seuils avec reprise mesuree pour la famille sapin, acteur direct du volet 262.
- D : learningkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec escalation encadree.

### 26162 sapinledgerkit

- Role : Sapins de sapiniere : etat des evenements horodate pour la famille sapin, acteur direct du volet 262.
- D : sapinguardkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec export nettoye.

### 26163 sapindrillkit

- Role : Sapins de sapiniere : exercice complet de bout en bout avec rapport pour la famille sapin, acteur direct du volet 262.
- D : sapinledgerkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec scenarios tournes.

### 26164 sapinplankkit

- Role : Sapins de sapiniere : cadre de resultats planifies et revus pour la famille sapin, acteur direct du volet 262.
- D : sapindrillkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec jalons coches.

### 26165 sapinsealkit

- Role : Sapins de sapiniere : registre canonique signe pour la famille sapin, acteur direct du volet 262.
- D : sapinplankkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec signature locale.

### 26166 sapingatekit

- Role : Sapins de sapiniere : porte d acces avec erreurs explicites et reprise a la barre pour la famille sapin, acteur direct du volet 262.
- D : sapinsealkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec permissions explicites.

### 26167 sapinlogkit

- Role : Sapins de sapiniere : journal avec rotation et lecture rejouable pour la famille sapin, acteur direct du volet 262.
- D : sapingatekit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec retention parametree.

### 26168 sapinpickkit

- Role : Sapins de sapiniere : echantillonneur selectif pondere pour la famille sapin, acteur direct du volet 262.
- D : sapinlogkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec poids ajustables.

### 26169 sapinfoldkit

- Role : Sapins de sapiniere : pliage de cas identiques avec consommation pour la famille sapin, acteur direct du volet 262.
- D : sapinpickkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec prises finies.

### 26170 sapinmarkkit

- Role : Sapins de sapiniere : marqueur et recherche rapide par empreinte pour la famille sapin, acteur direct du volet 262.
- D : sapinfoldkit, rhumbmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sapin gagne un mode differentiel avec empreintes stables.

## Lot 2617 (Sarcophages de crypte) (monolithes 26171 a 26180) —

### 26171 sarcophageledgerkit

- Role : Sarcophages de crypte : etat des evenements horodate pour la famille sarcophage, acteur direct du volet 262.
- D : learningkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec export nettoye.

### 26172 sarcophagedrillkit

- Role : Sarcophages de crypte : exercice complet de bout en bout avec rapport pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophageledgerkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec scenarios tournes.

### 26173 sarcophageplankkit

- Role : Sarcophages de crypte : cadre de resultats planifies et revus pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagedrillkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec jalons coches.

### 26174 sarcophagesealkit

- Role : Sarcophages de crypte : registre canonique signe pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophageplankkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec signature locale.

### 26175 sarcophagegatekit

- Role : Sarcophages de crypte : porte d acces avec erreurs explicites et reprise a la barre pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagesealkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec permissions explicites.

### 26176 sarcophagelogkit

- Role : Sarcophages de crypte : journal avec rotation et lecture rejouable pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagegatekit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec retention parametree.

### 26177 sarcophagepickkit

- Role : Sarcophages de crypte : echantillonneur selectif pondere pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagelogkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec poids ajustables.

### 26178 sarcophagefoldkit

- Role : Sarcophages de crypte : pliage de cas identiques avec consommation pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagepickkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec prises finies.

### 26179 sarcophagemarkkit

- Role : Sarcophages de crypte : marqueur et recherche rapide par empreinte pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagefoldkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec empreintes stables.

### 26180 sarcophageguardkit

- Role : Sarcophages de crypte : sentinelle a seuils avec reprise mesuree pour la famille sarcophage, acteur direct du volet 262.
- D : sarcophagemarkkit, rideauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarcophage gagne un mode differentiel avec escalation encadree.

## Lot 2618 (Sardines de boite) (monolithes 26181 a 26190) —

### 26181 sardinedrillkit

- Role : Sardines de boite : exercice complet de bout en bout avec rapport pour la famille sardine, acteur direct du volet 262.
- D : learningkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec scenarios tournes.

### 26182 sardineplankkit

- Role : Sardines de boite : cadre de resultats planifies et revus pour la famille sardine, acteur direct du volet 262.
- D : sardinedrillkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec jalons coches.

### 26183 sardinesealkit

- Role : Sardines de boite : registre canonique signe pour la famille sardine, acteur direct du volet 262.
- D : sardineplankkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec signature locale.

### 26184 sardinegatekit

- Role : Sardines de boite : porte d acces avec erreurs explicites et reprise a la barre pour la famille sardine, acteur direct du volet 262.
- D : sardinesealkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec permissions explicites.

### 26185 sardinelogkit

- Role : Sardines de boite : journal avec rotation et lecture rejouable pour la famille sardine, acteur direct du volet 262.
- D : sardinegatekit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec retention parametree.

### 26186 sardinepickkit

- Role : Sardines de boite : echantillonneur selectif pondere pour la famille sardine, acteur direct du volet 262.
- D : sardinelogkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec poids ajustables.

### 26187 sardinefoldkit

- Role : Sardines de boite : pliage de cas identiques avec consommation pour la famille sardine, acteur direct du volet 262.
- D : sardinepickkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec prises finies.

### 26188 sardinemarkkit

- Role : Sardines de boite : marqueur et recherche rapide par empreinte pour la famille sardine, acteur direct du volet 262.
- D : sardinefoldkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec empreintes stables.

### 26189 sardineguardkit

- Role : Sardines de boite : sentinelle a seuils avec reprise mesuree pour la famille sardine, acteur direct du volet 262.
- D : sardinemarkkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec escalation encadree.

### 26190 sardineledgerkit

- Role : Sardines de boite : etat des evenements horodate pour la famille sardine, acteur direct du volet 262.
- D : sardineguardkit, rinceauledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sardine gagne un mode differentiel avec export nettoye.

## Lot 2619 (Sarments de cep) (monolithes 26191 a 26200) —

### 26191 sarmentsplankkit

- Role : Sarments de cep : cadre de resultats planifies et revus pour la famille sarments, acteur direct du volet 262.
- D : learningkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec jalons coches.

### 26192 sarmentssealkit

- Role : Sarments de cep : registre canonique signe pour la famille sarments, acteur direct du volet 262.
- D : sarmentsplankkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec signature locale.

### 26193 sarmentsgatekit

- Role : Sarments de cep : porte d acces avec erreurs explicites et reprise a la barre pour la famille sarments, acteur direct du volet 262.
- D : sarmentssealkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec permissions explicites.

### 26194 sarmentslogkit

- Role : Sarments de cep : journal avec rotation et lecture rejouable pour la famille sarments, acteur direct du volet 262.
- D : sarmentsgatekit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec retention parametree.

### 26195 sarmentspickkit

- Role : Sarments de cep : echantillonneur selectif pondere pour la famille sarments, acteur direct du volet 262.
- D : sarmentslogkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec poids ajustables.

### 26196 sarmentsfoldkit

- Role : Sarments de cep : pliage de cas identiques avec consommation pour la famille sarments, acteur direct du volet 262.
- D : sarmentspickkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec prises finies.

### 26197 sarmentsmarkkit

- Role : Sarments de cep : marqueur et recherche rapide par empreinte pour la famille sarments, acteur direct du volet 262.
- D : sarmentsfoldkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec empreintes stables.

### 26198 sarmentsguardkit

- Role : Sarments de cep : sentinelle a seuils avec reprise mesuree pour la famille sarments, acteur direct du volet 262.
- D : sarmentsmarkkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec escalation encadree.

### 26199 sarmentsledgerkit

- Role : Sarments de cep : etat des evenements horodate pour la famille sarments, acteur direct du volet 262.
- D : sarmentsguardkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec export nettoye.

### 26200 sarmentsdrillkit

- Role : Sarments de cep : exercice complet de bout en bout avec rapport pour la famille sarments, acteur direct du volet 262.
- D : sarmentsledgerkit, viandedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille sarments gagne un mode differentiel avec scenarios tournes.  
Fin du volet 262 (26101 a 26200).