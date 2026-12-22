## Blazor UI

This template adds Blazor UI projects and Razor Class Libraries (RCLs). The component and structure rules are in the Blazor section of [CODING_STANDARDS.md](CODING_STANDARDS.md).

- **Hosting model per feature:** Server, WebAssembly or static SSR is decided feature by feature. It is an ask-first decision; never assume one.
- Treat everything in the WebAssembly client as public: no secrets, no authorisation decisions that the server does not repeat.
- Skills: `blazor-architecture`, `css-design-system`, `blazor-wasm-security`, `signalr-and-real-time-security`.
