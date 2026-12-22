## Desktop app

This template builds Windows and Linux desktop apps. The interface is Electron, React and TypeScript, and the business logic is C# in a separate .NET process. The rules for both halves are in the Desktop section of [CODING_STANDARDS.md](CODING_STANDARDS.md).

The template ships no Electron or .NET projects and pins no Electron version. Create them with the current create commands when the first slice needs them: the `electron-dotnet` skill has the commands, what to change in the generated app, and how to connect the two halves.

### Structure

| Part | Location | Holds |
|------|----------|-------|
| Renderer | `src/desktop/src/renderer/` | React components and view state. No business rules, no Node access |
| Preload | `src/desktop/src/preload/` | One small, typed API, with a function for each thing the interface can ask for |
| Main process | `src/desktop/src/main/` | Windows, menus, app lifecycle, and starting, stopping and calling the .NET process |
| Host | `src/<Project>.Host/` | The .NET process: message handling and composition. No business rules |
| Features | `src/<Project>.<Feature>/` | Business rules and use cases in C# |
| Contracts | `src/<Project>.Contracts/` | The records exchanged with the interface |

Calls go one way: renderer, preload, main process, host, feature. The renderer never reaches the .NET process, the file system or the network on its own.

### Build and test the interface

`dotnet build` and `dotnet test` cover the C# half. The Electron app has its own commands, run in `src/desktop`:

```bash
npm ci
npm run lint
npm run typecheck
npm test              # Vitest
npm run build
npm audit             # vulnerable packages
```

A change is done when the commands for the half it touches pass with no warnings, and both halves when it changes a contract.

### What the dev container can and cannot show

The dev container suits the .NET code, the interface code and tests on a virtual display. Start anything that opens a window with `xvfb-run -a`, for example `ELECTRON_DISABLE_SANDBOX=1 xvfb-run -a npm run dev` (only in the container: its runtime blocks Chromium's process sandbox). It cannot show how the app behaves on a real desktop: windows and menus, tray icons, notifications, file dialogs, the credential store, installers and updates. Try those on Windows and Linux before a release, and say which of them you have not tried.

### Desktop security

- The renderer is untrusted. Keep the sandbox and context isolation on, and give it one preload function for each action, never raw IPC.
- Every IPC handler checks who sent the message and validates its arguments. The host validates every message again.
- Start processes with an argument array and no shell. The app opens no network port.
- Secrets stay out of the renderer and go in the operating system's credential store. On Linux without one, do not save them.
- `electron-security` has the code and the review checklist. Use it with `security-review-core`.

### Desktop skills

`electron-dotnet`, `electron-security`, `desktop-packaging` (installers, signing, updates and CI), and `css-design-system` with its React rules in `react.md`.

### Desktop ask-first triggers

Also ask before coding when these are unclear or about to change: target platforms and package formats, how the two halves communicate, anything that opens a network port, what is stored on the user's machine and where, permissions a package asks for, and anything sent from the user's machine (telemetry, crash reports, update checks).
