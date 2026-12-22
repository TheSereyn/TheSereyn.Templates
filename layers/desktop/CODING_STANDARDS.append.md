## Desktop app

### Structure

- Business rules live in C# feature projects. A rule in a React component, the preload script or the main process is in the wrong place.
- The preload API names what the user can do (`orders.list()`), not how it travels. It never exposes a general "send any message" function.
- Contract records change in both halves in the same commit (see `electron-dotnet`).

### TypeScript

- Keep `strict` on. No `any`, unless a comment explains why no better type is possible; prefer `unknown` and narrow it.
- Validate data where it arrives. A type assertion on a message, a file or a parsed JSON value is a claim, not a check.
- Do not leave a promise unhandled: await it, return it, or handle its failure.
- Name files and exports after the feature, as in the C# half. Two-space indentation, as `.editorconfig` sets.

### React

- Function components and hooks. Keep components small, and move anything beyond display state into a hook or behind the preload API.
- Every call to the .NET process has a loading, a failure and a result state in the interface.
- Clean up in effects: a listener or subscription that an effect adds, its cleanup removes.
- Styles use design tokens, CUBE CSS and CSS Modules, and the theme follows the operating system unless the user picks one (the `css-design-system` skill and its `react.md`).

### Tests

- **TypeScript:** Vitest is the default for unit tests. Keep logic in plain functions and hooks, so most tests need no Electron.
- **C#:** TUnit, as in the .NET section. Test features directly, not through the interface.

### Exceptions to the .NET section

- **Logging:** the host writes nothing to stdout, because stdout carries the messages to the interface. Send logs to stderr or a file in the user's app data folder, and configure any console logger to use stderr. Never use `Console.WriteLine` in the host or in anything it calls.
- **Observability:** nothing leaves the user's machine until the user agrees. Leave the OTLP exporter unregistered by default, ask in the app, and respect a later change of mind. Local logs and traces for the developer are fine.
