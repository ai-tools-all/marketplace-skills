# Decision deliberation under uncertainty

Use this mode when a decision has meaningful tradeoffs, several plausible futures,
or consequences that depend on assumptions that may change. Skip it for factual
questions, reversible low-cost choices, or decisions the user has already made.

## Map the decision

Create a plan that states:

- the exact decision and the current default;
- the variable that changes, its magnitude, and the time horizon;
- the objective, constraints, affected stakeholders, and irreversible effects;
- known evidence, assumptions, and important unknowns;
- the date or observable condition by which a choice is needed.

Make the conditional precise. Replace “what if this fails?” with a concrete event
such as “what if error rate remains above 5% for three releases?”

## Explore plausible branches

Use only the branches that expose a material difference:

- **Likely:** the path best supported by current evidence.
- **Upside:** important assumptions hold and the main opportunity is realized.
- **Downside:** two material assumptions fail together.
- **Contrarian:** a central consensus assumption is wrong.
- **Wild card:** an important variable outside the current model enters.
- **Second order:** the immediate result triggers later effects that reverse or
  amplify the first-order outcome.

For every branch record:

| Field | Question |
| --- | --- |
| Assumptions | What must be true for this branch to occur? |
| Evidence | Which observations currently support or weaken it? |
| Early signals | What would show that this branch is becoming more likely? |
| Consequences | What happens immediately and later? |
| Response | What action becomes appropriate if its trigger appears? |

Use numeric probabilities only when evidence supports calibration. Otherwise use
ordered or qualitative likelihood and say what would change it. The branches are
planning aids, not predictions.

## Deliberate through distinct lenses

For a decision with unresolved tradeoffs, create a review and examine it through
three to five lenses chosen for productive disagreement:

- **Architect:** system structure, dependencies, and failure containment.
- **Empiricist:** available evidence, measurement quality, and missing checks.
- **Pragmatist:** cost, schedule, reversibility, and the next executable step.
- **Contrarian:** the strongest case against the leading option.
- **Stakeholder:** who gains, who bears risk, and adoption consequences.
- **Futurist:** second-order effects and option value over time.

Each lens must expose a distinct assumption, risk, or recommendation. Do not invent
disagreement when the evidence converges, and do not count simulated perspectives
as independent evidence.

Synthesize the review into:

1. points of convergence supported by evidence;
2. the central unresolved tension;
3. the blind spot or missing information;
4. the recommended path and confidence;
5. robust actions that help across several branches;
6. hedges that limit downside without blocking upside;
7. observable triggers that should reopen or change the decision.

## Keep the decision alive

- Put the original decision frame and scenarios in a `plan`.
- Put the multi-lens assessment and current verdict in a `review`.
- Record new evidence that changes a branch in a `finding`.
- At a `checkpoint`, record the selected path, rejected options, assumptions,
  triggers, and the next review date or condition.
- Graduate a lesson only when it remains useful beyond this decision.

When a trigger fires, create a new plan or review rather than rewriting the old
record. This preserves which assumptions were available when the decision was made.
