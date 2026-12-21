## Web API

This template builds HTTP services: ASP.NET Core Minimal APIs, with background work in Worker Services and contracts shared through a small contracts library.

- **Endpoints:** REPR (request, endpoint, response). One endpoint per file, its request and response records beside it, endpoints grouped by feature.
- **Errors:** RFC 9457 Problem Details (`application/problem+json`) for every error response. Map exceptions to Problem Details in middleware; never return a stack trace.
- **HTTP semantics:** follow RFC 9110 (methods, status codes), RFC 9205 (building protocols on HTTP) and RFC 3986 (URIs). Version in the URL (`/api/v1/...`) and page lists with cursors. The `http-api` skill has the detail, including REPR and Problem Details.
- **OpenAPI:** update the OpenAPI description with every endpoint change.
- **Health:** expose `/health`, `/health/live` and `/health/ready`. Instrument with `AddAspNetCoreInstrumentation()` and `AddHttpClientInstrumentation()` on the OpenTelemetry builder.

### Web security

- Authenticate with OAuth 2.0 / OpenID Connect (PKCE for public clients) and enforce authorisation server-side with policies.
- List CORS origins explicitly; `AllowAnyOrigin()` is for local experiments only.
- Send HSTS, `Content-Security-Policy`, `X-Content-Type-Options: nosniff`, `frame-ancestors` (or `X-Frame-Options`), `Referrer-Policy` and `Permissions-Policy`.
- Use antiforgery for cookie-authenticated state changes, rate limiting (`AddRateLimiter`) on public endpoints, and `EnableSensitiveDataLogging(false)` outside development.
- Check against the OWASP API Security Top 10. Skills: `dotnet-authn-authz`, `aspnetcore-api-security`, `browser-security-headers`.

### Web ask-first triggers

Also ask before coding when these are unclear: the identity provider and its flows and scopes, the persistence technology, the messaging approach, the API versioning policy, and middleware order (authentication, CORS, rate limiting).

## Blazor UI

This template adds Blazor UI projects and Razor Class Libraries (RCLs).

- **Hosting model per feature:** Server, WebAssembly or static SSR is decided feature by feature. It is an ask-first decision; never assume one.
- The UI talks to the core through the API (WebAssembly) or through application services (Server). Share only contract records with the WebAssembly client, never core business types.
- Put reusable components in RCLs and keep JavaScript interop to a minimum.
- Treat everything in the WebAssembly client as public: no secrets, no authorisation decisions that the server does not repeat.
- Skills: `blazor-architecture`, `css-design-system`, `blazor-wasm-security`, `signalr-and-real-time-security`.

### Browser automation

The Playwright CLI is installed in the dev container, with browsers, and its skill is in `.claude/skills/`. Run `playwright-cli --help` for the commands. Use it to check UI behaviour in a real browser after a UI change.
