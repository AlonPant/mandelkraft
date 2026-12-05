# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 302 (30101 a 30200)

Volet 302 : 100 monolithes numerotes de 30101 a 30200, dependances et noms verifies mecaniquement contre les volets 1 a 301 (volets 1 a 301), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 301, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 30200.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 301 issus des canvases livres, ranges de 3010 a 3020 avec rappel des volets 1 a 301 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

xanthate|Xanthates de cuve de flottaison  
xanthine|Xanthines de cristal de laboratoire  
xanthone|Xanthones de extrait de racine  
ximenia|Ximenias de haie de savane  
xiphias|Orangers de xiphiasie  
xylane|Xylanes de sciure de copeau  
xyleme|Xylemes de seve de branche  
xylitol|Xylitols de birch de sucre  
xylophage|Xylophages de galerie de poutre  
xyste|Xystes de alle de colonnade

## Lot 3010 (Xanthates de cuve de flottaison) (monolithes 30101 a 30110) —

### 30101 xanthatesealkit

- Role : Xanthates de cuve de flottaison : registre canonique signe pour la famille xanthate, acteur direct du volet 302.
- D : learningkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec signature locale.

### 30102 xanthategatekit

- Role : Xanthates de cuve de flottaison : porte d acces avec erreurs explicites et reprise a la barre pour la famille xanthate, acteur direct du volet 302.
- D : xanthatesealkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec permissions explicites.

### 30103 xanthatelogkit

- Role : Xanthates de cuve de flottaison : journal avec rotation et lecture rejouable pour la famille xanthate, acteur direct du volet 302.
- D : xanthategatekit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec retention parametree.

### 30104 xanthatepickkit

- Role : Xanthates de cuve de flottaison : echantillonneur selectif pondere pour la famille xanthate, acteur direct du volet 302.
- D : xanthatelogkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec poids ajustables.

### 30105 xanthatefoldkit

- Role : Xanthates de cuve de flottaison : pliage de cas identiques avec consommation pour la famille xanthate, acteur direct du volet 302.
- D : xanthatepickkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec prises finies.

### 30106 xanthatemarkkit

- Role : Xanthates de cuve de flottaison : marqueur et recherche rapide par empreinte pour la famille xanthate, acteur direct du volet 302.
- D : xanthatefoldkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec empreintes stables.

### 30107 xanthateguardkit

- Role : Xanthates de cuve de flottaison : sentinelle a seuils avec reprise mesuree pour la famille xanthate, acteur direct du volet 302.
- D : xanthatemarkkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec escalation encadree.

### 30108 xanthateledgerkit

- Role : Xanthates de cuve de flottaison : etat des evenements horodate pour la famille xanthate, acteur direct du volet 302.
- D : xanthateguardkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec export nettoye.

### 30109 xanthatedrillkit

- Role : Xanthates de cuve de flottaison : exercice complet de bout en bout avec rapport pour la famille xanthate, acteur direct du volet 302.
- D : xanthateledgerkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec scenarios tournes.

### 30110 xanthateplankkit

- Role : Xanthates de cuve de flottaison : cadre de resultats planifies et revus pour la famille xanthate, acteur direct du volet 302.
- D : xanthatedrillkit, wallabyplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthate gagne un mode differentiel avec jalons coches.

## Lot 3011 (Xanthines de cristal de laboratoire) (monolithes 30111 a 30120) —

### 30111 xanthinegatekit

- Role : Xanthines de cristal de laboratoire : porte d acces avec erreurs explicites et reprise a la barre pour la famille xanthine, acteur direct du volet 302.
- D : learningkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec permissions explicites.

### 30112 xanthinelogkit

- Role : Xanthines de cristal de laboratoire : journal avec rotation et lecture rejouable pour la famille xanthine, acteur direct du volet 302.
- D : xanthinegatekit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec retention parametree.

### 30113 xanthinepickkit

- Role : Xanthines de cristal de laboratoire : echantillonneur selectif pondere pour la famille xanthine, acteur direct du volet 302.
- D : xanthinelogkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec poids ajustables.

### 30114 xanthinefoldkit

- Role : Xanthines de cristal de laboratoire : pliage de cas identiques avec consommation pour la famille xanthine, acteur direct du volet 302.
- D : xanthinepickkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec prises finies.

### 30115 xanthinemarkkit

- Role : Xanthines de cristal de laboratoire : marqueur et recherche rapide par empreinte pour la famille xanthine, acteur direct du volet 302.
- D : xanthinefoldkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec empreintes stables.

### 30116 xanthineguardkit

- Role : Xanthines de cristal de laboratoire : sentinelle a seuils avec reprise mesuree pour la famille xanthine, acteur direct du volet 302.
- D : xanthinemarkkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec escalation encadree.

### 30117 xanthineledgerkit

- Role : Xanthines de cristal de laboratoire : etat des evenements horodate pour la famille xanthine, acteur direct du volet 302.
- D : xanthineguardkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec export nettoye.

### 30118 xanthinedrillkit

- Role : Xanthines de cristal de laboratoire : exercice complet de bout en bout avec rapport pour la famille xanthine, acteur direct du volet 302.
- D : xanthineledgerkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec scenarios tournes.

### 30119 xanthineplankkit

- Role : Xanthines de cristal de laboratoire : cadre de resultats planifies et revus pour la famille xanthine, acteur direct du volet 302.
- D : xanthinedrillkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec jalons coches.

### 30120 xanthinesealkit

- Role : Xanthines de cristal de laboratoire : registre canonique signe pour la famille xanthine, acteur direct du volet 302.
- D : xanthineplankkit, waltzsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthine gagne un mode differentiel avec signature locale.

## Lot 3012 (Xanthones de extrait de racine) (monolithes 30121 a 30130) —

### 30121 xanthonelogkit

- Role : Xanthones de extrait de racine : journal avec rotation et lecture rejouable pour la famille xanthone, acteur direct du volet 302.
- D : learningkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec retention parametree.

### 30122 xanthonepickkit

- Role : Xanthones de extrait de racine : echantillonneur selectif pondere pour la famille xanthone, acteur direct du volet 302.
- D : xanthonelogkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec poids ajustables.

### 30123 xanthonefoldkit

- Role : Xanthones de extrait de racine : pliage de cas identiques avec consommation pour la famille xanthone, acteur direct du volet 302.
- D : xanthonepickkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec prises finies.

### 30124 xanthonemarkkit

- Role : Xanthones de extrait de racine : marqueur et recherche rapide par empreinte pour la famille xanthone, acteur direct du volet 302.
- D : xanthonefoldkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec empreintes stables.

### 30125 xanthoneguardkit

- Role : Xanthones de extrait de racine : sentinelle a seuils avec reprise mesuree pour la famille xanthone, acteur direct du volet 302.
- D : xanthonemarkkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec escalation encadree.

### 30126 xanthoneledgerkit

- Role : Xanthones de extrait de racine : etat des evenements horodate pour la famille xanthone, acteur direct du volet 302.
- D : xanthoneguardkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec export nettoye.

### 30127 xanthonedrillkit

- Role : Xanthones de extrait de racine : exercice complet de bout en bout avec rapport pour la famille xanthone, acteur direct du volet 302.
- D : xanthoneledgerkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec scenarios tournes.

### 30128 xanthoneplankkit

- Role : Xanthones de extrait de racine : cadre de resultats planifies et revus pour la famille xanthone, acteur direct du volet 302.
- D : xanthonedrillkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec jalons coches.

### 30129 xanthonesealkit

- Role : Xanthones de extrait de racine : registre canonique signe pour la famille xanthone, acteur direct du volet 302.
- D : xanthoneplankkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec signature locale.

### 30130 xanthonegatekit

- Role : Xanthones de extrait de racine : porte d acces avec erreurs explicites et reprise a la barre pour la famille xanthone, acteur direct du volet 302.
- D : xanthonesealkit, warrengatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xanthone gagne un mode differentiel avec permissions explicites.

## Lot 3013 (Ximenias de haie de savane) (monolithes 30131 a 30140) —

### 30131 ximeniapickkit

- Role : Ximenias de haie de savane : echantillonneur selectif pondere pour la famille ximenia, acteur direct du volet 302.
- D : learningkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec poids ajustables.

### 30132 ximeniafoldkit

- Role : Ximenias de haie de savane : pliage de cas identiques avec consommation pour la famille ximenia, acteur direct du volet 302.
- D : ximeniapickkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec prises finies.

### 30133 ximeniamarkkit

- Role : Ximenias de haie de savane : marqueur et recherche rapide par empreinte pour la famille ximenia, acteur direct du volet 302.
- D : ximeniafoldkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec empreintes stables.

### 30134 ximeniaguardkit

- Role : Ximenias de haie de savane : sentinelle a seuils avec reprise mesuree pour la famille ximenia, acteur direct du volet 302.
- D : ximeniamarkkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec escalation encadree.

### 30135 ximenialedgerkit

- Role : Ximenias de haie de savane : etat des evenements horodate pour la famille ximenia, acteur direct du volet 302.
- D : ximeniaguardkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec export nettoye.

### 30136 ximeniadrillkit

- Role : Ximenias de haie de savane : exercice complet de bout en bout avec rapport pour la famille ximenia, acteur direct du volet 302.
- D : ximenialedgerkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec scenarios tournes.

### 30137 ximeniaplankkit

- Role : Ximenias de haie de savane : cadre de resultats planifies et revus pour la famille ximenia, acteur direct du volet 302.
- D : ximeniadrillkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec jalons coches.

### 30138 ximeniasealkit

- Role : Ximenias de haie de savane : registre canonique signe pour la famille ximenia, acteur direct du volet 302.
- D : ximeniaplankkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec signature locale.

### 30139 ximeniagatekit

- Role : Ximenias de haie de savane : porte d acces avec erreurs explicites et reprise a la barre pour la famille ximenia, acteur direct du volet 302.
- D : ximeniasealkit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec permissions explicites.

### 30140 ximenialogkit

- Role : Ximenias de haie de savane : journal avec rotation et lecture rejouable pour la famille ximenia, acteur direct du volet 302.
- D : ximeniagatekit, weigelialogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ximenia gagne un mode differentiel avec retention parametree.

## Lot 3014 (Orangers de xiphiasie) (monolithes 30141 a 30150) —

### 30141 xiphiasfoldkit

- Role : Orangers de xiphiasie : pliage de cas identiques avec consommation pour la famille xiphias, acteur direct du volet 302.
- D : learningkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec prises finies.

### 30142 xiphiasmarkkit

- Role : Orangers de xiphiasie : marqueur et recherche rapide par empreinte pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasfoldkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec empreintes stables.

### 30143 xiphiasguardkit

- Role : Orangers de xiphiasie : sentinelle a seuils avec reprise mesuree pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasmarkkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec escalation encadree.

### 30144 xiphiasledgerkit

- Role : Orangers de xiphiasie : etat des evenements horodate pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasguardkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec export nettoye.

### 30145 xiphiasdrillkit

- Role : Orangers de xiphiasie : exercice complet de bout en bout avec rapport pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasledgerkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec scenarios tournes.

### 30146 xiphiasplankkit

- Role : Orangers de xiphiasie : cadre de resultats planifies et revus pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasdrillkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec jalons coches.

### 30147 xiphiassealkit

- Role : Orangers de xiphiasie : registre canonique signe pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasplankkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec signature locale.

### 30148 xiphiasgatekit

- Role : Orangers de xiphiasie : porte d acces avec erreurs explicites et reprise a la barre pour la famille xiphias, acteur direct du volet 302.
- D : xiphiassealkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec permissions explicites.

### 30149 xiphiaslogkit

- Role : Orangers de xiphiasie : journal avec rotation et lecture rejouable pour la famille xiphias, acteur direct du volet 302.
- D : xiphiasgatekit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec retention parametree.

### 30150 xiphiaspickkit

- Role : Orangers de xiphiasie : echantillonneur selectif pondere pour la famille xiphias, acteur direct du volet 302.
- D : xiphiaslogkit, whistpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xiphias gagne un mode differentiel avec poids ajustables.

## Lot 3015 (Xylanes de sciure de copeau) (monolithes 30151 a 30160) —

### 30151 xylanemarkkit

- Role : Xylanes de sciure de copeau : marqueur et recherche rapide par empreinte pour la famille xylane, acteur direct du volet 302.
- D : learningkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec empreintes stables.

### 30152 xylaneguardkit

- Role : Xylanes de sciure de copeau : sentinelle a seuils avec reprise mesuree pour la famille xylane, acteur direct du volet 302.
- D : xylanemarkkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec escalation encadree.

### 30153 xylaneledgerkit

- Role : Xylanes de sciure de copeau : etat des evenements horodate pour la famille xylane, acteur direct du volet 302.
- D : xylaneguardkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec export nettoye.

### 30154 xylanedrillkit

- Role : Xylanes de sciure de copeau : exercice complet de bout en bout avec rapport pour la famille xylane, acteur direct du volet 302.
- D : xylaneledgerkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec scenarios tournes.

### 30155 xylaneplankkit

- Role : Xylanes de sciure de copeau : cadre de resultats planifies et revus pour la famille xylane, acteur direct du volet 302.
- D : xylanedrillkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec jalons coches.

### 30156 xylanesealkit

- Role : Xylanes de sciure de copeau : registre canonique signe pour la famille xylane, acteur direct du volet 302.
- D : xylaneplankkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec signature locale.

### 30157 xylanegatekit

- Role : Xylanes de sciure de copeau : porte d acces avec erreurs explicites et reprise a la barre pour la famille xylane, acteur direct du volet 302.
- D : xylanesealkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec permissions explicites.

### 30158 xylanelogkit

- Role : Xylanes de sciure de copeau : journal avec rotation et lecture rejouable pour la famille xylane, acteur direct du volet 302.
- D : xylanegatekit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec retention parametree.

### 30159 xylanepickkit

- Role : Xylanes de sciure de copeau : echantillonneur selectif pondere pour la famille xylane, acteur direct du volet 302.
- D : xylanelogkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec poids ajustables.

### 30160 xylanefoldkit

- Role : Xylanes de sciure de copeau : pliage de cas identiques avec consommation pour la famille xylane, acteur direct du volet 302.
- D : xylanepickkit, wicketfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylane gagne un mode differentiel avec prises finies.

## Lot 3016 (Xylemes de seve de branche) (monolithes 30161 a 30170) —

### 30161 xylemeguardkit

- Role : Xylemes de seve de branche : sentinelle a seuils avec reprise mesuree pour la famille xyleme, acteur direct du volet 302.
- D : learningkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec escalation encadree.

### 30162 xylemeledgerkit

- Role : Xylemes de seve de branche : etat des evenements horodate pour la famille xyleme, acteur direct du volet 302.
- D : xylemeguardkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec export nettoye.

### 30163 xylemedrillkit

- Role : Xylemes de seve de branche : exercice complet de bout en bout avec rapport pour la famille xyleme, acteur direct du volet 302.
- D : xylemeledgerkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec scenarios tournes.

### 30164 xylemeplankkit

- Role : Xylemes de seve de branche : cadre de resultats planifies et revus pour la famille xyleme, acteur direct du volet 302.
- D : xylemedrillkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec jalons coches.

### 30165 xylemesealkit

- Role : Xylemes de seve de branche : registre canonique signe pour la famille xyleme, acteur direct du volet 302.
- D : xylemeplankkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec signature locale.

### 30166 xylemegatekit

- Role : Xylemes de seve de branche : porte d acces avec erreurs explicites et reprise a la barre pour la famille xyleme, acteur direct du volet 302.
- D : xylemesealkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec permissions explicites.

### 30167 xylemelogkit

- Role : Xylemes de seve de branche : journal avec rotation et lecture rejouable pour la famille xyleme, acteur direct du volet 302.
- D : xylemegatekit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec retention parametree.

### 30168 xylemepickkit

- Role : Xylemes de seve de branche : echantillonneur selectif pondere pour la famille xyleme, acteur direct du volet 302.
- D : xylemelogkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec poids ajustables.

### 30169 xylemefoldkit

- Role : Xylemes de seve de branche : pliage de cas identiques avec consommation pour la famille xyleme, acteur direct du volet 302.
- D : xylemepickkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec prises finies.

### 30170 xylememarkkit

- Role : Xylemes de seve de branche : marqueur et recherche rapide par empreinte pour la famille xyleme, acteur direct du volet 302.
- D : xylemefoldkit, wigwammarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyleme gagne un mode differentiel avec empreintes stables.

## Lot 3017 (Xylitols de birch de sucre) (monolithes 30171 a 30180) —

### 30171 xylitolledgerkit

- Role : Xylitols de birch de sucre : etat des evenements horodate pour la famille xylitol, acteur direct du volet 302.
- D : learningkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec export nettoye.

### 30172 xylitoldrillkit

- Role : Xylitols de birch de sucre : exercice complet de bout en bout avec rapport pour la famille xylitol, acteur direct du volet 302.
- D : xylitolledgerkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec scenarios tournes.

### 30173 xylitolplankkit

- Role : Xylitols de birch de sucre : cadre de resultats planifies et revus pour la famille xylitol, acteur direct du volet 302.
- D : xylitoldrillkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec jalons coches.

### 30174 xylitolsealkit

- Role : Xylitols de birch de sucre : registre canonique signe pour la famille xylitol, acteur direct du volet 302.
- D : xylitolplankkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec signature locale.

### 30175 xylitolgatekit

- Role : Xylitols de birch de sucre : porte d acces avec erreurs explicites et reprise a la barre pour la famille xylitol, acteur direct du volet 302.
- D : xylitolsealkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec permissions explicites.

### 30176 xylitollogkit

- Role : Xylitols de birch de sucre : journal avec rotation et lecture rejouable pour la famille xylitol, acteur direct du volet 302.
- D : xylitolgatekit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec retention parametree.

### 30177 xylitolpickkit

- Role : Xylitols de birch de sucre : echantillonneur selectif pondere pour la famille xylitol, acteur direct du volet 302.
- D : xylitollogkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec poids ajustables.

### 30178 xylitolfoldkit

- Role : Xylitols de birch de sucre : pliage de cas identiques avec consommation pour la famille xylitol, acteur direct du volet 302.
- D : xylitolpickkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec prises finies.

### 30179 xylitolmarkkit

- Role : Xylitols de birch de sucre : marqueur et recherche rapide par empreinte pour la famille xylitol, acteur direct du volet 302.
- D : xylitolfoldkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec empreintes stables.

### 30180 xylitolguardkit

- Role : Xylitols de birch de sucre : sentinelle a seuils avec reprise mesuree pour la famille xylitol, acteur direct du volet 302.
- D : xylitolmarkkit, wokguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylitol gagne un mode differentiel avec escalation encadree.

## Lot 3018 (Xylophages de galerie de poutre) (monolithes 30181 a 30190) —

### 30181 xylophagedrillkit

- Role : Xylophages de galerie de poutre : exercice complet de bout en bout avec rapport pour la famille xylophage, acteur direct du volet 302.
- D : learningkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec scenarios tournes.

### 30182 xylophageplankkit

- Role : Xylophages de galerie de poutre : cadre de resultats planifies et revus pour la famille xylophage, acteur direct du volet 302.
- D : xylophagedrillkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec jalons coches.

### 30183 xylophagesealkit

- Role : Xylophages de galerie de poutre : registre canonique signe pour la famille xylophage, acteur direct du volet 302.
- D : xylophageplankkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec signature locale.

### 30184 xylophagegatekit

- Role : Xylophages de galerie de poutre : porte d acces avec erreurs explicites et reprise a la barre pour la famille xylophage, acteur direct du volet 302.
- D : xylophagesealkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec permissions explicites.

### 30185 xylophagelogkit

- Role : Xylophages de galerie de poutre : journal avec rotation et lecture rejouable pour la famille xylophage, acteur direct du volet 302.
- D : xylophagegatekit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec retention parametree.

### 30186 xylophagepickkit

- Role : Xylophages de galerie de poutre : echantillonneur selectif pondere pour la famille xylophage, acteur direct du volet 302.
- D : xylophagelogkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec poids ajustables.

### 30187 xylophagefoldkit

- Role : Xylophages de galerie de poutre : pliage de cas identiques avec consommation pour la famille xylophage, acteur direct du volet 302.
- D : xylophagepickkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec prises finies.

### 30188 xylophagemarkkit

- Role : Xylophages de galerie de poutre : marqueur et recherche rapide par empreinte pour la famille xylophage, acteur direct du volet 302.
- D : xylophagefoldkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec empreintes stables.

### 30189 xylophageguardkit

- Role : Xylophages de galerie de poutre : sentinelle a seuils avec reprise mesuree pour la famille xylophage, acteur direct du volet 302.
- D : xylophagemarkkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec escalation encadree.

### 30190 xylophageledgerkit

- Role : Xylophages de galerie de poutre : etat des evenements horodate pour la famille xylophage, acteur direct du volet 302.
- D : xylophageguardkit, wolframledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophage gagne un mode differentiel avec export nettoye.

## Lot 3019 (Xystes de alle de colonnade) (monolithes 30191 a 30200) —

### 30191 xysteplankkit

- Role : Xystes de alle de colonnade : cadre de resultats planifies et revus pour la famille xyste, acteur direct du volet 302.
- D : learningkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec jalons coches.

### 30192 xystesealkit

- Role : Xystes de alle de colonnade : registre canonique signe pour la famille xyste, acteur direct du volet 302.
- D : xysteplankkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec signature locale.

### 30193 xystegatekit

- Role : Xystes de alle de colonnade : porte d acces avec erreurs explicites et reprise a la barre pour la famille xyste, acteur direct du volet 302.
- D : xystesealkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec permissions explicites.

### 30194 xystelogkit

- Role : Xystes de alle de colonnade : journal avec rotation et lecture rejouable pour la famille xyste, acteur direct du volet 302.
- D : xystegatekit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec retention parametree.

### 30195 xystepickkit

- Role : Xystes de alle de colonnade : echantillonneur selectif pondere pour la famille xyste, acteur direct du volet 302.
- D : xystelogkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec poids ajustables.

### 30196 xystefoldkit

- Role : Xystes de alle de colonnade : pliage de cas identiques avec consommation pour la famille xyste, acteur direct du volet 302.
- D : xystepickkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec prises finies.

### 30197 xystemarkkit

- Role : Xystes de alle de colonnade : marqueur et recherche rapide par empreinte pour la famille xyste, acteur direct du volet 302.
- D : xystefoldkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec empreintes stables.

### 30198 xysteguardkit

- Role : Xystes de alle de colonnade : sentinelle a seuils avec reprise mesuree pour la famille xyste, acteur direct du volet 302.
- D : xystemarkkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec escalation encadree.

### 30199 xysteledgerkit

- Role : Xystes de alle de colonnade : etat des evenements horodate pour la famille xyste, acteur direct du volet 302.
- D : xysteguardkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, xiphias, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec export nettoye.

### 30200 xystedrillkit

- Role : Xystes de alle de colonnade : exercice complet de bout en bout avec rapport pour la famille xyste, acteur direct du volet 302.
- D : xysteledgerkit, wombatdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, xiphias, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xyste gagne un mode differentiel avec scenarios tournes.  
Fin du volet 302 (30101 a 30200).