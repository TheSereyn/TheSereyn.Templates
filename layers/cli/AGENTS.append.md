## Command-line tool

This template builds command-line tools with System.CommandLine (parsing, routing) and Spectre.Console (tables, progress, prompts). Check APIs against [System.CommandLine on Microsoft Learn](https://learn.microsoft.com/dotnet/standard/commandline/) and [spectreconsole.net](https://spectreconsole.net/). The command rules are in the CLI section of [CODING_STANDARDS.md](CODING_STANDARDS.md); the `cli-development` skill has the patterns.

### CLI security

- Validate every argument at the parsing layer (validators, required options).
- Canonicalise file paths with `Path.GetFullPath()` and confirm they stay inside the expected root.
- Pass arguments to child processes through `ProcessStartInfo.ArgumentList`, never by concatenating a command string.
- Read credentials from environment variables or a credential store, not from arguments (they show in process listings).

### CLI ask-first triggers

Also ask before coding when these are unclear: single or multi-command structure, interactive or scripted use, output formats (human, JSON, CSV), packaging as a `dotnet tool`, and whether the tool wraps an API or works on local resources.
