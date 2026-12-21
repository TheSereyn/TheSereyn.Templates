## Command-line tool

- **Commands:** one handler per command, with parsing kept apart from the handler's logic.
- **Streams:** data to stdout, diagnostics and errors to stderr. Support piping, and never prompt when input or output is not a terminal.
- **Exit codes:** `0` for success, a documented non-zero code for each failure mode.
- **Help text** is the primary documentation: review `--help` output with every command change.
- **Observability:** use `ILogger<T>` rather than `Console.WriteLine` for diagnostics. Trace each command invocation as a span and record its exit code.
