## .NET

This template's stack is C# on .NET 11, in the template's dev container.

- **Root namespace:** `{{NAMESPACE}}`
- Name projects after the product and its features, not after the layers (no `.Domain` or `.Application` projects by default).

### Build and test

```bash
dotnet build          # warnings are errors
dotnet test           # TUnit on Microsoft Testing Platform
dotnet list package --vulnerable --include-transitive
```

A change is done when `dotnet build` and `dotnet test` pass with no warnings. The C# rules are in the .NET section of [CODING_STANDARDS.md](CODING_STANDARDS.md); TUnit syntax is in `tunit-testing`.

### Check .NET APIs against Microsoft Docs

Training data lags behind .NET. Before relying on a .NET, C#, ASP.NET Core or Azure SDK API, a package version, or a claim that a feature exists in the version in use, look it up with the Microsoft Learn MCP server (`microsoft-learn` in `.mcp.json`). Use the NuGet MCP server (`nuget`) for package versions and vulnerabilities. Prefer what the BCL and framework already provide over a new package.

### Packages

Versions live in `Directory.Packages.props` (central package management); project files reference packages without versions.

### .NET security

- Secrets come from `dotnet user-secrets` in development.
- Skills: `dotnet-security-review` (the .NET examples for `security-review-core`, `owasp-secure-code-review` and `ci-cd-ssdf-security`), `security-sources`, `csharp-codeql-cwe`, `secrets-and-configuration`, `data-access-and-validation`, `serialization-file-upload-and-deserialization`, `supply-chain-and-dependencies`.

### .NET skills

`tunit-testing`, `code-analyzers`.
