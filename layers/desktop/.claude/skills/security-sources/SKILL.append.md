## Desktop sources

These extend the catalog for this template. The browser security sources above also apply to the renderer, except where they describe HTTP headers or Blazor.

| # | Title | URL | Applies to | Referenced by |
|---|-------|-----|-----------|---------------|
| 15 | Electron: Security | [electronjs.org](https://www.electronjs.org/docs/latest/tutorial/security) | Electron main process, preload and renderer | `electron-security` |
| 16 | Electron: `safeStorage` | [electronjs.org](https://www.electronjs.org/docs/latest/api/safe-storage) | Credentials on the user's machine | `electron-security` |
| 17 | Electron: Fuses | [electronjs.org](https://www.electronjs.org/docs/latest/tutorial/fuses) | Packaged Electron apps | `electron-security` |

Electron's own documentation is authoritative for its settings and defaults. They change between major versions, so check the page against the Electron version in `src/desktop/package.json`.
