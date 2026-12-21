---
name: slice-planning
description: "Turn an idea, feature or requirements document into vertical slices, each ending in a usable feature, and create them on GitHub as a milestone with issues (large slice) or a single issue (small slice). Use when planning new work, breaking down a feature, or turning docs/planning/requirements.md into issues."
---

# Slice Planning

A **vertical slice** cuts through every layer the feature needs (UI or endpoint or command, application logic, persistence, tests) and ends in something a user can run. It is a minimum viable product at the feature level: working and usable, not polished. A slice is never "the data layer" or "set up the API".

## Steps

1. **Read the inputs.** `AGENTS.md` for the stack and architecture, `docs/planning/requirements.md` if it exists, and the idea or issue the user gave. If the idea is still vague, offer the `requirements-gathering` interview first.

2. **Find the thinnest end-to-end path.** The first slice is the smallest thing a user could run that proves the shape of the system: one endpoint that reads and writes real storage, one page that shows real data, one command that completes. Leave validation depth, edge-case UX and performance for later slices.

3. **Cut the rest into slices.** Each later slice adds one capability a user would notice. For each, write:
   - **Goal:** one sentence, from the user's side ("A customer can cancel an order before it ships").
   - **Acceptance criteria:** observable behaviour, at least one success and one failure case ("Cancelling a shipped order returns 409 with a Problem Details body").
   - **Requirements covered:** the requirement IDs it delivers, when a requirements document exists.
   - **Size:** a **single issue** if one pull request will deliver it; a **milestone with issues** if it needs several. Each issue in a milestone is itself a small, complete unit of work that leaves the build green and the feature runnable.

4. **Order them.** First slice first, then by value and risk: high-value or high-uncertainty slices early, dependencies before what depends on them. Mark a slice that is really a question as a time-boxed **spike** issue whose output is a decision, not code.

5. **Check the plan.** Every slice ends in something runnable; every Must requirement lands in exactly one slice; no issue is a horizontal layer; every slice has a failure-case criterion. Fix the plan until all four hold.

6. **Show the plan and agree it.** Present the slices as a list (goal, size, issues) and change it until the user agrees. Create nothing on GitHub before that.

7. **Create it on GitHub** with `gh`:

   ```bash
   # Large slice: a milestone, then its issues
   gh api repos/{owner}/{repo}/milestones -f title="Slice 2: Order cancellation" -f description="<goal and acceptance criteria>"
   gh issue create --milestone "Slice 2: Order cancellation" --title "Cancel an unshipped order" \
     --body "<acceptance criteria, including the failure case; link to requirements>"

   # Small slice: one issue
   gh issue create --title "Show order history on the account page" --body "<goal and acceptance criteria>"
   ```

   Planning is done when every agreed slice exists as a milestone or issue, and the user has the list of links.

## Working a slice

Work one issue at a time on its own feature branch, test-first (`tdd`), with small conventional commits and a pull request per issue. Close the milestone when its last issue merges and the feature runs end to end.
