# Revue fine : Mandelkraft_GodotBridge.ps1

Revue ligne a ligne du pont HTTP local (60 lignes a la revue, version sans
marqueur de version). Objectif : zero bug au runtime, comportement degrade
previsible, instructions exploitables par les autres agents.

## Contexte et contrat du composant

- Pont HTTP mono-thread en ecoute sur 127.0.0.1 uniquement (aucune exposition
  reseau : conforme a la politique du depot, a preserver).
- Routes : `/health` (statut + compteur de requetes + horodatage UTC),
  `/ping` (pong), `/stop` (arret propre), 404 sinon.
- Lance par `Mandelkraft_Orchestrator.ps1` (etape 2), sante sondee toutes les
  5 s sur `/health` ; l orchestrateur tue et relance le processus du pont
  apres 3 sondages muets (corrige en PR #51).

## Constats de la revue (version d origine)

| #  | Severite | Constat |
|----|----------|---------|
| C1 | moyen    | Echec de demarrage non gere : si le port est deja occupe, `$Listener.Start()` leve une exception non captee (try/finally sans catch) ; le processus meurt avec une pile brute et l orchestrateur entre dans une boucle de relances vouees a l echec, bruyantes. |
| C2 | moyen    | `$Ctx.Request.Url` peut etre `$null` sur une requete malformee ; la NullReferenceException est comptee comme echec consecutif : 10 requetes invalides (client bugge ou scan local) tuent le pont. |
| C3 | faible   | Seul le prefixe `http://127.0.0.1:$Port/` est declare : un client utilisant `localhost:$Port` ouvre une connexion que http.sys n associe a aucun prefixe (comportement incoherent cote client). |
| C4 | faible   | JSON construit par concatenation avec `[char]123` / `[char]125` : fonctionne, mais illisible et fragile a maintenir ; les accolades n exigent aucun echappement dans les chaines PowerShell. |
| C5 | faible   | Aucun marqueur de version (ni en-tete de script, ni champ dans `/health`) : impossible de savoir quelle version du pont tourne depuis un diagnostic. |
| C6 | info/secu | `/stop` sans authentification : tout processus local peut arreter le pont. Acceptable pour un pont loopback local ; voir instructions I2 si durcissement voulu. |
| C7 | info     | `GetContext()` est bloquant sans timeout : choix volontaire (mono-thread), a documenter pour eviter qu un agent le "corrige" en async sans besoin. |
| C8 | info/test | Aucun test automatise du pont (routes, arret propre). |

## Corrections appliquees (v2, PR separee)

- C1 : demarrage isole dans un try/catch dedie ; en cas d echec (port occupe),
  message clair `[PONT] demarrage impossible` + `exit 1` (code distinct, pile
  absente) ; retente avec 127.0.0.1 seul si la double reservation echoue.
- C2 : garde `$null` sur `Request.Url` -> reponse 400 vide, la requete
  malformee ne compte plus comme un echec consecutif.
- C3 : prefixe `http://localhost:$Port/` ajoute a cote de `127.0.0.1` (avec
  repli automatique si la reservation localhost manque).
- C4 : JSON ecrit directement entre guillemets simples ; `$Ob`/`$Cb`
  supprimes.
- C5 : en-tete de script versionne (v2) + champ `"version"` dans `/health`.

## Instructions pour les autres agents (I1 a I6)

- I1 (contrat reseau) : le pont doit RESTER en ecoute loopback uniquement
  (127.0.0.1 / localhost). N ajoutez aucun prefixe `+`, `*` ni d adresse
  externe ; c est une regle de securite du projet.
- I2 (durcissement optionnel) : si un jour `/stop` doit etre protege,
  proposer un jeton partage : l orchestrateur genere un jeton aleatoire,
  le passe au pont via argument et le joint a ses requetes ; refuser les
  appels sans jeton avec 403. Ne pas implementer a moitie.
- I3 (compat orchestrateur) : toute modification de `/health` doit garder
  `"status":"ok"` et le code 200 : l orchestrateur (et StatusOnly) teste
  uniquement le code de reponse ; les champs ajoutes doivent rester additifs.
- I4 (tests) : pour valider manuellement : lancer le pont, puis
  `Invoke-WebRequest http://127.0.0.1:8765/health` (200, JSON avec version),
  `/ping` (pong), une route inconnue (404), puis `/stop` (le processus se
  termine avec le message `[PONT] pont arrete`). Si un harnais PowerShell
  est introduit (voir job CI `outils_powershell`), y ajouter ces 4 sondes.
- I5 (style depot) : ASCII pur, fins de ligne CRLF, pas de `Set-StrictMode`
  ajoute sans traiter les variables potentiellement indefinies (c est ce qui
  a casse Mandelkraft_Environment.ps1, corrige en PR #47).
- I6 (changement de port) : si le port par defaut change, le changer AUSSI
  dans `Mandelkraft_Orchestrator.ps1` (`$BridgePort`) et dans les sondes de
  sante ; sinon le pont demarre sur un port que personne ne sonde et la
  boucle de relance s enclenche pour rien.

## Suivi

- v1 : version d origine (revue faite, C1-C5 corriges en v2).
- v2 : corrections C1-C5 (PR du pont, meme periode que cette revue).
- Reste ouvert (non bloque) : I2 (jeton /stop), I4 (harnais de tests).- Reste ouvert (non bloque) : I2 (jeton /stop), I4 (harnais de tests).

## Complement CI (post-revue)

- C9 (banc CI, hors perimetre du pont) : depuis les fusions ENet/netkit/UI
  et le passage du banc en 6 shards (`ci/banc_tests.gd` v2.2 + matrix
  `shard: [0..5]`, timeout 40 min), les shards du banc Godot echouent tous
  a ~40 min pendant l etape "Banc de tests res://tests" (annulation
  timeout), y compris sur les runs de main ; le banc passait en ~26 s le
  matin meme. Le banc v2.2 execute 295 tests en gabarit B (sous-processus
  Godot via `OS.execute` bloquant, sans timeout par sous-processus) : un
  seul sous-processus qui pend bloque tout le shard jusqu au timeout.
- I7 (pour l agent en charge du banc) : ajouter un timeout par
  sous-processus dans le gabarit B (ex. `OS.execute` non bloquant +Thread
  surveillant + abandon passe un plafond, verdict "ECHEC <fichier> :
  sous-processus timeout"), et verifier qu aucun test n ouvre de socket ou
  de hub reseau en CI (6 shards en parallele = collisions de port fixe
  possibles) ; identifier le fichier fautif via /tmp/banc.log d un shard.
