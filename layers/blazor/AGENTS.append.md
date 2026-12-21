## Blazor UI

This template adds Blazor UI projects and Razor Class Libraries (RCLs). The component and structure rules are in the Blazor section of [CODING_STANDARDS.md](CODING_STANDARDS.md).

- **Hosting model per feature:** Server, WebAssembly or static SSR is decided feature by feature. It is an ask-first decision; never assume one.
- Treat everything in the WebAssembly client as public: no secrets, no authorisation decisions that the server does not repeat.
- Skills: `blazor-architecture`, `css-design-system`, `blazor-wasm-security`, `signalr-and-real-time-security`.

### Browser automation

The Playwright CLI is installed in the dev container, with browsers, and its skill is in `.claude/skills/`. Run `playwright-cli --help` for the commands. Use it to check UI behaviour in a real browser after a UI change.
