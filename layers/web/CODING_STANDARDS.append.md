## Web API

- **Endpoints:** REPR (request, endpoint, response). One endpoint per file, its request and response records beside it, endpoints grouped by feature.
- **Errors:** RFC 9457 Problem Details (`application/problem+json`) for every error response. Map exceptions to Problem Details in middleware; never return a stack trace.
- **HTTP semantics:** follow RFC 9110 (methods, status codes), RFC 9205 (building protocols on HTTP) and RFC 3986 (URIs). Version in the URL (`/api/v1/...`) and page lists with cursors. The `http-api` skill has the detail, including REPR and Problem Details.
- **OpenAPI:** update the OpenAPI description with every endpoint change.
- **Health:** expose `/health`, `/health/live` and `/health/ready`. Instrument with `AddAspNetCoreInstrumentation()` and `AddHttpClientInstrumentation()` on the OpenTelemetry builder.
- **Proportion:** an endpoint can call a feature's service directly in a small API. Add a mediator, or separate command and query handlers, when the endpoints grow cross-cutting behaviour (validation, transactions, auditing) worth one pipeline.
