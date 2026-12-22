# Window and session code

The locked-down window code for the `electron-security` skill, for `src/desktop/src/main/window.ts`. It replaces the generated `createWindow`. It has the controls that every window needs in one file, so a review can check them in one place.

```ts
import { app, BrowserWindow, net, protocol, session, shell } from 'electron'
import { isAbsolute, join, relative } from 'node:path'
import { pathToFileURL } from 'node:url'

const APP_ORIGIN = 'app://ui'
const devUrl = app.isPackaged ? undefined : process.env['ELECTRON_RENDERER_URL']
const rendererOrigin = devUrl ? new URL(devUrl).origin : APP_ORIGIN

// Before the app is ready: gives app:// pages a real origin, like https:// pages have.
protocol.registerSchemesAsPrivileged([
  { scheme: 'app', privileges: { standard: true, secure: true, supportFetchAPI: true } }
])

/** Call once, when the app is ready and before the first window. */
export function secureSession(): void {
  const root = join(__dirname, '../renderer')
  protocol.handle('app', (request) => {
    const { host, pathname } = new URL(request.url)
    const file = join(root, decodeURIComponent(pathname))
    const path = relative(root, file)
    if (host !== 'ui' || !path || path.startsWith('..') || isAbsolute(path)) {
      return new Response('Not found', { status: 404 })
    }
    return net.fetch(pathToFileURL(file).toString())
  })

  // Electron grants every permission request unless the app decides.
  session.defaultSession.setPermissionRequestHandler((_contents, _permission, decide) =>
    decide(false)
  )
  session.defaultSession.setPermissionCheckHandler(() => false)
}

/** Every ipcMain handler calls this first. */
export function assertTrustedSender(event: Electron.IpcMainInvokeEvent): void {
  if (event.senderFrame?.origin !== rendererOrigin) throw new Error('Unexpected sender')
}

export function createWindow(): BrowserWindow {
  const window = new BrowserWindow({
    width: 900,
    height: 670,
    webPreferences: { preload: join(__dirname, '../preload/index.js'), sandbox: true }
  })
  window.webContents.setWindowOpenHandler(({ url }) => {
    if (URL.canParse(url) && new URL(url).protocol === 'https:') void shell.openExternal(url)
    return { action: 'deny' }
  })
  window.webContents.on('will-navigate', (event) => event.preventDefault())
  void window.loadURL(devUrl ?? `${APP_ORIGIN}/index.html`)
  return window
}
```

What each part does:

- **`app://` instead of `file://`.** A page on `file://` can read any file the user can, and has no usable origin. A page on `app://ui` has a real origin, so the content security policy's `'self'` and the sender check both work. The handler serves files from the renderer's build output only.
- **Permissions.** The page gets no camera, microphone, location, notifications or clipboard reading. When a feature needs one, allow that permission by name.
- **Links.** Only `https:` links leave the app, in the user's browser. The page itself never navigates away. `loadURL` is not affected by the `will-navigate` handler, and neither is Vite's hot reload.
- **Development.** The page comes from Vite's server on `localhost`, so the trusted origin is that server's. `app.isPackaged` makes sure that a packaged app never reads the address from the environment.

Use it in `index.ts`:

```ts
void app.whenReady().then(async () => {
  secureSession()
  ipcMain.handle('orders:open', async (event, id: unknown) => {
    assertTrustedSender(event)
    // … validate, then call the host
  })
  // … start the host
  createWindow()
})
```
