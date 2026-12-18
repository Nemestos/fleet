# Spécifications fonctionnelles

Ce que fleet doit faire, vu de l'extérieur, quelle que soit l'implémentation. Chaque exigence a
un identifiant, et le test qui la prouve le cite. Ce qui n'est pas écrit ici n'est pas promis.
Les user stories en découlent.

**Vocabulaire :**
- **doit** : obligatoire.
- **ne doit jamais** : interdit.
- **peut** : permis, sans être promis.
- **[à trancher]** : la règle reste à confirmer.

**Le cycle d'un `fleet switch` :**

```
Déclarer (Nix)  →  Gardes (main, propre, verrou)  →  Activer (nh, nix-darwin)  →  Converger (remèdes)  →  Vérifier (verdicts)
CONF-01            DEP-02…05                         DEP-01                       CONF-30…35            CONF-10…14
```

## Périmètre

**Ce que fleet fait :**
- **Vérifier** que la machine est conforme à ce que Nix déclare (`fleet verify`).
- **Corriger** ce que Nix ne sait pas déclarer (`fleet converge`).
- **Appliquer** la configuration sous garde (`fleet switch`).
- **Ouvrir** un worktree dans Ghostty (`ghostty-tab`).

**Ce que fleet ne fait pas :**
- Décider de ce qui est installé ou réglé : c'est le rôle de Nix.
- Construire ou activer une génération lui-même : `nh` et nix-darwin s'en chargent.
- Défaire un remède quand une feature est retirée.
- Gérer le dépôt GitHub distant (pour plus tard).

**Les acteurs :**
- **Le propriétaire** lance switch et verify, et lit les verdicts.
- **L'auteur d'une feature** déclare des attentes et des remèdes, en Nix uniquement.
- **L'activation nix-darwin** déclenche converge.
- **`nix flake check`** rejette une déclaration invalide avant qu'elle n'atteigne la machine.
- **Les raccourcis de worktree** appellent ghostty-tab.

## Conformance : le Mac est-il conforme à sa déclaration ?

### Déclarer

**CONF-01 · Une attente se déclare sans code.** Une feature déclare une attente par un nom
`<feature>-<quoi>`, une sorte et la valeur attendue. Elle n'écrit jamais de shell.
- *Étant donné* une feature qui attend que le Dock se masque,
- *quand* l'hôte est évalué,
- *alors* l'attente `macos-dock-autohide` figure dans fleet.json, avec sa sorte et sa valeur.

**CONF-02 · Une déclaration invalide ne passe pas.** Une attente de sorte inconnue, ou à laquelle
il manque un champ, fait échouer `nix flake check` en nommant l'attente.
- *Étant donné* une attente sans valeur attendue,
- *quand* `nix flake check` tourne,
- *alors* il échoue et nomme l'attente fautive.

**CONF-03 · Un nom désigne une seule attente.** Deux features ne peuvent pas déclarer le même nom :
l'évaluation échoue.

### Vérifier

**CONF-10 · Tout est vérifié, en une passe.** `fleet verify` observe toutes les attentes de l'hôte.
Une dérive n'interrompt jamais l'observation des autres.
- *Étant donné* trois attentes, dont la première en dérive,
- *quand* `fleet verify` tourne,
- *alors* les trois ont un verdict.

**CONF-11 · Un verdict s'explique.** Chaque attente donne une ligne : son nom et conforme ou en
dérive. En dérive, le verdict montre l'attendu et l'observé.

**CONF-12 · Dérive et panne sont distinctes. [à trancher]** Si une observation est impossible
(outil absent, fichier illisible), le verdict est « inobservable », pas « en dérive ». Le code de
sortie suit TR-03.

**CONF-13 · Verify ne touche à rien.** `fleet verify` ne doit jamais modifier la machine.

**CONF-14 · Aucun secret affiché.** Une attente peut comparer un secret, mais son verdict le
masque, même en dérive.

### Les sondes à couvrir

**CONF-20 · Une sorte d'attente par façon d'observer.** Les sortes à couvrir :
- un réglage macOS ;
- un fichier (présence, contenu) ;
- une valeur dans un fichier JSON ;
- un exécutable lancé avec ses arguments ;
- le shell de connexion ;
- un secret déchiffré ;
- les casks ;
- le Dock.

Un exécutable est appelé directement, jamais à travers un shell.

**CONF-21 · Casks : tous présents, au nom exact.** Chaque cask déclaré est installé, comparé par
son nom exact.
- *Étant donné* le cask `claude` déclaré, et seul `claude-code` installé,
- *quand* verify tourne,
- *alors* `homebrew-casks-installed` est en dérive.

**CONF-22 · Dock : exactement la liste, dans l'ordre.** Les apps épinglées sont exactement celles
déclarées, dans cet ordre. Une app en trop ou en moins est une dérive, et le verdict montre
l'écart. Si aucune feature n'épingle d'app, il n'y a pas d'attente.

### Converger

**CONF-30 · Un remède corrige une attente. [à trancher]** Un remède est attaché à une attente.
`fleet converge` observe d'abord : si l'attente est conforme, il ne fait rien ; sinon il applique le
remède, observe à nouveau, et rend le verdict final. *(Aujourd'hui, les remèdes tournent à chaque
activation.)*

**CONF-31 · Converger deux fois ne change rien.** Une seconde exécution, juste après la première,
n'applique aucun remède.

**CONF-32 · Après le déchiffrement des secrets.** Pendant une activation, converge s'exécute après
le déchiffrement des secrets, sans quoi un remède utiliserait l'ancienne valeur.
- *Étant donné* une clé OpenCode qui a changé dans les secrets,
- *quand* une activation se termine,
- *alors* CodexBar utilise la nouvelle clé.

**CONF-33 · App absente, remède sauté.** Si l'app visée par un remède n'est pas installée, le
remède est sauté, et converge le dit.

**CONF-34 · Pas de retour arrière.** Retirer une feature ne défait pas son remède. Chaque remède
documente comment le défaire à la main.

**CONF-35 · Un secret ne passe que par l'entrée standard.** Un remède qui transmet un secret le
passe sur l'entrée standard. Il ne doit jamais le passer en argument ni dans une variable
d'environnement. Il s'exécute en tant que l'utilisateur, pas root.

## Deployment : appliquer la configuration sans risque

### Appliquer

**DEP-01 · Switch applique le checkout principal.** `fleet switch` active la configuration du
dépôt fleet principal, et transmet tels quels ses arguments supplémentaires à nh.

**DEP-02 · Seulement depuis main.** Hors de main, ou sur un HEAD détaché, le switch refuse : rien
n'est activé, et le message nomme la branche.
- *Étant donné* un dépôt sur la branche `feat`,
- *quand* `fleet switch` est lancé,
- *alors* il s'arrête en disant qu'il est sur feat et pas sur main.

**DEP-03 · Seulement avec un arbre propre.** Toute modification suivie et non commitée, ajouts en
intention (`git add -N`) compris, fait refuser le switch. Le message liste les fichiers et
rappelle le chemin : worktree, puis merge dans main. Les fichiers non suivis sont ignorés, car
ils sont hors de la flake.

**DEP-04 · Un seul switch à la fois.** Si un switch est déjà en cours, le second attend son tour
en le disant. Il ne doit jamais tourner en parallèle.
- *Étant donné* un switch déjà en cours,
- *quand* un second est lancé,
- *alors* il annonce qu'il attend, puis s'exécute une fois le premier terminé.

**DEP-05 · Root seulement avec Touch ID.** L'élévation passe par sudo, avec Touch ID. Fleet ne
doit jamais configurer de sudo sans mot de passe.

### Après

**DEP-06 · Le switch se termine par verify.** Après une activation réussie, verify s'exécute, et
son code de sortie devient celui du switch. Si l'activation échoue, verify n'est pas lancé, et
le code de sortie est celui de l'activation.

**DEP-07 · Les gardes passent en premier.** Les gardes de DEP-02 et DEP-03 sont évaluées avant
toute prise de verrou ou élévation : un refus est instantané.

## Worktrees : ouvrir un worktree dans Ghostty

**WT-01 · Un onglet dans le bon répertoire.** `ghostty-tab DIR` ouvre un nouvel onglet Ghostty,
dans DIR résolu en chemin absolu.

**WT-02 · À côté, avec --split.** Avec `--split`, le terminal actif est divisé vers la droite au
lieu d'ouvrir un onglet.

**WT-03 · Une fenêtre s'il n'y en a pas.** Si Ghostty n'a aucune fenêtre ouverte, une nouvelle
fenêtre est créée.

**WT-04 · La commande est tapée, pas lancée.** `COMMAND` est saisie dans le nouveau terminal comme
au clavier, pour profiter de l'environnement du shell de connexion, direnv compris.

**WT-05 · Ghostty passe devant.** Ghostty passe au premier plan à chaque ouverture.

**WT-06 · Usage clair.** Sans DIR, la commande affiche son usage et sort avec le code 2. Un DIR
qui n'existe pas donne une erreur qui le nomme.

## Transverse : ce qui vaut pour toutes les commandes

**TR-01 · Les noms appelés de l'extérieur sont stables.** `ghostty-tab`, l'abréviation `rebuild`
et `rebuild-pull` continuent de fonctionner. Un renommage change l'appelant dans le même commit.

**TR-02 · Les résultats sur stdout, le reste sur stderr.** Les verdicts et résultats vont sur la
sortie standard. Les erreurs et avertissements vont sur la sortie d'erreur, préfixés par le nom
de la commande. Les messages sont en anglais.

**TR-03 · Codes de sortie. [à trancher]**
- **0** : succès, ou machine conforme.
- **1** : refus métier (une dérive, une garde).
- **2** : usage incorrect, fleet.json invalide, ou observation impossible.

Aujourd'hui, tout échec sort avec 1.

**TR-04 · Aucun secret, nulle part.** Aucune sortie, aucun log et aucun argument visible dans la
liste des processus ne doit contenir un secret.

**TR-05 · Zéro bash.** Le seul bash restant est l'appel en une ligne de la CLI depuis l'activation
nix-darwin.

**TR-06 · Pas plus lent qu'aujourd'hui.** `fleet verify` ne doit pas être plus lent que l'actuel
`fleet-verify` sur la même machine.

**TR-07 · Hors ligne.** Seul switch peut avoir besoin du réseau, à travers Nix. verify, converge et
ghostty-tab doivent fonctionner hors ligne.
