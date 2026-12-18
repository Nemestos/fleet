# User stories, dans l'ordre

Chaque story livre un morceau des [spécifications](03-specifications.md), de bout en bout, et
supprime le shell qu'elle remplace.

## Feuille de route

| Jalon | Stories |
|---|---|
| 0 · Fondations | S0 Le squelette |
| 1 · Voir la dérive (Conformance) | S1 Vérifier un réglage macOS · S2 Déclarer les attentes en Nix · S3 Migrer les sondes simples · S4 Casks et Dock |
| 2 · Déployer sans risque (Deployment) | S5 Switch sous garde · S6 Un switch à la fois, avec Touch ID · S7 Verify à la fin du switch |
| 3 · Corriger la dérive (Conformance) | S8 Converger CodexBar et Capso |
| 4 · Outillage (Worktrees) | S9 Onglets de worktree |
| Plus tard | Remote : les garde-fous du dépôt GitHub (specs à écrire) |

## Comment l'ordre est choisi

1. **La machine d'abord.** Ce qui ne fait que lire passe avant ce qui modifie : verify avant switch, et switch avant les remèdes qui touchent des secrets.
2. **Les dépendances.** Une story ne commence que quand celles dont elle dépend sont livrées, activées et vérifiées sur la machine.
3. **Apprendre tôt.** La première tranche fixe l'architecture pour toutes les autres. Elle doit être petite, réelle et sans risque.
4. **La valeur.** À risque égal, passe en premier ce qui supprime le plus de bash.

Priorités :
- **Must** : indispensable pour remplacer le shell actuel.
- **Should** : important, mais repoussable.
- **Could** : si le temps le permet.

---

## Jalon 0 · Fondations

### S0 · Le squelette — Must

> En tant que développeur de fleet, je veux un monorepo vide qui traverse toute la chaîne Nix,
> afin que chaque story suivante n'ait plus qu'à ajouter du code.

À faire :
- Le workspace pnpm, avec les paquets vides du contexte Conformance et l'app `fleet`.
- Le paquet Nix de la CLI, installé sur la machine, qui répond à `--help`.
- Le typage, les tests, le lint et la règle des couches dans `nix flake check`.

- **Exigences :** TR-02, TR-05
- **Dépend de :** —
- **Pourquoi ici :** tout le reste en dépend, et c'est ici que se règlent les pièges d'outillage : TypeScript 7, Node sans build, pnpm dans le sandbox Nix.
- **Fini quand :** `nix flake check` refuse un import qui pointe vers l'extérieur, et `fleet --help` marche sur la machine.

## Jalon 1 · Voir la dérive

### S1 · Vérifier un réglage macOS — Must

> En tant que propriétaire du Mac, je veux lancer `fleet verify` sur un premier réglage macOS,
> afin de voir l'architecture complète fonctionner sur un cas réel.

À faire :
- Le modèle du domaine : attente, observation, verdict.
- Le cas d'usage verify.
- Une seule sonde, le réglage macOS, avec son adaptateur réel et son double en mémoire.
- La lecture de `fleet.json` et l'affichage des verdicts.

- **Exigences :** CONF-10, CONF-11, CONF-13, CONF-20 (réglage), TR-03
- **Dépend de :** S0
- **Pourquoi ici :** c'est en lecture seule, donc sans risque, et c'est la tranche verticale qui fixe la forme de toutes les autres.
- **Fini quand :** une attente écrite à la main dans `fleet.json` donne un verdict juste, qu'elle soit conforme ou en dérive.

### S2 · Déclarer les attentes en Nix — Must

> En tant qu'auteur d'une feature, je veux déclarer une attente en Nix sans écrire de shell, afin
> que la feature dise ce qu'elle garantit.

À faire :
- L'option Nix des attentes, et l'hôte qui écrit `fleet.json`.
- La feature qui installe la CLI avec ce fichier.
- Le test de contrat entre Nix et le Schema.
- Le premier check réel migré, de bout en bout.

- **Exigences :** CONF-01, CONF-02, CONF-03
- **Dépend de :** S1
- **Pourquoi ici :** sans contrat, S1 reste un jouet. C'est la frontière dont dépend chaque migration qui suit.
- **Fini quand :** une attente invalide fait échouer `nix flake check` en la nommant.

### S3 · Migrer les sondes simples — Must

> En tant que propriétaire du Mac, je veux que mes checks actuels deviennent des attentes, afin
> de ne plus maintenir de shell pour vérifier ma machine.

À faire :
- Une sonde pour chaque sorte restante : fichier, JSON, exécutable, shell de connexion, secret déchiffré.
- Le verdict « inobservable ».
- Le masquage des secrets.
- La migration, feature par feature.

- **Exigences :** CONF-12, CONF-14, CONF-20
- **Dépend de :** S2
- **Pourquoi ici :** c'est la plus grosse part du bash, et c'est sans risque, puisqu'on ne fait que lire.
- **Fini quand :** il ne reste en shell que les checks des casks et du Dock.

### S4 · Casks et Dock — Must

> En tant que propriétaire du Mac, je veux vérifier que mes casks et mon Dock sont exactement ceux
> que j'ai déclarés, afin de ne jamais découvrir une app manquante par hasard.

À faire :
- Les deux sondes qui portent une vraie règle : le nom exact pour les casks, la liste ordonnée pour le Dock.
- Un verdict qui montre l'écart.
- `fleet-switch` appelle désormais `fleet verify`.

- **Exigences :** CONF-21, CONF-22
- **Dépend de :** S3
- **Pourquoi ici :** ce sont les deux sondes les plus riches en règles métier, un bon exercice de domaine une fois les bases rodées.
- **Fini quand :** `fleet-verify` et tous ses scripts shell sont supprimés.

## Jalon 2 · Déployer sans risque

### S5 · Switch sous garde — Must

> En tant que propriétaire du Mac, je veux un `fleet switch` qui refuse de tourner hors de main ou
> avec un arbre non propre, afin de ne jamais désinstaller une app en activant une branche.

À faire :
- L'agrégat Switch et ses gardes, dans le domaine.
- Les ports vers git et vers l'activation.
- Des refus typés, avec un message clair.
- Les arguments supplémentaires transmis à nh.

- **Exigences :** DEP-01, DEP-02, DEP-03, DEP-07
- **Dépend de :** S0
- **Pourquoi ici :** c'est le risque le plus élevé du projet, puisqu'une erreur désinstalle des apps. Il ne vient qu'une fois l'architecture rodée par le jalon 1.
- **Fini quand :** chaque garde a son test, et un vrai switch depuis main fonctionne.

### S6 · Un switch à la fois, avec Touch ID — Must

> En tant que propriétaire du Mac, je veux qu'un seul switch tourne à la fois et que Touch ID me
> soit demandé, afin d'éviter deux activations mêlées et tout passage silencieux en root.

À faire :
- Les ports du verrou et du privilège.
- L'attente du switch suivant, annoncée.
- L'élévation par sudo.

- **Exigences :** DEP-04, DEP-05
- **Dépend de :** S5
- **Pourquoi ici :** la sécurité doit être complète avant de remplacer `fleet-switch`.
- **Fini quand :** deux switch lancés ensemble s'exécutent l'un après l'autre.

### S7 · Verify à la fin du switch — Must

> En tant que propriétaire du Mac, je veux qu'un switch se termine par la vérification, afin de
> savoir que ce que j'ai activé est bien en place.

À faire :
- L'app enchaîne switch puis verify, sans que les deux contextes se connaissent.
- Le code de sortie du switch devient celui de verify.
- `rebuild` et `rebuild-pull` passent à `fleet switch`.

- **Exigences :** DEP-06, TR-01
- **Dépend de :** S4 et S6
- **Pourquoi ici :** c'est ici que `fleet-switch` disparaît, puisque tout ce dont il a besoin est livré.
- **Fini quand :** `fleet-switch` est supprimé, et `rebuild` appelle `fleet switch`.

## Jalon 3 · Corriger la dérive

### S8 · Converger CodexBar et Capso — Should

> En tant que propriétaire du Mac, je veux que les réglages qu'aucun module Nix ne gère soient
> appliqués automatiquement, afin que ces apps restent conformes sans que j'y touche.

À faire :
- Le remède, dans le modèle.
- Le cas d'usage converge.
- Les remèdes de CodexBar (la clé, la source) et de Capso (les raccourcis).
- L'appel depuis l'activation, après le déchiffrement des secrets.

- **Exigences :** CONF-30 à CONF-35, TR-04
- **Dépend de :** S4 et S7
- **Pourquoi ici :** cette story touche des secrets et l'ordre de l'activation. Elle vient en dernier parmi les stories métier, et CONF-30 doit être tranché avant.
- **Fini quand :** les scripts d'activation de CodexBar et Capso tiennent en une ligne.

## Jalon 4 · Outillage

### S9 · Onglets de worktree — Could

> En tant que développeur de fleet, je veux ouvrir un worktree dans un onglet Ghostty, afin de
> passer d'une tâche à l'autre sans friction.

À faire :
- Un petit contexte générique, avec sa propre app.
- L'adaptateur vers Ghostty.
- Le nom `ghostty-tab` est conservé.

- **Exigences :** WT-01 à WT-06, TR-01
- **Dépend de :** S0
- **Pourquoi ici :** elle n'apporte aucune nouvelle valeur métier et le risque est faible. Elle peut servir de pause entre deux jalons.
- **Fini quand :** il ne reste plus une ligne de bash hors de l'activation.

---

## Définition de terminé (pour chaque story)

- Chaque exigence couverte a un test qui cite son identifiant, vert dans `nix flake check`.
- Les exigences transverses TR-02 à TR-07 sont respectées.
- Le shell remplacé est supprimé, avec ses selftests.
- Le README et AGENTS.md décrivent la nouvelle forme.
- La story est mergée dans main, activée, vérifiée sur la machine, et la CI est verte.

## Avant de commencer S0

- CONF-12 et TR-03 : les codes de sortie, et le verdict « inobservable ».
- CONF-30 : un remède s'applique-t-il seulement en cas de dérive ?
- Renommer `fleet.checks` d'un coup, ou feature par feature pendant S3 ?
- Trois paquets par contexte, ou un seul ? Voir [02-architecture.md](02-architecture.md).

## Traçabilité

| Exigences | Story |
|---|---|
| CONF-01 à 03 | S2 |
| CONF-10, 11, 13 | S1 |
| CONF-12, 14 | S3 |
| CONF-20 | S1 (réglage), S3 (les autres) |
| CONF-21, 22 | S4 |
| CONF-30 à 35 | S8 |
| DEP-01, 02, 03, 07 | S5 |
| DEP-04, 05 | S6 |
| DEP-06 | S7 |
| WT-01 à 06 | S9 |
| TR-01 | S7, S9 |
| TR-02, TR-05 | S0, puis toutes |
| TR-03 | S1 |
| TR-04 | S8, puis toutes |
| TR-06, TR-07 | définition de terminé |
