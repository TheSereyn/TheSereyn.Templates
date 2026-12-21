---
name: http-api
description: "HTTP API design and review for ASP.NET Core Minimal APIs: REPR endpoints, RFC 9457 Problem Details, status codes and method semantics (RFC 9110, 9205), URI design (RFC 3986), URL versioning and cursor pagination. Use when adding or changing an endpoint, designing error responses, or reviewing an API for standards conformance."
---

# HTTP API

Every endpoint follows the conventions below. When reviewing, apply every section to every endpoint in scope and report each check as described in [Review output](#review-output).

## Endpoints: REPR

Request, Endpoint, Response: one endpoint per file, its request and response records beside it, endpoints grouped in folders by feature. The endpoint maps the route, validates, calls into the application, and translates the result to HTTP. Business rules live in the application, not here.

```csharp
public sealed record CreateOrderRequest(string CustomerId, IReadOnlyList<OrderLine> Lines);
public sealed record CreateOrderResponse(string Id);

public static class CreateOrderEndpoint
{
    public static void Map(IEndpointRouteBuilder app) =>
        app.MapPost("/api/v1/orders", HandleAsync)
           .WithName("CreateOrder")
           .WithSummary("Creates an order")
           .Produces<CreateOrderResponse>(StatusCodes.Status201Created)
           .ProducesValidationProblem()
           .ProducesProblem(StatusCodes.Status409Conflict);

    private static async Task<IResult> HandleAsync(
        CreateOrderRequest request, IOrderService orders, CancellationToken cancellationToken)
    {
        var id = await orders.CreateAsync(request, cancellationToken);
        return TypedResults.Created($"/api/v1/orders/{id}", new CreateOrderResponse(id));
    }
}
```

Use `TypedResults` so the OpenAPI description reflects the real responses, and update the OpenAPI metadata with every endpoint change.

## Methods (RFC 9110)

| Method | Safe | Idempotent | Use for |
|--------|------|------------|---------|
| GET | Yes | Yes | Reading. No side effects, no request body. |
| HEAD | Yes | Yes | GET without the body. |
| POST | No | No | Creating, or triggering an action. |
| PUT | No | Yes | Replacing a resource with the full representation. |
| PATCH | No | No | Partial update, with a patch media type. |
| DELETE | No | Yes | Removing. No request body. |

For a POST that clients may retry, accept an `Idempotency-Key` header (IETF HTTPAPI draft) and return the first result for a repeated key.

## Status codes (RFC 9110)

- **200** read or update with a body; **201** created, with a `Location` header; **202** accepted for async work, with a way to check status; **204** success with no body.
- **400** malformed or invalid input, with field errors; **401** missing or bad credentials (say nothing about why); **403** authenticated but not allowed; **404** not found; **405** with an `Allow` header; **409** state conflict (duplicate, stale ETag); **422** valid syntax but semantically invalid; **429** rate limited, with `Retry-After`.
- **500** unexpected server failure: log the exception server-side, return a generic Problem Details.
- Choose between 403 and 404 so that callers cannot enumerate resources they may not see.
- Never return 200 with an error in the body.

## Errors: Problem Details (RFC 9457)

Every error response is `application/problem+json`:

```json
{
  "type": "https://example.com/problems/order-not-found",
  "title": "Order not found",
  "status": 404,
  "detail": "No order with ID 'abc-123' exists.",
  "instance": "/api/v1/orders/abc-123"
}
```

- `type` identifies the problem kind (`about:blank` when there is none); `title` stays the same for every occurrence of that kind; `detail` describes this occurrence.
- In ASP.NET Core, register `AddProblemDetails()`, use `UseExceptionHandler()` and `UseStatusCodePages()`, and return `TypedResults.Problem()` or `TypedResults.ValidationProblem()`.
- Map application exceptions (not-found, rule violations, conflicts) to Problem Details in one place, not in each endpoint.
- No stack traces, SQL, or internal identifiers in `detail`.

## URIs (RFC 3986)

- `/api/v{n}/{resource}`: version in the first path segment (`/api/v1/orders`). A breaking change gets a new version; additive changes do not.
- Lowercase, hyphen-separated, plural collections (`/api/v1/order-items`), instances by ID (`/api/v1/orders/{id}`).
- No trailing slashes, no file extensions; use `Accept` for content negotiation.

## Lists: cursor pagination

Every list endpoint pages with an opaque cursor, never with offsets:

```csharp
public sealed record PagedResponse<T>(IReadOnlyList<T> Items, string? NextCursor, bool HasMore);
```

Accept `?cursor=...&limit=...`, cap `limit` server-side, and treat the cursor as opaque to clients (encode it; validate it on the way back in).

## Emerging standards (IETF HTTPAPI)

Check the current state at <https://datatracker.ietf.org/group/httpapi/documents/> before adopting: the `RateLimit` header fields draft, `Idempotency-Key`, and link hints.

## Review output

Report one block per check:

```markdown
### [PASS/FAIL] Check
- **Standard:** RFC NNNN §X.Y (or "convention" for REPR, pagination, versioning)
- **Location:** file:line
- **Finding:** what the code does
- **Expected:** what the standard or convention requires
- **Fix:** the change that makes it conform
```

The review is complete when every endpoint in scope has a result for methods, status codes, Problem Details, URIs and, for list endpoints, pagination.

## References

- [RFC 9110 HTTP Semantics](https://www.rfc-editor.org/rfc/rfc9110.html), [RFC 9205 Building Protocols with HTTP](https://www.rfc-editor.org/rfc/rfc9205.html), [RFC 3986 URI](https://www.rfc-editor.org/rfc/rfc3986.html), [RFC 9457 Problem Details](https://www.rfc-editor.org/rfc/rfc9457.html)
- [Minimal APIs on Microsoft Learn](https://learn.microsoft.com/aspnet/core/fundamentals/minimal-apis)
