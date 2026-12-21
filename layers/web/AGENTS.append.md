## Web API

This template builds HTTP services: ASP.NET Core Minimal APIs, with background work in Worker Services and contracts shared through a small contracts library. The endpoint, error and HTTP rules are in the Web API section of [CODING_STANDARDS.md](CODING_STANDARDS.md); the `http-api` skill has the detail.

### Web security

- Authenticate with OAuth 2.0 / OpenID Connect (PKCE for public clients) and enforce authorisation server-side with policies.
- List CORS origins explicitly; `AllowAnyOrigin()` is for local experiments only.
- Send HSTS, `Content-Security-Policy`, `X-Content-Type-Options: nosniff`, `frame-ancestors` (or `X-Frame-Options`), `Referrer-Policy` and `Permissions-Policy`.
- Use antiforgery for cookie-authenticated state changes, rate limiting (`AddRateLimiter`) on public endpoints, and `EnableSensitiveDataLogging(false)` outside development.
- Check against the OWASP API Security Top 10. Skills: `dotnet-authn-authz`, `aspnetcore-api-security`, `browser-security-headers`.

### Web ask-first triggers

Also ask before coding when these are unclear: the identity provider and its flows and scopes, the persistence technology, the messaging approach, the API versioning policy, and middleware order (authentication, CORS, rate limiting).
