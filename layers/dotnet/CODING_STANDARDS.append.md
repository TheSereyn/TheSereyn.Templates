## .NET

`Directory.Build.props` turns on `AnalysisLevel=latest-all`, `EnforceCodeStyleInBuild`, nullable reference types and `TreatWarningsAsErrors`. `.editorconfig` holds the style and naming rules, and the build enforces them. Fix the cause of an analyzer warning; suppress only with a justification comment at the narrowest scope (see `code-analyzers`).

- **Nullable:** no `!` null-forgiving operator without a comment explaining why the value cannot be null.
- **Namespaces:** file-scoped, matching the folder.
- **Naming:** PascalCase for types, methods, properties and constants; camelCase for locals and parameters; `_camelCase` for private fields; `I` prefix for interfaces; `Async` suffix on async methods.
- **Guard clauses:** `ArgumentNullException.ThrowIfNull`, `ArgumentException.ThrowIfNullOrWhiteSpace` and friends at public boundaries.
- **Async all the way:** no `.Result`, `.Wait()` or `.GetAwaiter().GetResult()`. Every async method takes a `CancellationToken` and passes it on. Outbound I/O has an explicit timeout.
- **Configuration:** strongly-typed options classes bound with `services.Configure<T>(configuration.GetSection(T.SectionName))` and injected as `IOptions<T>`. Precedence, highest first: secret store, environment variables (`Section__Key`), `appsettings.{Environment}.json`, `appsettings.json`.
- **Observability:** OpenTelemetry for traces, metrics and logs through the unified `AddOpenTelemetry()` builder with the OTLP exporter, configured by `OTEL_EXPORTER_OTLP_ENDPOINT` and `OTEL_SERVICE_NAME`. Structured logging with message templates; custom spans through an `ActivitySource`, custom metrics through a `Meter`.
- **Tests:** TUnit (`[Test]`, `await Assert.That(...)`), never xUnit, NUnit or MSTest. Name tests `Method_Scenario_ExpectedResult`.
- **Patterns in .NET:** a mediator can be a small hand-written dispatcher over DI as easily as a package; choose by the project's size. Domain events can be raised from entities and dispatched after a unit of work commits. Prefer records for commands, queries and events.
- **Project structure:** folders in one project while it is small, separate class libraries once it has real substance. The core's projects reference no infrastructure packages.
