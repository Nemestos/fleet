# Architecture : comment c'est construit

**Nix déclare, TypeScript exécute.** Nix reste la seule source de vérité. Tout le bash devient
une CLI Effect, rangée en couches, dont les dépendances pointent toujours vers le centre.

## Les couches (clean architecture)

```
Nix ──fleet.json──▶ ┌─ app : composition root ───────────────┐
                    │ ┌─ adapters : réels + en mémoire ─────┐ │ ──▶ macOS
                    │ │ ┌─ application : cas d'usage + ports┐│ │
                    │ │ │        domain : règles            ││ │
                    │ │ └───────────────────────────────────┘│ │
                    │ └──────────────────────────────────────┘ │
                    └──────────────────────────────────────────┘
      les dépendances pointent vers l'intérieur ; seuls les adapters touchent la machine
```

- **domain** : les règles, les types et les invariants. Il n'utilise qu'Effect (Schema, Data, Brand, Match), comme une bibliothèque standard. Ni Node, ni plateforme, ni I/O.
- **application** : les cas d'usage, ainsi que les **ports** dont ils ont besoin (`Context.Service`). Un port exprime un besoin (« lire un réglage »), pas un outil (« lancer defaults »).
- **adapters** : un adaptateur réel et un double en mémoire pour chaque port, les deux validés par la même suite de contrat. C'est aussi là que vivent les ACL et la CLI.
- **app** : la composition root. C'est le seul endroit qui connaît les Layers réels et qui enchaîne les contextes entre eux.

## Contextes délimités (DDD)

```
        Nix                    TypeScript                    la machine
┌──────────────────┐ contrat ┌──────────────┐   ACL   ┌──────────────────────────┐
│   Declaration    │────────▶│ Conformance  │────────▶│ réglages, fichiers,       │
│      (cœur)      │         │ conforme ?   │         │ Homebrew, Dock, apps      │
│ ce que le Mac    │         └──────▲───────┘         └──────────────────────────┘
│ doit être        │                ┆ puis verify
│                  │ contrat ┌──────┴───────┐   ACL   ┌──────────────────────────┐
│                  │────────▶│  Deployment  │────────▶│ nh · git · sudo           │
└──────────────────┘         │ appliquer    │         └──────────────────────────┘
                             └──────────────┘
                             ┌──────────────┐   ACL   ┌──────────────────────────┐
                             │ Worktrees    │────────▶│ Ghostty                   │
                             │ (à part)     │         └──────────────────────────┘
```

| Contexte | Type | Rôle |
|---|---|---|
| Declaration | cœur, en Nix | les hosts, les features, les attentes déclarées, les générations |
| Conformance | support, le plus riche | observer, comparer au déclaré, corriger ce que Nix ne déclare pas (`verify`, `converge`) |
| Deployment | support | appliquer une génération sous garde (`switch`) |
| Worktrees | générique | l'outil d'onglets que fleet installe, construit de la même façon |
| Remote | plus tard | les garde-fous du dépôt GitHub |

Relations entre contextes :
- **Nix → contextes : Customer/Supplier**, avec un contrat dicté par le consommateur : le Schema est le contrat, vérifié dans `nix flake check`. Décoder `fleet.json` est une validation, pas une traduction. Chaque contexte ne lit que sa section (lecteur tolérant).
- **Contextes → outils macOS : ACL.** On traduit la sortie de brew ou de defaults en Observation.
- **Deployment ↔ Conformance : aucune relation de modèle.** L'app enchaîne `switch` puis `verify`. Si un jour plusieurs réactions sont nécessaires, on passera par l'événement `GenerationActivated`.
- **Aucun shared kernel** au départ. Il naîtra du premier type vraiment partagé.
- **Un seul agrégat : `Switch`**, dont les invariants doivent être vrais ensemble : sur main, arbre propre, verrou tenu. Dans Conformance, tout est objet valeur.

### Ce que le challenge a corrigé dans le premier découpage

- **Software et Desktop ne sont pas des contextes.** Leurs helpers ne servent qu'aux checks `homebrew-casks-installed` et `macos-dock-apps` : ce sont des **sondes** de Conformance.
- **« Activation » nommait un mécanisme**, et le mot entrait en collision avec nix-darwin. Il devient `converge`, dans Conformance.
- **Verification devient Conformance**, parce que le sujet est la dérive.
- **« check » est banni** : le mot a trois sens (`nix flake check`, `checks.*`, `fleet.checks`).
- **Workspace devient Worktrees**, une app à part, et c'est le mot du README.
- **Le cœur est en Nix.** Le TypeScript ne modélise que des sous-domaines de support.
- **Deux relations étaient mal nommées.** Entre Nix et les contextes, « Published Language + ACL » devient Customer/Supplier. Vers les outils macOS, « Conformist » devient une ACL.

## Le langage commun

Un mot, un seul sens, dans tout le dépôt, Nix compris. Le code est en anglais.

| Terme | Sens | À ne pas confondre avec |
|---|---|---|
| Expectation | ce qu'une feature déclare devoir être vrai sur la machine | un check de `nix flake check` |
| Probe | la manière d'observer une sorte d'attente (réglage, fichier, cask, Dock…) | l'adaptateur qui l'implémente |
| Observation | ce qui est réellement vu | — |
| Verdict | conforme ou en dérive, toujours avec l'attendu et l'observé | un simple booléen |
| Drift | l'écart entre le déclaré et l'observé | une erreur technique |
| Remedy | l'action qui rend une attente vraie quand Nix ne sait pas le faire ; elle ne se défait pas | une activation |
| Generation | une configuration construite par Nix, prête à être activée | — |
| Switch | activer une génération sur la machine, sous gardes | l'activation de nix-darwin |
| Guard | une condition à remplir avant un switch | un check |
| Check | réservé aux tests de `nix flake check` | les attentes |
| Activation | réservé au sens de nix-darwin | un remède |

## Structure du monorepo

Les contextes sont à la verticale, les couches à l'horizontale : trois paquets par contexte, et
une app par exécutable. Un contexte n'est créé que le jour où sa première story commence.

```
fleet/
├─ modules/              Nix : features (déclarent des données), hosts, flake (paquet CLI, checks)
├─ package.json          workspace racine, outils de dev
├─ pnpm-workspace.yaml   paquets + catalogue des versions
├─ tsconfig.base.json
├─ biome.json
├─ contexts/
│  ├─ conformance/
│  │  ├─ domain/         attentes, sondes, verdicts, remèdes
│  │  ├─ application/    verify, converge + ports
│  │  └─ adapters/       sondes réelles + en mémoire, ACL, CLI
│  ├─ deployment/        même forme : switch, gardes
│  └─ worktrees/         même forme, générique
└─ apps/
   ├─ fleet/             composition root : verify · converge · switch
   └─ worktrees/         l'outil d'onglets (ghostty-tab)
```

Les attentes deviennent des données : une feature déclare ce qu'elle attend, l'hôte sérialise
le tout dans `fleet.json`, et la CLI l'interprète. Une feature `fleet-cli` installe la CLI
et lui passe ce fichier.

## Huit règles

1. Nix déclare, TypeScript exécute. Une valeur n'existe qu'en Nix.
2. Les dépendances pointent vers le centre. Le domaine ne fait aucune I/O et n'importe rien de Node.
3. Un port exprime un besoin, pas un outil, et il appartient à l'application.
4. Deux contextes ne s'importent jamais. Seule l'app les enchaîne.
5. Les données franchissent une seule frontière typée : `fleet.json`, décodé par un Schema.
6. Un mot du langage commun a un seul sens, jusque dans les noms du code.
7. Chaque adaptateur a un double en mémoire, et les deux passent la même suite de tests.
8. TDD à chaque couche, et tout tourne dans `nix flake check`.

## Qui fait respecter quoi

| Principe | Mécanisme |
|---|---|
| Dépendances déclarées | l'isolation pnpm + Biome `noUndeclaredDependencies` |
| Sens des couches | un test nix-unit sur le graphe des `package.json` (+ les références TS, si on les adopte) |
| Domaine sans Node | `types: []` dans le tsconfig du domaine et de l'application + Biome `noNodejsModules` |
| Ouvert/fermé (nouvelle sorte d'attente) | `Match.exhaustive` : une sorte sans sonde ne compile pas |
| Liskov (réel / double) | une suite de contrat par port, lancée contre les deux |
| Contrat Nix → TS | un check de la flake qui décode le `fleet.json` de l'hôte |
| DRY | les valeurs en Nix, les types dans le Schema, les versions dans le catalogue pnpm ; la duplication entre contextes est permise |

## Pièges connus

- Effect v4 a changé l'API des services, et la plupart des exemples en ligne sont en v3.
- TypeScript 7 ignore les anciens plugins sans prévenir : utilise `@effect/tsgo`.
- Node refuse d'exécuter du TypeScript situé sous `node_modules` : les paquets internes doivent rester des liens.
- Activer depuis une branche avec `cleanup = "uninstall"` désinstalle des apps : c'est un invariant de Deployment.
- TypeScript ne corrige pas le couplage entre modules Nix (l'ordre du Dock, une feature qui lit l'option d'une autre).
- Node met du temps à démarrer : une seule CLI, et toutes les attentes dans un seul processus.

## À mettre à jour dans le dépôt

- AGENTS.md et le README : une exception à « no package of our own » pour la CLI, la nouvelle forme d'une feature et le glossaire.
- Le formatage et le lint TypeScript dans treefmt et le pre-commit.
- Les mises à jour pnpm, que Dependabot ne couvre pas encore.
- La skill `review` : vérifier aussi le sens des dépendances.
