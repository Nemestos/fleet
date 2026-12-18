# Recherche et arbitrages

Sources consultées le 2026-12-18. Les versions citées sont celles de ce jour-là.

## État de fleet au départ

- **Le code :** ni TypeScript ni JavaScript. Environ 8 `writeShell*` :
  - `fleet-switch`, `fleet-verify` et `ghostty-tab` ;
  - les helpers des checks Homebrew et Dock ;
  - environ 14 définitions de `fleet.checks` en shell.

  À cela s'ajoutent des scripts d'activation : CodexBar (la clé OpenCode et la source Claude) et Capso (les raccourcis de capture).
- **Les ressources distantes :** le dépôt GitHub (Actions, Dependabot, la PR hebdomadaire de `flake.lock`) et les caches Nix. Aucun cloud.
- **Ce qui a été constaté avec `gh api`, en lecture seule :**
  - la protection de `main` exige le check `check` (strict, sans force push) ;
  - le scan de secrets et la protection au push sont **désactivés** sur ce dépôt public ;
  - rien de tout cela n'est déclaré dans le dépôt.

## Alchemy (alchemy.run)

- **Ce que c'est :** v2, « Infrastructure as Effects ». Les ressources se déclarent dans `Effect.gen`, et un provider implémente `reconcile`, `diff`, `delete` et `read`. L'état est stocké en local ou à distance. Il y a `plan`, `drift` et `--repair`.
- **Maturité :** bêta (2.0.0-beta.88), avec des changements cassants prévus. Le projet repose surtout sur un seul mainteneur.
- **Les providers :** Cloudflare, AWS, GCP, GitHub, 1Password, et d'autres. Pour la machine, aucune ressource locale (fichiers, paquets, réglages macOS) : seulement un `Command` générique.
- **Côté Nix :** Alchemy n'est pas dans nixpkgs. `alchemix` est une preuve de concept (0 étoile, créée le 2026-12-12) qui pilote nix-darwin depuis Alchemy. Elle exige `sudo -n` sans mot de passe, contourne les gardes de `fleet-switch`, et en cas de suppression revient à la configuration de base, ce qui désinstallerait tous les casks.
- **Verdict :** pas pertinent pour la machine. Il pourrait l'être plus tard pour GitHub, mais face à lui il y a OpenTofu + terranix (provider GitHub dans nixpkgs, mature, configuration écrite en Nix).

## Effect seul

- **Les briques :** `Context.Service` (en v4, il remplace `Context.Tag` et `Effect.Service`) sert de port. `Layer` sert d'adaptateur et de composition root. `Schema` et `Brand` portent les types du domaine. Les erreurs sont typées, et les tests utilisent des Layers de test.
- **Attention :** la plupart des exemples en ligne sont en v3.

## Débat pour et contre (deux sous-agents)

- **Le contre :**
  - Alchemy ou Effect entrent en conflit avec « no package of our own », « one fact, one place », le sandbox de `flake check` et les gardes de `fleet-switch`.
  - L'analogie « options = ports » ne tient qu'à moitié dans les modules Nix : six features lisent des options activées par d'autres, et l'ordre du Dock repose sur des `mkOrder` dispersés.
  - Le DDD est peu pertinent pour une configuration de machine.
- **Le pour :** l'état distant de GitHub n'est déclaré nulle part.
- **La décision du propriétaire :** migrer quand même vers TypeScript, pour apprendre la clean architecture et le DDD. C'est un choix assumé.

## TypeScript 7 et 7.1

- **Versions :** `typescript@7.1.2` (le compilateur Go natif) est la `latest`. Le nixpkgs figé n'a que la 7.0.2.
- **Nouvelles valeurs par défaut :** `strict`, `module esnext`, `types: []` (il faut écrire `"types": ["node"]`).
- **Désormais en erreur :** `baseUrl`, `moduleResolution node`, `esModuleInterop: false`.
- **Configuration testée :** `module`/`moduleResolution: nodenext` avec `"type": "module"`, plus `erasableSyntaxOnly`, `verbatimModuleSyntax` et `allowImportingTsExtensions`. `node main.ts` tourne alors sans flag.
- **Piège TS6310 :** `tsc -b --noEmit` échoue. Les projets référencés ont besoin de `composite`, `emitDeclarationOnly` et d'un `outDir` inscriptible.
- **Les plugins de langage** sont ignorés sans erreur. Pour les diagnostics Effect, il faut `@effect/tsgo`, avec `effect-tsgo tsc …`, et pas `patch` dans un store en lecture seule.
- **Lint :** typescript-eslint ne supporte pas TS 7. Il faut Biome, et oxlint avec tsgolint pour les règles qui ont besoin des types.
- **Tests :** vitest 5 et `@effect/vitest` 4.2.1.
- **Les content mappers de la 7.1 :** un processus externe, en JSON-RPC, transforme un fichier d'une autre extension en TypeScript virtuel (`compilerOptions.contentMappers`, `tsc --runExternalCode`). Ils servent pour `.vue`, `.svelte`, `.mdx`… mais peu dans fleet : un mapper `.nix` ne pourrait pas lancer `nix eval` dans le sandbox. Le contrat Nix → TS passe plutôt par le Schema. Ça reste au mieux une expérience, limitée à l'éditeur.

## Outillage du monorepo

| Outil | Frontières | Sync des références TS | Doublon avec Nix | nixpkgs |
|---|---|---|---|---|
| **pnpm workspaces** | oui, par l'isolation de `node_modules` | non | aucun | 12.9.0 |
| npm workspaces | non (dépendances hissées) | non | aucun | avec Node |
| Turborepo | `turbo boundaries`, expérimental | non | graphe + cache | 2.11.14 |
| Nx | Conformance, MIT, sans ESLint | `nx sync` | graphe, cache, daemon | absent |
| moon | contraintes de tags | oui | graphe, cache, toolchain | 2.6.9 |

- **Recommandation :** pnpm seul. `workspace:` relie les paquets internes, et `catalog:` en mode strict déclare chaque version une seule fois.
- **La règle des couches :** elle se teste avec nix-unit sur les `package.json`.
- **Le coût :** `fetchPnpmDeps` est à sortie fixe, donc il faut mettre à jour son hash à chaque changement du lockfile, avec `fetcherVersion = 5`. `importNpmLock` n'a pas de hash.
- **Testé dans le sandbox Nix, hors ligne :** avec pnpm comme avec npm, les paquets du workspace restent des liens vers les sources. Node accepte donc d'exécuter leur TypeScript, qu'il refuse sous `node_modules`.

## Faits du code actuel à préserver

- **`fleet-switch` :**
  - il refuse hors de main ou sur un HEAD détaché ;
  - il refuse s'il y a des modifications suivies, ajouts en intention compris ; les fichiers non suivis sont ignorés ;
  - si une autre activation tourne, il **attend** (`lockf`) au lieu de refuser ;
  - il passe ses arguments à nh, puis lance `fleet-verify`, et prévient si celui-ci est absent.
- **`fleet-verify` :** tous les checks tournent, un échec n'arrête pas les autres. Il affiche ✅ ou ❌ et le nom, puis la sortie indentée en cas d'échec, et sort avec 1 si quelque chose a échoué. Les noms suivent la forme `<feature>-<quoi>`.
- **Le check des casks** compare les noms exacts : `claude` n'est pas `claude-code`.
- **Le check du Dock** exige la liste exacte, dans l'ordre. Une app en trop échoue, et l'écart est affiché.
- **CodexBar :** la clé est passée après le `postActivation` de sops-nix (`mkOrder 1600`). Root lit le secret, et la CLI de l'utilisateur le reçoit sur l'entrée standard. Rien n'est fait si la CLI est absente.
- **Les remèdes de CodexBar et Capso** ne sont pas défaits quand on retire la feature.
- **`ghostty-tab [--split] DIR [COMMAND]` :**
  - la commande est tapée, pas exécutée ;
  - sans fenêtre, il en ouvre une ;
  - `--split` divise vers la droite ;
  - sans DIR, il affiche l'usage et sort avec 2.
