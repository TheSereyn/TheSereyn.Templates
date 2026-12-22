## Desktop sources

These extend the catalog for this template. The browser security sources above also apply to the renderer, except where they describe HTTP headers or Blazor.

| # | Title | URL | Applies to | Referenced by |
|---|-------|-----|-----------|---------------|
| 15 | Electron: Security | [electronjs.org](https://www.electronjs.org/docs/latest/tutorial/security) | Electron main process, preload and renderer | `electron-security` |
| 16 | Electron: `safeStorage` | [electronjs.org](https://www.electronjs.org/docs/latest/api/safe-storage) | Credentials on the user's machine | `electron-security` |
| 17 | Electron: Fuses | [electronjs.org](https://www.electronjs.org/docs/latest/tutorial/fuses) | Packaged Electron apps | `electron-security` |
| 18 | Electron: Context isolation | [electronjs.org](https://www.electronjs.org/docs/latest/tutorial/context-isolation) | Preload scripts | `electron-security` |
| 19 | Electron: Process sandboxing | [electronjs.org](https://www.electronjs.org/docs/latest/tutorial/sandbox) | Renderer processes and preload scripts | `electron-security` |

- **Why authoritative:** The Electron project writes and maintains these pages with the framework itself. They define its settings and defaults, and the first is its official security checklist.
- **Best used for:** Source 15 for any review of the Electron half. Source 16 for a review of stored credentials, 17 for a release build, and 18 and 19 for a change to a window or a preload script.

The defaults change between major versions, so check the page against the Electron version in `src/desktop/package.json`.
