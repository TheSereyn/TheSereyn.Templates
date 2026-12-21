# {{PROJECT_NAME}}

{{DESCRIPTION}}

- **Root namespace:** `{{NAMESPACE}}`

## Project profile

`/setup` fills this section; update it when the stack or obligations change.

- **Stack:** not recorded yet (default: C# on .NET 11, the template's dev container).
- **Compliance frameworks:** not recorded yet. Apply only the compliance skills for frameworks listed here.

## How we work

Work in **vertical slices**. Each slice, small or large, ends in a feature you can run and use: a minimum viable product at the feature level, not production polish. A large slice is a GitHub milestone with several issues; a small one is a single issue. Keep each unit of work small and complete. Use the `slice-planning` skill to cut an idea into slices.

Design with **SOLID** and a **loose Clean Architecture**:

- Business rules sit at the centre and depend on nothing outward. Infrastructure (databases, HTTP clients, messaging, the file system) depends inward, through interfaces the core owns.
- Entry points (endpoints, UI, commands) compose the application and hold no business logic.
- Name projects and folders after the product and its features, not after the layers (no `.Domain` or `.Application` projects by default).
- Separate class libraries are preferred once a project has real substance; folders in one project are fine while it is small. Size the structure to the project.

Build with **TDD**: red, green, refactor. Write the failing test first, make it pass with the simplest code, then clean up. Test failure cases as well as success (a regex that rejects what it should, an endpoint that returns 400 on bad input). Cover behaviour that matters, not every line. When requirements change, review the existing tests against them and delete or rewrite the ones that no longer fit. Follow the `tdd` skill; TUnit syntax is in `tunit-testing`.

Keep **momentum**. Tests must pass before a commit, but a bug that is not quick to fix and does not block the current slice gets recorded as a GitHub issue (with what you saw and how to reproduce it), and work moves on. Deeper security and code review happens at the **release gate** (the `release-gate` skill) before a release, not on every commit.

### Git flow

- One feature branch per slice or issue, branched from the default integration branch. Open a pull request for review; the owner reviews and merges.
- Commit small and often: a commit per red, green or refactor step is normal.
- Conventional commit messages: `feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `chore:`. Reference the issue in the PR (`Closes #12`).

## Build and test

```bash
dotnet build          # warnings are errors
dotnet test           # TUnit on Microsoft Testing Platform
dotnet list package --vulnerable --include-transitive
```

A change is done when `dotnet build` and `dotnet test` pass with no warnings.

## Code quality

`Directory.Build.props` turns on `AnalysisLevel=latest-all`, `EnforceCodeStyleInBuild`, nullable reference types and `TreatWarningsAsErrors`. `.editorconfig` holds the style and naming rules, and the build enforces them. Fix the cause of an analyzer warning; suppress only with a justification comment at the narrowest scope (see `code-analyzers`).

- **Nullable:** no `!` null-forgiving operator without a comment explaining why the value cannot be null.
- **Namespaces:** file-scoped, matching the folder.
- **Naming:** PascalCase for types, methods, properties and constants; camelCase for locals and parameters; `_camelCase` for private fields; `I` prefix for interfaces; `Async` suffix on async methods.
- **Guard clauses:** `ArgumentNullException.ThrowIfNull`, `ArgumentException.ThrowIfNullOrWhiteSpace` and friends at public boundaries.
- **Async all the way:** no `.Result`, `.Wait()` or `.GetAwaiter().GetResult()`. Every async method takes a `CancellationToken` and passes it on. Outbound I/O has an explicit timeout.
- **Configuration:** strongly-typed options classes bound with `services.Configure<T>(configuration.GetSection(T.SectionName))` and injected as `IOptions<T>`. Precedence, highest first: secret store, environment variables (`Section__Key`), `appsettings.{Environment}.json`, `appsettings.json`.
- **Observability:** OpenTelemetry for traces, metrics and logs through the unified `AddOpenTelemetry()` builder with the OTLP exporter, configured by `OTEL_EXPORTER_OTLP_ENDPOINT` and `OTEL_SERVICE_NAME`. Structured logging with message templates; custom spans through an `ActivitySource`, custom metrics through a `Meter`.
- **Tests:** TUnit (`[Test]`, `await Assert.That(...)`), never xUnit, NUnit or MSTest. Name tests `Method_Scenario_ExpectedResult`.

## Check .NET APIs against Microsoft Docs

Training data lags behind .NET. Before relying on a .NET, C#, ASP.NET Core or Azure SDK API, a package version, or a claim that a feature exists in the version in use, look it up with the Microsoft Learn MCP server (`microsoft-learn` in `.mcp.json`). Use the NuGet MCP server (`nuget`) for package versions and vulnerabilities. Prefer what the BCL and framework already provide over a new package.

## Dependencies

- Add a package only when the task needs it and the framework has no equivalent.
- Prefer MIT or Apache 2.0 licences and well-maintained packages with a clear publisher.
- Versions live in `Directory.Packages.props` (central package management); project files reference packages without versions.
- A new dependency is an ask-first decision.

## Security

- Validate every external input at the boundary; check ownership before acting on a client-supplied identifier.
- Parameterise SQL and shell arguments; encode output for its context (HTML, URL, JSON).
- Secrets come from `dotnet user-secrets` in development and from a secret store or environment variables in production. Nothing secret goes in source, config files or logs.
- Log opaque identifiers, never PII, tokens or full request and response bodies.
- Think through STRIDE threats when designing anything that crosses a trust boundary.
- For a security review, start from `security-review-core`. Track findings with `security-register`: an exploitable finding goes in a private security advisory, never a public issue.

## Ask first

Stop and ask before coding when any of these is unclear or about to change:

- The scope of the slice and what "done" means.
- Architecture boundaries: new projects, module splits, where a responsibility lives.
- Security-sensitive behaviour: authentication, authorisation, secrets, personal or regulated data.
- A new dependency, a change to the build or analyzer settings, or a change to CI.
- Deployment target, environments, or non-functional targets (latency, throughput, cost).
- Anything that would depart from this file.

## Skills

Skills live in `.claude/skills/`. Reach for them by name:

- **Planning:** `requirements-gathering` (discovery interview for a vague idea), `slice-planning` (idea to vertical slices and issues).
- **Building:** `tdd`, `tunit-testing`, `code-analyzers`.
- **Releasing:** `release-gate` (open bugs, deep security and code review, fix-or-ship decision).
- **Security** (entry point `security-review-core`): `security-sources`, `owasp-secure-code-review`, `csharp-codeql-cwe`, `secrets-and-configuration`, `data-access-and-validation`, `serialization-file-upload-and-deserialization`, `supply-chain-and-dependencies`, `ci-cd-ssdf-security`, `security-register`.
- **Compliance** (only for the frameworks in [Project profile](#project-profile)): `compliance-gdpr`, `compliance-hipaa`, `compliance-iso27001`, `compliance-pcidss`, `compliance-soc2`.
