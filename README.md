# Flutter AI-Native Starter

A production-style Flutter starter that shows **how I structure apps** and
**how I keep AI-generated code consistent** when building with Claude Code.

**Flutter · Riverpod (no codegen) · GoRouter · Feature-first architecture · Design system with an enforced catalogue · Tests · Codemagic CI · CLAUDE.md**

| Tasks | Filter | Detail |
|---|---|---|
| <img src="docs/screenshots/01-tasks.png" width="220"> | <img src="docs/screenshots/02-filter-done.png" width="220"> | <img src="docs/screenshots/03-detail.png" width="220"> |

The demo feature is a task list on a public REST API
([JSONPlaceholder](https://jsonplaceholder.typicode.com)): load, filter, open a
task, and toggle completion with an **optimistic update and rollback**.

## Run

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

## Architecture

```
lib/
├── app/          # MaterialApp.router
├── config/       # build-time settings, routes, typed navigation
├── core/         # API transport + errors, JSON readers
├── branding/     # brand tokens + Material theme
├── ui/           # design system (AppText, AppFilledButton, Pill, ...), one barrel
└── features/
    └── tasks/
        ├── domain/        # Task model
        ├── data/          # TasksRepository (endpoints)
        ├── controller/    # TasksController (Notifier), taskProvider
        └── presentation/  # TasksScreen, TaskDetailScreen
```

```mermaid
flowchart LR
  subgraph Presentation
    S[Screens<br/>ConsumerWidget] --> UI[lib/ui<br/>design system]
  end
  subgraph State
    N[Notifiers and<br/>FutureProviders]
  end
  subgraph Data
    R[Repositories<br/>endpoints] --> A[ApiClient<br/>HTTP + errors]
  end
  S -- ref.watch --> N
  S -- calls --> N
  N --> R
  A --> API[(REST API)]
  G[GoRouter] --> S
```

- **Dependency direction:** presentation → controller → data → core.
- **State:** hand-written immutable state + `copyWith`, Riverpod `Notifier` /
  `FutureProvider`. No Freezed or `build_runner`.
- **Errors:** every network failure becomes an `ApiException` with a readable
  message (and per-field messages for HTTP 422).

## Design system with guardrails

Screens never use raw `Text`, `ElevatedButton`, `TextField` and friends; they
use the project widgets from `lib/ui/`.
[`test/ui/ui_catalogue_test.dart`](test/ui/ui_catalogue_test.dart) **fails the
build** if a screen breaks that rule, if a component is not exported from the
barrel, or if it is missing from
[`docs/ui-components.md`](docs/ui-components.md). Humans and AI follow the
same rules, and CI checks them.

## AI-native workflow

I build with Claude Code connected to Jira and Figma through MCP.

1. Claude fetches the ticket (and Figma frame) and drafts a plan in plan mode.
2. I review and approve the plan before any code is written.
3. Claude implements it following [`CLAUDE.md`](CLAUDE.md): architecture,
   folder rules, design-system rules, commit format.
4. `flutter analyze`, the tests and a human review run before every push.

See [`docs/ai-workflow.md`](docs/ai-workflow.md) for a worked example and
[`.mcp.example.json`](.mcp.example.json) for the MCP setup.

## Tests and CI

- `test/core`: API client (headers, 422 field errors, 401 hook, network failures)
- `test/features`: controller against a fake API (filter, optimistic toggle,
  rollback) and a widget test of the task list
- `test/ui`: the design-system guard

[`codemagic.yaml`](codemagic.yaml) runs analyze, tests and a debug build on every push.

## About

Built by [Masoom Raza](https://www.linkedin.com/in/masoomraza-flutter), Senior
Flutter Developer. The same structure runs in a production eSIM app I built;
that code is private.

MIT licensed.
