# CLAUDE.md

Guidance for Claude Code (and any AI assistant) working in this repository.
Read it fully before planning a change.

## App overview

A Flutter starter (iOS + Android) that shows how I structure production apps
and how I keep AI-generated code consistent. The demo feature is a task list
backed by a public REST API (JSONPlaceholder): load, filter, open a task, and
toggle completion with an optimistic update and rollback.

## Commands

```bash
flutter pub get
flutter run                                     # uses jsonplaceholder.typicode.com
flutter run --dart-define=API_URL=http://127.0.0.1:8000
flutter analyze                                 # must be clean
flutter test                                    # must pass, includes the UI guard test
```

Build-time settings live in `lib/config/app_config.dart`. Never hard-code URLs
or keys anywhere else.

## Architecture

Feature-first. Each feature owns its domain models, data access, state and UI.

```
lib/
├── main.dart                 # ProviderScope + app
├── app/app.dart              # MaterialApp.router
├── config/
│   ├── app_config.dart       # --dart-define settings
│   └── router/               # GoRouter, AppRoute enum, typed navigation
├── core/                     # No feature code here
│   ├── http/                 # ApiClient (transport only) + ApiException
│   └── json/                 # Lenient JSON readers used by models
├── branding/
│   ├── tokens/brand.dart     # Colours and gradients
│   └── theme/app_theme.dart  # Material theme from the tokens
├── ui/                       # Design system, import via ui/ui.dart only
└── features/
    └── tasks/
        ├── domain/           # Task model
        ├── data/             # TasksRepository (endpoints)
        ├── controller/       # TasksController, taskProvider
        └── presentation/     # TasksScreen, TaskDetailScreen
```

| Folder | Holds | Rules |
|---|---|---|
| `domain/` | Plain immutable models with `fromJson` | No Flutter imports. Parse with `core/json/json_read.dart`. |
| `data/` | `*Repository` + its `Provider` | The only place that knows endpoints. Returns domain models. |
| `controller/` | Riverpod providers and notifiers | All shared / server state. No `BuildContext`. |
| `presentation/` | Screens | Read state with `ref.watch`, call notifiers, show dialogs and messages. |

Dependency direction: `presentation → controller → data → core`. Features may
use another feature's `domain` and `data`, never its `presentation`.

### State management: Riverpod (no code generation)

- "Load and show" server data: `FutureProvider` (add `.autoDispose.family`
  when it is per-id). Render with `.when(skipLoadingOnRefresh: false, ...)`.
- State with behaviour: a `Notifier` with a hand-written immutable `*State`
  (final fields, const constructor, `copyWith`; clearable fields get an
  explicit `clearX` flag). Example: `TasksController`.
- Writes are optimistic: update state first, call the repository, roll back
  and return an error message if it fails.
- No Freezed, no `build_runner`, no `riverpod_generator`.

### Navigation: GoRouter

Paths are the `AppRoute` enum. Screens navigate with the typed helpers in
`config/router/navigation.dart` (`context.openTask(id)`), never with raw path
strings or `Navigator.push(MaterialPageRoute(...))`.

### Networking

`ApiClient` sends JSON, adds `Authorization: Bearer` when a token is set,
times out after 30 s, and turns every failure into an `ApiException` with a
readable `message` and per-field `fields` (HTTP 422). Endpoints belong in
repositories, not in `ApiClient`.

## UI component rules

Read `docs/ui-components.md` before writing UI.

Never use, outside `lib/ui/` and `lib/branding/`:

- `Text` / `Text.rich`: use `AppText` / `AppText.rich`
- `ElevatedButton`, `FilledButton`: use `AppFilledButton`
- `OutlinedButton`: use `AppOutlinedButton`
- `TextButton`: use `AppTextButton`
- `TextField` / `TextFormField`: use `AppTextField` / `AppTextFormField`
- `Image.network`
- raw `Color(0xFF...)` for brand colours: use `Brand`

`test/ui/ui_catalogue_test.dart` fails the build if any of these appear, if a
`lib/ui/` file is not exported from `lib/ui/ui.dart`, or if a public component
has no row in `docs/ui-components.md`.

## Testing

- Controllers: `ProviderContainer` + `test/helpers/fakes.dart` (`fakeApi`
  maps `"METHOD /path"` to a response). Never hit the real API in tests.
- Screens: widget tests with `apiClientProvider` overridden.
- Every bug fix comes with a test that fails without it.

## Commit conventions

```
<type>(<scope>): <TICKET> <subject>
```

- `type`: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `style`, `chore`, `build`, `ci`.
- `scope`: feature or layer (`tasks`, `ui`, `router`, `core`).
- `TICKET`: Jira key such as `APP-42`; leave it out when there is none.
- `subject`: imperative, lowercase, no trailing period, every word carries meaning.

```
feat(tasks): APP-42 roll back a toggle when the server refuses it
fix(ui): APP-57 keep error view centred on small screens
```

Workflow: stage the change and propose the commit message for review. Do not
commit or push on your own.

## Working with Jira and Figma

Claude Code connects to Jira and Figma through MCP (`.mcp.example.json`).

1. Fetch the ticket (and linked Figma frames) by its key.
2. Draft a plan in plan mode: files to touch, state changes, tests to add.
3. Wait for the plan to be reviewed and approved before writing code.
4. Implement following this file, then run `flutter analyze` and `flutter test`.
5. Propose the commit message in the format above.
