## Command-line tool

This template builds command-line tools with System.CommandLine (parsing, routing) and Spectre.Console (tables, progress, prompts). One handler per command. Check APIs against [System.CommandLine on Microsoft Learn](https://learn.microsoft.com/dotnet/standard/commandline/) and [spectreconsole.net](https://spectreconsole.net/). The `cli-development` skill has the patterns.

- **Streams:** data to stdout, diagnostics and errors to stderr. Support piping, and never prompt when input or output is not a terminal.
- **Exit codes:** `0` for success, a documented non-zero code for each failure mode.
- **Help text** is the primary documentation: review `--help` output with every command change.
- **Observability:** use `ILogger<T>` rather than `Console.WriteLine` for diagnostics. Trace each command invocation as a span and record its exit code.

### CLI security

- Validate every argument at the parsing layer (validators, required options).
- Canonicalise file paths with `Path.GetFullPath()` and confirm they stay inside the expected root.
- Pass arguments to child processes through `ProcessStartInfo.ArgumentList`, never by concatenating a command string.
- Read credentials from environment variables or a credential store, not from arguments (they show in process listings).

### CLI ask-first triggers

Also ask before coding when these are unclear: single or multi-command structure, interactive or scripted use, output formats (human, JSON, CSV), packaging as a `dotnet tool`, and whether the tool wraps an API or works on local resources.
