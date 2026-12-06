# AI-native workflow

How changes are made in this repo with Claude Code. The rules Claude follows
live in [`CLAUDE.md`](../CLAUDE.md); this page shows the flow end to end.

```mermaid
flowchart LR
  J[Jira ticket] -->|MCP| C[Claude Code<br/>reads ticket + Figma]
  C --> P[Plan mode:<br/>files, state, tests]
  P --> R{Developer<br/>reviews plan}
  R -- changes --> P
  R -- approved --> I[Implement<br/>following CLAUDE.md]
  I --> Q[flutter analyze<br/>flutter test<br/>UI guard test]
  Q --> H[Developer reviews diff<br/>+ tests on device]
  H --> M[Commit in the<br/>agreed format]
  M --> CI[Codemagic CI]
```

## What makes the output consistent

| Lever | Where | Effect |
|---|---|---|
| Project rules | `CLAUDE.md` | Folder layout, state rules, navigation, networking, commit format. Read before every plan. |
| Design-system rules | `docs/ui-components.md` + `test/ui/ui_catalogue_test.dart` | Generated screens must use `AppText`, `AppFilledButton`, ...; the build fails otherwise. |
| Plan before code | Claude Code plan mode | Nothing is written until the plan is approved. |
| Tool access | MCP (`.mcp.example.json`) | Claude reads the Jira ticket and Figma frame itself instead of a pasted summary. |
| Verification | `flutter analyze`, `flutter test`, CI | Every change is checked the same way, by people and by Codemagic. |

## Worked example

The code below is the optimistic toggle in this repo. The ticket, prompt and
plan are written up to show the format of each step; the ticket key is
illustrative.

### 1. Ticket

> **APP-42 · Toggling a task should feel instant and never lie**
> Tapping the circle should mark the task at once. If the server refuses,
> put it back and tell the user why.

### 2. Prompt

```
Fetch APP-42 and plan it.
```

### 3. Plan (plan mode)

```
Change
  lib/features/tasks/data/tasks_repository.dart
    + setCompleted(id, completed): PATCH /todos/{id}
  lib/features/tasks/controller/tasks_controller.dart
    + toggle(id): flip in state first, call the repository,
      restore the previous list and return the error message on failure
  lib/features/tasks/presentation/tasks_screen.dart
    tile icon calls toggle(); show the returned message with showMessage

Tests
  test/features/tasks_controller_test.dart
    + toggle stays when the server agrees
    + toggle rolls back when the server refuses (HTTP 422)

Out of scope
  Offline queueing.
```

### 4. Review

Checked against the ticket and `CLAUDE.md`: state change in the controller,
screen only wires the tap and shows the message, both paths tested. Approved.

### 5. Implementation

```dart
Future<String?> toggle(int id) async {
  final before = state.tasks;
  final task = before.firstWhere((t) => t.id == id);
  state = state.copyWith(tasks: [for (final t in before) t.id == id ? t.copyWith(completed: !t.completed) : t]);
  try {
    await _repo.setCompleted(id, !task.completed);
    return null;
  } on ApiException catch (e) {
    state = state.copyWith(tasks: before);
    return e.message;
  }
}
```

### 6. Verification

```bash
flutter analyze   # No issues found
flutter test      # All tests passed
```

### 7. Commit

```
feat(tasks): APP-42 toggle tasks optimistically and roll back on failure
```

## Setting it up

1. Copy `.mcp.example.json` to `.mcp.json` and adjust the servers to the ones
   your team uses (check each vendor's MCP docs for the current URL). Never
   commit real tokens; the servers here sign in with OAuth.
2. Open the project in Claude Code. It reads `CLAUDE.md` automatically.
3. Start each task from a ticket key and ask for a plan first.
