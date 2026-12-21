# Coding standards

These standards describe a preference, not a rulebook. Patterns are chosen on a sliding scale: use one where it earns its place, and judge proportion rather than ticking off a checklist. Reviews apply them the same way.

The language-neutral principles come first. Each part of the stack adds its own section below them.

## Readable, organised code

- Write clean, organised code that is easy to navigate and read. A newcomer should find where a feature lives from its name.
- Name things in the project's own terms. When the project keeps a glossary (`GLOSSARY.md`), use its words and avoid the synonyms it rules out.
- Keep units small: a function or type does one thing and reads easily.
- Prefer clear code to comments. Comment the reason for a non-obvious choice, not what the code already says.

## Modules and seams

- Build deep modules: a small interface with real behaviour behind it. Callers should need to know little to use a module.
- The core owns its interfaces. Infrastructure (databases, HTTP clients, messaging, the file system) implements them at the seams and depends inward.
- Put interfaces at the seams where they buy something: a real second implementation, a test double for something slow or external, or a boundary you expect to change. An interface with one implementation and no seam is ceremony.

## Patterns where they earn their place

Reach for well-established patterns when the project's size and problem call for them:

- **Mediator:** a request is sent to its handler through a mediator, so callers do not know the handler. This is the pattern, not a particular package; how a project implements it is its own decision.
- **CQRS:** commands (which change state) and queries (which read it) are kept apart, with their own models where that helps.
- **Events:** domain events record something that happened inside the core; integration events tell other services about it.
- **Command objects:** an operation and its inputs as one object that can be validated, logged, queued or retried.

## Proportion

Ceremony scales with the project. A small project can call a service directly, or keep reads and writes together, where a large one benefits from the full pattern. Splitting code into many tiny functions to keep each one small is as much a smell as one long function. When a significant choice is made, such as adopting or dropping a pattern, record it as an architecture decision record in `docs/adr/`, through `/grill-with-docs` or the `domain-modeling` skill, which keep the format.

## Errors and inputs

- Validate input at the boundary where it enters, and fail with a clear message.
- Handle an error where something useful can be done about it; otherwise let it propagate. Never swallow one silently.
- Make invalid states hard to represent: prefer types and constructors that reject bad values over checks scattered through the code.

## Tests

- Test behaviour through the public interface of a module, not its internals.
- Cover failure cases as well as success.
- A test name says the scenario and the expected result.
