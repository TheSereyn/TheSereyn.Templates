# The connection, in code

A working starting point for the `electron-dotnet` skill. Rename the example messages to the project's own.

## .NET host

Contracts, in `src/{{NAMESPACE}}.Contracts`:

```csharp
namespace {{NAMESPACE}}.Contracts;

public sealed record HelloRequest(int ProtocolVersion);

public sealed record HelloResponse(int ProtocolVersion, string HostVersion);

public static class Protocol
{
    /// <summary>Raise this with every breaking change to a message.</summary>
    public const int Version = 1;
}
```

`Program.cs`:

```csharp
using {{NAMESPACE}}.Host;

// stdout carries the messages, so take it first and send any stray console output to stderr.
await using var input = Console.OpenStandardInput();
await using var output = Console.OpenStandardOutput();
Console.SetOut(Console.Error);

using var rpc = HostConnection.Create(output, input, new HostApi());
rpc.StartListening();

// Completes when the app closes stdin, so the host never outlives it.
await rpc.Completion;
```

`HostConnection.cs`:

```csharp
using System.Diagnostics.CodeAnalysis;
using System.Text.Json;
using StreamJsonRpc;

namespace {{NAMESPACE}}.Host;

internal static class HostConnection
{
    private static readonly JsonSerializerOptions _json = new(JsonSerializerDefaults.Web)
    {
        // Reject a message with a missing or null value, instead of filling in a default.
        RespectNullableAnnotations = true,
        RespectRequiredConstructorParameters = true,
    };

    [SuppressMessage("Reliability", "CA2000", Justification = "JsonRpc disposes the handler and its formatter.")]
    public static JsonRpc Create(Stream output, Stream input, HostApi api)
    {
        var formatter = new SystemTextJsonFormatter { JsonSerializerOptions = _json };
        return new JsonRpc(new HeaderDelimitedMessageHandler(output, input, formatter), api);
    }
}
```

`HostApi.cs`:

```csharp
using {{NAMESPACE}}.Contracts;
using StreamJsonRpc;

namespace {{NAMESPACE}}.Host;

internal sealed class HostApi
{
    [JsonRpcMethod("host/hello", UseSingleObjectParameterDeserialization = true)]
    public static HelloResponse Hello(HelloRequest request)
    {
        ArgumentNullException.ThrowIfNull(request);
        if (request.ProtocolVersion != Protocol.Version)
        {
            throw new LocalRpcException($"Expected protocol version {Protocol.Version}.") { ErrorCode = 1001 };
        }

        var version = typeof(HostApi).Assembly.GetName().Version?.ToString() ?? "unknown";
        return new HelloResponse(Protocol.Version, version);
    }
}
```

`JsonRpcMethod` methods must be public, even on an internal class. A larger host composes its features with dependency injection and passes `HostApi` its dependencies. If `HostApi` starts work that outlives a call, make it disposable and dispose it after `rpc.Completion`, so that the work stops with the app.

If the host uses `Microsoft.Extensions.Logging`, send every console log to stderr: `AddConsole(options => options.LogToStandardErrorThreshold = LogLevel.Trace)`.

## Main process

`src/desktop/src/main/host.ts` starts, stops and restarts the host. In a packaged app the host is in the app's resources folder, where the packaging configuration puts it (see `desktop-packaging`).

```ts
import { app } from 'electron'
import { spawn, type ChildProcessWithoutNullStreams } from 'node:child_process'
import { join } from 'node:path'
import {
  createMessageConnection,
  RequestType,
  StreamMessageReader,
  StreamMessageWriter,
  type MessageConnection
} from 'vscode-jsonrpc/node'

const PROTOCOL_VERSION = 1
const START_TIMEOUT = 10_000
const STOP_TIMEOUT = 3_000
const MAX_RESTARTS_PER_MINUTE = 3

const hello = new RequestType<
  { protocolVersion: number },
  { protocolVersion: number; hostVersion: string },
  void
>('host/hello')

function hostPath(): string {
  const name = process.platform === 'win32' ? '{{NAMESPACE}}.Host.exe' : '{{NAMESPACE}}.Host'
  return app.isPackaged
    ? join(process.resourcesPath, 'host', name)
    : join(app.getAppPath(), '../{{NAMESPACE}}.Host/bin/Debug/net11.0', name)
}

export class Host {
  #child?: ChildProcessWithoutNullStreams
  #connection?: MessageConnection
  #stopping = false
  #restarts: number[] = []

  /** The connection to the running host. Read it for each call, because a restart replaces it. */
  get connection(): MessageConnection {
    if (!this.#connection) throw new Error('The .NET host is not running')
    return this.#connection
  }

  async start(): Promise<void> {
    const child = spawn(hostPath(), [], { stdio: 'pipe', shell: false, windowsHide: true })
    const connection = createMessageConnection(
      new StreamMessageReader(child.stdout),
      new StreamMessageWriter(child.stdin)
    )
    connection.onError(([error]) => console.error('Host connection error', error))
    child.stderr.on('data', (chunk: Buffer) => process.stderr.write(chunk))

    let timer: NodeJS.Timeout | undefined
    const failed = new Promise<never>((_, reject) => {
      child.once('error', reject)
      child.once('exit', (code) => reject(new Error(`The .NET host exited with code ${code}`)))
      timer = setTimeout(() => reject(new Error('The .NET host did not answer')), START_TIMEOUT)
    })
    connection.listen()
    this.#child = child

    try {
      await Promise.race([
        connection.sendRequest(hello, { protocolVersion: PROTOCOL_VERSION }),
        failed
      ])
    } catch (error) {
      connection.dispose()
      child.kill()
      throw error
    } finally {
      clearTimeout(timer)
    }

    // Ready. From here on, an exit nobody asked for is a crash.
    this.#connection = connection
    child.once('exit', () => {
      connection.dispose() // rejects the calls still waiting for an answer
      this.#connection = undefined
      if (!this.#stopping) this.#restart()
    })
  }

  /** Closes stdin, which ends the host, and kills it if it does not exit in time. */
  async stop(): Promise<void> {
    this.#stopping = true
    const child = this.#child
    if (!child?.pid || child.exitCode !== null || child.signalCode !== null) return
    const exited = new Promise<void>((resolve) => child.once('exit', () => resolve()))
    child.stdin.end()
    const timer = setTimeout(() => child.kill(), STOP_TIMEOUT)
    await exited
    clearTimeout(timer)
  }

  #restart(): void {
    const now = Date.now()
    this.#restarts = [...this.#restarts.filter((time) => now - time < 60_000), now]
    if (this.#restarts.length > MAX_RESTARTS_PER_MINUTE) {
      console.error('The .NET host keeps stopping, so it is not started again')
      return
    }
    this.start().catch((error) => console.error('The .NET host did not restart', error))
  }
}
```

The parts of `src/desktop/src/main/index.ts` that use it, with the window code from the `electron-security` skill in `window.ts`:

```ts
import { Host } from './host'
import { assertTrustedSender, createWindow, secureSession } from './window'

const host = new Host()

void app.whenReady().then(async () => {
  secureSession()
  ipcMain.handle('orders:open', async (event, id: unknown) => {
    assertTrustedSender(event)
    if (!Number.isSafeInteger(id)) throw new Error('Invalid order id')
    return host.connection.sendRequest('orders/open', { id })
  })

  try {
    await host.start()
  } catch (error) {
    console.error(error)
    dialog.showErrorBox('The app could not start', 'Its background process did not start.')
    app.quit()
    return
  }
  createWindow()
})

// Give the host time to finish before the app exits.
let stopped = false
app.on('before-quit', (event) => {
  if (stopped) return
  event.preventDefault()
  void host.stop().finally(() => {
    stopped = true
    app.quit()
  })
})
```

## Preload

`src/desktop/src/preload/index.ts`, with one function for each thing the interface can ask for:

```ts
import { contextBridge, ipcRenderer } from 'electron'

const api = {
  openOrder: (id: number): Promise<Order> => ipcRenderer.invoke('orders:open', id)
}

export type Api = typeof api

contextBridge.exposeInMainWorld('api', api)
```

`src/desktop/src/preload/index.d.ts` tells the renderer about it:

```ts
import type { Api } from './index'

declare global {
  interface Window {
    api: Api
  }
}
```
