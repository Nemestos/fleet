# Migration de fleet vers Nix + TypeScript (Effect)

Notes de la session du 2026-12-18, pour la reprendre plus tard. Rien n'est implémenté : le
propriétaire implémente lui-même, l'agent guide et relit.

## Les documents

| Fichier | Ce qu'il dit |
|---|---|
| [01-recherche.md](01-recherche.md) | Ce qui a été étudié, vérifié, écarté, et pourquoi |
| [02-architecture.md](02-architecture.md) | **Comment** c'est construit : couches, contextes, langage, structure, règles |
| [03-specifications.md](03-specifications.md) | **Quoi** : les exigences fonctionnelles numérotées, la bible |
| [04-user-stories.md](04-user-stories.md) | **Dans quel ordre** : les stories tirées des specs, priorisées |

Les mêmes contenus, mis en page : artifact « Fleet en Effect »,
<https://claude.ai/artifact/EZrVBFskoihq3EQU1H97wv> (3 pages : index, specs, stories).

## Décisions prises

- **Pas d'Alchemy pour l'instant.** Alchemy v2 est en bêta et ne gère que le cloud et le SaaS, pas la machine. On le reconsidérera plus tard pour l'état distant de GitHub.
- **Zéro bash.** Tout le shell passe en TypeScript. Seule exception : l'appel en une ligne de la CLI depuis l'activation nix-darwin.
- **Le socle :**
  - Effect 4 (4.2), pour la clean architecture et le DDD ;
  - Node 24, qui exécute le `.ts` directement, sans étape de build ;
  - TypeScript 7.1.
- **Outillage du monorepo :** des workspaces pnpm, sans Turborepo, ni Nx, ni moon, parce que Nix est déjà le moteur de build et le cache. Au départ, la recommandation était npm. pnpm l'a remplacé ensuite, et le propriétaire n'a pas encore confirmé.
- **Migration :** un contexte délimité à la fois, chaque étape mergée et activée.
- **Le modèle DDD retenu après challenge :**
  - Declaration, en Nix : c'est le cœur.
  - Conformance : `verify` et `converge`.
  - Deployment : `switch`.
  - Worktrees : un outil générique.
  - Remote : plus tard.

## Questions ouvertes, à trancher avant S0

1. **Codes de sortie et verdict « inobservable »** (CONF-12, TR-03). Aujourd'hui, tout échec sort avec le code 1.
2. **Remèdes** (CONF-30). S'appliquent-ils seulement en cas de dérive ? Aujourd'hui, ils tournent à chaque activation.
3. **Renommer `fleet.checks` en `fleet.expectations`.** D'un coup, ou feature par feature pendant S3 ?
4. **Où vit le type d'une attente ?** Seulement dans le Schema, avec une option Nix lâche, ou aussi en Nix ?
5. **Paquets.** Trois paquets par contexte, ou un seul ? Et des références de projet TypeScript, ou non ?
6. **Privilège.** Quel port porte « devenir root », et que simule son double en mémoire ?

## Pour reprendre

Relire ce README, puis le document de l'étape en cours. Les stories S0 à S9 sont dans
[04-user-stories.md](04-user-stories.md). Toute la discussion est en français, mais le code et
les commits restent en anglais (AGENTS.md).

Ces fichiers sont sur la branche `docs/effect-migration` (worktree
`~/dev/fleet.docs-effect-migration`), commités, pas mergés dans main.
