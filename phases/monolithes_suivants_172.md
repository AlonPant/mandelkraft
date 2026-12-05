# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 172 (17101 a 17200)

Volet 172 : 100 monolithes numerotes de 17101 a 17200, dependances et noms verifies mecaniquement contre les volets 1 a 171 (volets 1 a 171), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 171, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 17200.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 171 issus des canvases livres, ranges de 1711 a 1720 avec rappel des volets 1 a 171 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

agraphe|Agraphes de maille  
almanach|Almanachs de carrefours  
alouette|Alouettes de plaine  
amaryllis|Amaryllis de garde  
ammoniac|Ammoniacs de levage  
amphibole|Amphiboles de veille  
andain|Andains de manutention  
antenne|Antennes de portee  
aphelandra|Aphelandras de capture  
aplomb|Aplombs de calage

## Lot 1711 (Agraphes de maille) (monolithes 17101 a 17110) —

### 17101 agraphesealkit

- Role : Agraphes de maille : registre canonique signe pour la famille agraphe, acteur direct du volet 172.
- D : learningkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec signature locale.

### 17102 agraphegatekit

- Role : Agraphes de maille : porte d acces avec erreurs explicites et reprise a la barre pour la famille agraphe, acteur direct du volet 172.
- D : agraphesealkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec permissions explicites.

### 17103 agraphelogkit

- Role : Agraphes de maille : journal avec rotation et lecture rejouable pour la famille agraphe, acteur direct du volet 172.
- D : agraphegatekit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec retention parametree.

### 17104 agraphepickkit

- Role : Agraphes de maille : echantillonneur selectif pondere pour la famille agraphe, acteur direct du volet 172.
- D : agraphelogkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec poids ajustables.

### 17105 agraphefoldkit

- Role : Agraphes de maille : pliage de cas identiques avec consommation pour la famille agraphe, acteur direct du volet 172.
- D : agraphepickkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec prises finies.

### 17106 agraphemarkkit

- Role : Agraphes de maille : marqueur et recherche rapide par empreinte pour la famille agraphe, acteur direct du volet 172.
- D : agraphefoldkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec empreintes stables.

### 17107 agrapheguardkit

- Role : Agraphes de maille : sentinelle a seuils avec reprise mesuree pour la famille agraphe, acteur direct du volet 172.
- D : agraphemarkkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec escalation encadree.

### 17108 agrapheledgerkit

- Role : Agraphes de maille : etat des evenements horodate pour la famille agraphe, acteur direct du volet 172.
- D : agrapheguardkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec export nettoye.

### 17109 agraphedrillkit

- Role : Agraphes de maille : exercice complet de bout en bout avec rapport pour la famille agraphe, acteur direct du volet 172.
- D : agrapheledgerkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec scenarios tournes.

### 17110 agrapheplankkit

- Role : Agraphes de maille : cadre de resultats planifies et revus pour la famille agraphe, acteur direct du volet 172.
- D : agraphedrillkit, choucasplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agraphe gagne un mode differentiel avec jalons coches.

## Lot 1712 (Almanachs de carrefours) (monolithes 17111 a 17120) —

### 17111 almanachgatekit

- Role : Almanachs de carrefours : porte d acces avec erreurs explicites et reprise a la barre pour la famille almanach, acteur direct du volet 172.
- D : learningkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec permissions explicites.

### 17112 almanachlogkit

- Role : Almanachs de carrefours : journal avec rotation et lecture rejouable pour la famille almanach, acteur direct du volet 172.
- D : almanachgatekit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec retention parametree.

### 17113 almanachpickkit

- Role : Almanachs de carrefours : echantillonneur selectif pondere pour la famille almanach, acteur direct du volet 172.
- D : almanachlogkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec poids ajustables.

### 17114 almanachfoldkit

- Role : Almanachs de carrefours : pliage de cas identiques avec consommation pour la famille almanach, acteur direct du volet 172.
- D : almanachpickkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec prises finies.

### 17115 almanachmarkkit

- Role : Almanachs de carrefours : marqueur et recherche rapide par empreinte pour la famille almanach, acteur direct du volet 172.
- D : almanachfoldkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec empreintes stables.

### 17116 almanachguardkit

- Role : Almanachs de carrefours : sentinelle a seuils avec reprise mesuree pour la famille almanach, acteur direct du volet 172.
- D : almanachmarkkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec escalation encadree.

### 17117 almanachledgerkit

- Role : Almanachs de carrefours : etat des evenements horodate pour la famille almanach, acteur direct du volet 172.
- D : almanachguardkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec export nettoye.

### 17118 almanachdrillkit

- Role : Almanachs de carrefours : exercice complet de bout en bout avec rapport pour la famille almanach, acteur direct du volet 172.
- D : almanachledgerkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec scenarios tournes.

### 17119 almanachplankkit

- Role : Almanachs de carrefours : cadre de resultats planifies et revus pour la famille almanach, acteur direct du volet 172.
- D : almanachdrillkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec jalons coches.

### 17120 almanachsealkit

- Role : Almanachs de carrefours : registre canonique signe pour la famille almanach, acteur direct du volet 172.
- D : almanachplankkit, cimentsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille almanach gagne un mode differentiel avec signature locale.

## Lot 1713 (Alouettes de plaine) (monolithes 17121 a 17130) —

### 17121 alouettelogkit

- Role : Alouettes de plaine : journal avec rotation et lecture rejouable pour la famille alouette, acteur direct du volet 172.
- D : learningkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec retention parametree.

### 17122 alouettepickkit

- Role : Alouettes de plaine : echantillonneur selectif pondere pour la famille alouette, acteur direct du volet 172.
- D : alouettelogkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec poids ajustables.

### 17123 alouettefoldkit

- Role : Alouettes de plaine : pliage de cas identiques avec consommation pour la famille alouette, acteur direct du volet 172.
- D : alouettepickkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec prises finies.

### 17124 alouettemarkkit

- Role : Alouettes de plaine : marqueur et recherche rapide par empreinte pour la famille alouette, acteur direct du volet 172.
- D : alouettefoldkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec empreintes stables.

### 17125 alouetteguardkit

- Role : Alouettes de plaine : sentinelle a seuils avec reprise mesuree pour la famille alouette, acteur direct du volet 172.
- D : alouettemarkkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec escalation encadree.

### 17126 alouetteledgerkit

- Role : Alouettes de plaine : etat des evenements horodate pour la famille alouette, acteur direct du volet 172.
- D : alouetteguardkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec export nettoye.

### 17127 alouettedrillkit

- Role : Alouettes de plaine : exercice complet de bout en bout avec rapport pour la famille alouette, acteur direct du volet 172.
- D : alouetteledgerkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec scenarios tournes.

### 17128 alouetteplankkit

- Role : Alouettes de plaine : cadre de resultats planifies et revus pour la famille alouette, acteur direct du volet 172.
- D : alouettedrillkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec jalons coches.

### 17129 alouettesealkit

- Role : Alouettes de plaine : registre canonique signe pour la famille alouette, acteur direct du volet 172.
- D : alouetteplankkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec signature locale.

### 17130 alouettegatekit

- Role : Alouettes de plaine : porte d acces avec erreurs explicites et reprise a la barre pour la famille alouette, acteur direct du volet 172.
- D : alouettesealkit, cimiergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alouette gagne un mode differentiel avec permissions explicites.

## Lot 1714 (Amaryllis de garde) (monolithes 17131 a 17140) —

### 17131 amaryllispickkit

- Role : Amaryllis de garde : echantillonneur selectif pondere pour la famille amaryllis, acteur direct du volet 172.
- D : learningkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec poids ajustables.

### 17132 amaryllisfoldkit

- Role : Amaryllis de garde : pliage de cas identiques avec consommation pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllispickkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec prises finies.

### 17133 amaryllismarkkit

- Role : Amaryllis de garde : marqueur et recherche rapide par empreinte pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllisfoldkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec empreintes stables.

### 17134 amaryllisguardkit

- Role : Amaryllis de garde : sentinelle a seuils avec reprise mesuree pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllismarkkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec escalation encadree.

### 17135 amaryllisledgerkit

- Role : Amaryllis de garde : etat des evenements horodate pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllisguardkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec export nettoye.

### 17136 amaryllisdrillkit

- Role : Amaryllis de garde : exercice complet de bout en bout avec rapport pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllisledgerkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec scenarios tournes.

### 17137 amaryllisplankkit

- Role : Amaryllis de garde : cadre de resultats planifies et revus pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllisdrillkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec jalons coches.

### 17138 amaryllissealkit

- Role : Amaryllis de garde : registre canonique signe pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllisplankkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec signature locale.

### 17139 amaryllisgatekit

- Role : Amaryllis de garde : porte d acces avec erreurs explicites et reprise a la barre pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllissealkit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec permissions explicites.

### 17140 amaryllislogkit

- Role : Amaryllis de garde : journal avec rotation et lecture rejouable pour la famille amaryllis, acteur direct du volet 172.
- D : amaryllisgatekit, circuitlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amaryllis gagne un mode differentiel avec retention parametree.

## Lot 1715 (Ammoniacs de levage) (monolithes 17141 a 17150) —

### 17141 ammoniacfoldkit

- Role : Ammoniacs de levage : pliage de cas identiques avec consommation pour la famille ammoniac, acteur direct du volet 172.
- D : learningkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec prises finies.

### 17142 ammoniacmarkkit

- Role : Ammoniacs de levage : marqueur et recherche rapide par empreinte pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacfoldkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec empreintes stables.

### 17143 ammoniacguardkit

- Role : Ammoniacs de levage : sentinelle a seuils avec reprise mesuree pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacmarkkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec escalation encadree.

### 17144 ammoniacledgerkit

- Role : Ammoniacs de levage : etat des evenements horodate pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacguardkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec export nettoye.

### 17145 ammoniacdrillkit

- Role : Ammoniacs de levage : exercice complet de bout en bout avec rapport pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacledgerkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec scenarios tournes.

### 17146 ammoniacplankkit

- Role : Ammoniacs de levage : cadre de resultats planifies et revus pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacdrillkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec jalons coches.

### 17147 ammoniacsealkit

- Role : Ammoniacs de levage : registre canonique signe pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacplankkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec signature locale.

### 17148 ammoniacgatekit

- Role : Ammoniacs de levage : porte d acces avec erreurs explicites et reprise a la barre pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacsealkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec permissions explicites.

### 17149 ammoniaclogkit

- Role : Ammoniacs de levage : journal avec rotation et lecture rejouable pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniacgatekit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec retention parametree.

### 17150 ammoniacpickkit

- Role : Ammoniacs de levage : echantillonneur selectif pondere pour la famille ammoniac, acteur direct du volet 172.
- D : ammoniaclogkit, citrouillepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ammoniac gagne un mode differentiel avec poids ajustables.

## Lot 1716 (Amphiboles de veille) (monolithes 17151 a 17160) —

### 17151 amphibolemarkkit

- Role : Amphiboles de veille : marqueur et recherche rapide par empreinte pour la famille amphibole, acteur direct du volet 172.
- D : learningkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec empreintes stables.

### 17152 amphiboleguardkit

- Role : Amphiboles de veille : sentinelle a seuils avec reprise mesuree pour la famille amphibole, acteur direct du volet 172.
- D : amphibolemarkkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec escalation encadree.

### 17153 amphiboleledgerkit

- Role : Amphiboles de veille : etat des evenements horodate pour la famille amphibole, acteur direct du volet 172.
- D : amphiboleguardkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec export nettoye.

### 17154 amphiboledrillkit

- Role : Amphiboles de veille : exercice complet de bout en bout avec rapport pour la famille amphibole, acteur direct du volet 172.
- D : amphiboleledgerkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec scenarios tournes.

### 17155 amphiboleplankkit

- Role : Amphiboles de veille : cadre de resultats planifies et revus pour la famille amphibole, acteur direct du volet 172.
- D : amphiboledrillkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec jalons coches.

### 17156 amphibolesealkit

- Role : Amphiboles de veille : registre canonique signe pour la famille amphibole, acteur direct du volet 172.
- D : amphiboleplankkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec signature locale.

### 17157 amphibolegatekit

- Role : Amphiboles de veille : porte d acces avec erreurs explicites et reprise a la barre pour la famille amphibole, acteur direct du volet 172.
- D : amphibolesealkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec permissions explicites.

### 17158 amphibolelogkit

- Role : Amphiboles de veille : journal avec rotation et lecture rejouable pour la famille amphibole, acteur direct du volet 172.
- D : amphibolegatekit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec retention parametree.

### 17159 amphibolepickkit

- Role : Amphiboles de veille : echantillonneur selectif pondere pour la famille amphibole, acteur direct du volet 172.
- D : amphibolelogkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec poids ajustables.

### 17160 amphibolefoldkit

- Role : Amphiboles de veille : pliage de cas identiques avec consommation pour la famille amphibole, acteur direct du volet 172.
- D : amphibolepickkit, cloisonfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille amphibole gagne un mode differentiel avec prises finies.

## Lot 1717 (Andains de manutention) (monolithes 17161 a 17170) —

### 17161 andainguardkit

- Role : Andains de manutention : sentinelle a seuils avec reprise mesuree pour la famille andain, acteur direct du volet 172.
- D : learningkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec escalation encadree.

### 17162 andainledgerkit

- Role : Andains de manutention : etat des evenements horodate pour la famille andain, acteur direct du volet 172.
- D : andainguardkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec export nettoye.

### 17163 andaindrillkit

- Role : Andains de manutention : exercice complet de bout en bout avec rapport pour la famille andain, acteur direct du volet 172.
- D : andainledgerkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec scenarios tournes.

### 17164 andainplankkit

- Role : Andains de manutention : cadre de resultats planifies et revus pour la famille andain, acteur direct du volet 172.
- D : andaindrillkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec jalons coches.

### 17165 andainsealkit

- Role : Andains de manutention : registre canonique signe pour la famille andain, acteur direct du volet 172.
- D : andainplankkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec signature locale.

### 17166 andaingatekit

- Role : Andains de manutention : porte d acces avec erreurs explicites et reprise a la barre pour la famille andain, acteur direct du volet 172.
- D : andainsealkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec permissions explicites.

### 17167 andainlogkit

- Role : Andains de manutention : journal avec rotation et lecture rejouable pour la famille andain, acteur direct du volet 172.
- D : andaingatekit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec retention parametree.

### 17168 andainpickkit

- Role : Andains de manutention : echantillonneur selectif pondere pour la famille andain, acteur direct du volet 172.
- D : andainlogkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec poids ajustables.

### 17169 andainfoldkit

- Role : Andains de manutention : pliage de cas identiques avec consommation pour la famille andain, acteur direct du volet 172.
- D : andainpickkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec prises finies.

### 17170 andainmarkkit

- Role : Andains de manutention : marqueur et recherche rapide par empreinte pour la famille andain, acteur direct du volet 172.
- D : andainfoldkit, coqueretmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille andain gagne un mode differentiel avec empreintes stables.

## Lot 1718 (Antennes de portee) (monolithes 17171 a 17180) —

### 17171 antenneledgerkit

- Role : Antennes de portee : etat des evenements horodate pour la famille antenne, acteur direct du volet 172.
- D : learningkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec export nettoye.

### 17172 antennedrillkit

- Role : Antennes de portee : exercice complet de bout en bout avec rapport pour la famille antenne, acteur direct du volet 172.
- D : antenneledgerkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec scenarios tournes.

### 17173 antenneplankkit

- Role : Antennes de portee : cadre de resultats planifies et revus pour la famille antenne, acteur direct du volet 172.
- D : antennedrillkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec jalons coches.

### 17174 antennesealkit

- Role : Antennes de portee : registre canonique signe pour la famille antenne, acteur direct du volet 172.
- D : antenneplankkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec signature locale.

### 17175 antennegatekit

- Role : Antennes de portee : porte d acces avec erreurs explicites et reprise a la barre pour la famille antenne, acteur direct du volet 172.
- D : antennesealkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec permissions explicites.

### 17176 antennelogkit

- Role : Antennes de portee : journal avec rotation et lecture rejouable pour la famille antenne, acteur direct du volet 172.
- D : antennegatekit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec retention parametree.

### 17177 antennepickkit

- Role : Antennes de portee : echantillonneur selectif pondere pour la famille antenne, acteur direct du volet 172.
- D : antennelogkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec poids ajustables.

### 17178 antennefoldkit

- Role : Antennes de portee : pliage de cas identiques avec consommation pour la famille antenne, acteur direct du volet 172.
- D : antennepickkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec prises finies.

### 17179 antennemarkkit

- Role : Antennes de portee : marqueur et recherche rapide par empreinte pour la famille antenne, acteur direct du volet 172.
- D : antennefoldkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec empreintes stables.

### 17180 antenneguardkit

- Role : Antennes de portee : sentinelle a seuils avec reprise mesuree pour la famille antenne, acteur direct du volet 172.
- D : antennemarkkit, cordeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille antenne gagne un mode differentiel avec escalation encadree.

## Lot 1719 (Aphelandras de capture) (monolithes 17181 a 17190) —

### 17181 aphelandradrillkit

- Role : Aphelandras de capture : exercice complet de bout en bout avec rapport pour la famille aphelandra, acteur direct du volet 172.
- D : learningkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec scenarios tournes.

### 17182 aphelandraplankkit

- Role : Aphelandras de capture : cadre de resultats planifies et revus pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandradrillkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec jalons coches.

### 17183 aphelandrasealkit

- Role : Aphelandras de capture : registre canonique signe pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandraplankkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec signature locale.

### 17184 aphelandragatekit

- Role : Aphelandras de capture : porte d acces avec erreurs explicites et reprise a la barre pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandrasealkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec permissions explicites.

### 17185 aphelandralogkit

- Role : Aphelandras de capture : journal avec rotation et lecture rejouable pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandragatekit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec retention parametree.

### 17186 aphelandrapickkit

- Role : Aphelandras de capture : echantillonneur selectif pondere pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandralogkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec poids ajustables.

### 17187 aphelandrafoldkit

- Role : Aphelandras de capture : pliage de cas identiques avec consommation pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandrapickkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec prises finies.

### 17188 aphelandramarkkit

- Role : Aphelandras de capture : marqueur et recherche rapide par empreinte pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandrafoldkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec empreintes stables.

### 17189 aphelandraguardkit

- Role : Aphelandras de capture : sentinelle a seuils avec reprise mesuree pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandramarkkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec escalation encadree.

### 17190 aphelandraledgerkit

- Role : Aphelandras de capture : etat des evenements horodate pour la famille aphelandra, acteur direct du volet 172.
- D : aphelandraguardkit, corolleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelandra gagne un mode differentiel avec export nettoye.

## Lot 1720 (Aplombs de calage) (monolithes 17191 a 17200) —

### 17191 aplombplankkit

- Role : Aplombs de calage : cadre de resultats planifies et revus pour la famille aplomb, acteur direct du volet 172.
- D : learningkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec jalons coches.

### 17192 aplombsealkit

- Role : Aplombs de calage : registre canonique signe pour la famille aplomb, acteur direct du volet 172.
- D : aplombplankkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec signature locale.

### 17193 aplombgatekit

- Role : Aplombs de calage : porte d acces avec erreurs explicites et reprise a la barre pour la famille aplomb, acteur direct du volet 172.
- D : aplombsealkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec permissions explicites.

### 17194 aplomblogkit

- Role : Aplombs de calage : journal avec rotation et lecture rejouable pour la famille aplomb, acteur direct du volet 172.
- D : aplombgatekit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec retention parametree.

### 17195 aplombpickkit

- Role : Aplombs de calage : echantillonneur selectif pondere pour la famille aplomb, acteur direct du volet 172.
- D : aplomblogkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec poids ajustables.

### 17196 aplombfoldkit

- Role : Aplombs de calage : pliage de cas identiques avec consommation pour la famille aplomb, acteur direct du volet 172.
- D : aplombpickkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec prises finies.

### 17197 aplombmarkkit

- Role : Aplombs de calage : marqueur et recherche rapide par empreinte pour la famille aplomb, acteur direct du volet 172.
- D : aplombfoldkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec empreintes stables.

### 17198 aplombguardkit

- Role : Aplombs de calage : sentinelle a seuils avec reprise mesuree pour la famille aplomb, acteur direct du volet 172.
- D : aplombmarkkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec escalation encadree.

### 17199 aplombledgerkit

- Role : Aplombs de calage : etat des evenements horodate pour la famille aplomb, acteur direct du volet 172.
- D : aplombguardkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec export nettoye.

### 17200 aplombdrillkit

- Role : Aplombs de calage : exercice complet de bout en bout avec rapport pour la famille aplomb, acteur direct du volet 172.
- D : aplombledgerkit, corraldrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplomb gagne un mode differentiel avec scenarios tournes.  
Fin du volet 172 (17101 a 17200).