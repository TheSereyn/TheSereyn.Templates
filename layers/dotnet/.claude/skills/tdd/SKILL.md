---
name: tdd
description: "Test-driven development loop for this project: red, green, refactor with TUnit, testing failure cases as well as success, without over-testing, and reviewing tests against requirements. Use when building a feature or fixing a bug, when writing tests first, or when requirements change and the existing tests need reviewing."
---

# TDD

Build every behaviour through the loop below. Each pass adds one behaviour; a feature is many small passes. TUnit syntax and commands are in `tunit-testing`.

## The loop

1. **List the behaviours.** From the issue's acceptance criteria, write a short list of behaviours to prove, success and failure side by side:
   - `ParseOrderCode accepts "ORD-1234"` / `ParseOrderCode rejects "ORD-12a4"`
   - `POST /orders returns 201 with a Location header` / `POST /orders returns 400 when lines are empty`

   A behaviour is something a caller can observe: a return value, an HTTP response, a stored record, a published message, an exit code. The list is done when every acceptance criterion has at least one success behaviour and at least one failure behaviour.

2. **Red.** Pick the next behaviour. Write one test for it, named `Method_Scenario_ExpectedResult`, then run it and watch it fail **for the expected reason** (the assertion fails, not a compile error or a missing dependency). A test you have never seen fail proves nothing.

3. **Green.** Write the simplest production code that makes that test pass. Run the whole suite: everything green.

4. **Refactor.** With the suite green, remove duplication, improve names and move code to where it belongs. Change no behaviour; run the suite after each step. Tests are code too; tidy them here.

5. **Commit** with a conventional message (`test:`, `feat:`, `refactor:`) and go back to step 2. The feature is done when the behaviour list is empty, the suite is green, and `dotnet build` shows no warnings.

## Failure cases

For each success case, ask what the matching failure looks like and prove that too:

- A validator or regex: one input it accepts **and** one it rejects as expected, including the edge just past the boundary.
- An endpoint: the 2xx response **and** the 400/404/409 response with its Problem Details.
- A dependency that can fail: the behaviour when it throws or times out.
- Authorisation: the allowed caller **and** the refused one.

A bug fix starts with a failing test that reproduces the bug.

## Right-sized tests

Test behaviour through the public surface, not implementation details. Keep tests that would catch a real regression; drop tests that only restate the code:

- One test per behaviour, with `[Arguments]` rows for the interesting inputs instead of a test per value.
- No tests for framework code, trivial getters, or private methods (test them through the public method that uses them).
- Prefer a fake you write over a mock that verifies every call; assert outcomes, not interactions.
- Integration tests (`WebApplicationFactory`, a real database in a container) for the paths that cross boundaries; unit tests for the rules inside.

## Reviewing tests against requirements

When requirements change, or before closing a slice, walk the test list against the current acceptance criteria:

- A test for behaviour that is no longer required: delete it.
- A test whose expectation changed: rewrite it, watch it go red against the old code, then change the code.
- A criterion with no test, or with no failure-case test: add it through the loop.

The review is done when every current criterion maps to at least one passing success test and one passing failure test, and no test asserts something the requirements no longer ask for.

## Momentum

Keep the suite green before every commit. If an unrelated bug turns up and is not quick to fix, record it as a GitHub issue (what you saw, how to reproduce it) and carry on with the slice, unless it blocks the slice.
