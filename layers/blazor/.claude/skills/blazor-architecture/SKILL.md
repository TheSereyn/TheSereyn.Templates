---
name: "blazor-architecture"
description: "Blazor architecture on .NET 11: render modes per feature, multi-frontend and RCL structure, performance, component lifecycle, state, DI lifetimes and current platform features. Use when adding a Blazor page or component, choosing a render mode, or reviewing Blazor structure."
---

# Blazor Architecture

## Render Modes

A Blazor Web App picks a render mode per page or component. Choose it **per feature** from the requirements; it is an ask-first decision.

| Mode | Use when | Trade-offs | `Scoped` lifetime |
|------|----------|------------|-------------------|
| **Static SSR** (no interactivity) | Content pages, forms that post back, SEO | No event handlers after render; .NET 11 adds client-side validation for `DataAnnotationsValidator` forms | Per request |
| **InteractiveServer** | Server-only data or logic, thin clients, internal apps | Needs a live SignalR circuit; server memory per user; latency-sensitive | Per circuit |
| **InteractiveWebAssembly** | Offline use, reduced server load, CDN hosting | Larger first download; everything in the client is public | Per app instance |
| **InteractiveAuto** | Fast first load and client-side execution after it | Components must behave the same under both runtimes; both hosts to configure | Server rules first, then WebAssembly |

Prefer static SSR and add interactivity only where a feature needs it. Set the mode on the component that needs it (`@rendermode InteractiveServer`) rather than globally, unless the whole app is interactive.

## Multi-Frontend Patterns

A single API can serve multiple Blazor applications:

```
API (Minimal APIs)
├── Web.Portal     (Blazor Server — internal staff)
├── Web.Customer   (Blazor WASM — external customers)
└── Web.Admin      (Blazor Server — administration)
```

Each frontend:
- Has its own Blazor project
- References only Shared contracts/DTOs
- Authenticates independently (different scopes/roles)
- WebAssembly clients call the API over HTTP; Server apps can call application services directly

## RCL Strategy (Razor Class Libraries)

Use RCLs for reusable UI components shared across multiple frontends:

```
src/
├── Web.Components/     # Shared RCL — buttons, forms, layouts, data display
├── Web.Portal/         # Portal-specific pages and components
└── Web.Customer/       # Customer-specific pages and components
```

### RCL Rules

- Components in RCLs should be presentation-only (no service injection for business logic)
- RCLs reference only shared contracts, never core business or infrastructure types
- Use `[Parameter]` for data and `[EventCallback]` for actions
- Keep JS interop in the RCL if the component requires it (encapsulate, don't leak)

## Performance

### Rendering

- Use `@key` on list items to help the diffing algorithm
- Use `Virtualize<T>` for large lists instead of rendering all items
- Use `ShouldRender()` to skip unnecessary re-renders
- Use streaming rendering (`[StreamRendering]`) for slow-loading data
- Debounce input events that trigger expensive operations

### State Management

- Prefer cascading parameters for simple state (theme, auth)
- Use scoped services for per-circuit/per-app state
- For complex state, use a state container pattern (observable service + `StateHasChanged`)
- Avoid `static` state — it's shared across all users in Server mode

### JS Interop Minimisation

- Prefer Blazor-native solutions over JS interop wherever possible
- When JS interop is needed:
  - Use `IJSRuntime` for simple calls
  - Use `IJSObjectReference` for module imports (lazy loading)
  - Dispose JS references properly (`IAsyncDisposable`)
  - Never pass large data through JS interop — use streaming APIs

### WASM Specific

- Consider AOT compilation for CPU-bound operations
- Use lazy assembly loading for large applications
- Enable Brotli compression for assets
- Profile download size and trim unused assemblies

## Component Lifecycle

Key lifecycle methods in order:

1. `SetParametersAsync` — Parameters set from parent
2. `OnInitialized` / `OnInitializedAsync` — First render initialization
3. `OnParametersSet` / `OnParametersSetAsync` — After parameters change
4. `OnAfterRender` / `OnAfterRenderAsync` — After DOM update (`firstRender` parameter for one-time setup)

### Rules

- Never call `StateHasChanged()` inside `OnInitialized` — it's already going to render
- Use `firstRender` check in `OnAfterRenderAsync` for JS interop setup
- Implement `IAsyncDisposable` to clean up event handlers, timers, and JS references
- Use `CancellationTokenSource` tied to disposal for async operations

## DI Lifetime Guidance

| Lifetime | Blazor Server | Blazor WASM |
|----------|--------------|-------------|
| **Transient** | New instance per injection | New instance per injection |
| **Scoped** | Per circuit (per user session) | Per application instance |
| **Singleton** | Shared across all circuits | Same as Scoped (only one instance) |

### Rules

- Use **Scoped** for user-specific state (auth, preferences, cart)
- Use **Transient** for stateless services
- Use **Singleton** sparingly in Server — it's shared across ALL users
- In WASM, Scoped and Singleton are effectively the same — prefer Scoped for consistency
- Never inject Scoped services into Singletons (captive dependency)

## Sharing Types Between API and Client

- **Share:** DTOs, request/response records, enums, constants (via Shared/Contracts project)
- **Never share:** core business types, repository interfaces, infrastructure types
- WASM clients are untrusted — all validation must be repeated server-side

## Current Platform Features (.NET 10 and 11)

Reach for these before writing your own:

- **Persistent component state:** `[PersistentState]` on a public property carries prerendered state into the interactive render, so data is not fetched twice. Under WebAssembly and Auto the persisted state is visible in the page: keep secrets and personal data out of it.
- **Forms:** `DataAnnotationsValidator` runs async rules (`AsyncValidationAttribute`, `IAsyncValidatableObject`) in every render mode, and validates in the browser on static SSR forms (.NET 11).
- **`CacheView`** caches the rendered output of an expensive, mostly static subtree during static SSR (.NET 11).
- **`Virtualize<T>`** handles variable item heights and can open at or scroll to an item (`InitialItemIndex`, `ScrollToItemAsync`) (.NET 11).
- **WebAssembly:** `IHostedService` background services and environment variables through `IConfiguration` (.NET 11). Standalone WebAssembly apps are served by `Microsoft.AspNetCore.Components.Gateway`.
- **Server:** circuits pick up a refreshed `ClaimsPrincipal` without reconnecting, and `ConfigureConnection` sets the SignalR connection options (.NET 11).
- **Analyzer BL0010:** call `InvokeVoidAsync` for JavaScript functions that return nothing.

Check the details for the version in use in [What's new in ASP.NET Core](https://learn.microsoft.com/aspnet/core/release-notes/aspnetcore-11).

## Styling

Styles follow the `css-design-system` skill and its `blazor.md`: design tokens, CUBE CSS and a `.razor.css` file per component.

## References

- [Blazor Documentation](https://learn.microsoft.com/aspnet/core/blazor)
- [Blazor Performance](https://learn.microsoft.com/aspnet/core/blazor/performance)
- [Blazor Lifecycle](https://learn.microsoft.com/aspnet/core/blazor/components/lifecycle)
- [Razor Class Libraries](https://learn.microsoft.com/aspnet/core/razor-pages/ui-class)
