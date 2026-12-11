# Evidence-backed execution loop

Use this loop for sustained work where several attempts, branches, or agents may
contribute to one objective. Skip it for a one-step edit or a factual answer.

## 1. Frame the work before changing the artifact

Record in a plan:

- the objective and current baseline;
- the acceptance check or evaluator, including the desired direction;
- the candidate hypothesis and at least one plausible rival explanation;
- the expected observation if the hypothesis is right;
- the observation that would reject it or leave it unresolved;
- the time, cost, or iteration stopping condition.

Keep observation, interpretation, hypothesis, and evidence distinct. A plausible
explanation is not yet a finding, and a development score is not proof that a
change generalizes.

When the cause is uncertain, generate rivals before selecting a test. Include
plausible classes such as an implementation defect, an evaluator or measurement
artifact, an environmental difference, and a mistaken product or scientific
assumption. Do not force a fixed number or treat the candidates as equally likely.
Choose the next test for how well it separates live rivals, not only for how likely
it seems to produce a positive result.

A compact plan can use this matrix:

| Candidate | Expected observation | What would weaken it | Discriminating check | Status |
| --- | --- | --- | --- | --- |
| Candidate explanation | Observable prediction | Contrary or indeterminate result | Exact command or review | pending |

Keep candidates labeled as candidates until evidence changes their status. Rejecting
one candidate does not prove the remaining candidate when unconsidered explanations
may still exist.

For optimization over many attempts, use a fast development check during search
and reserve a separate held-out check for promotion when practical. Do not tune
against the held-out result.

## 2. Isolate competing candidates

Use one linked git worktree per candidate when attempts may run in parallel or
touch overlapping files. Run every doc command from the intended worktree; the
scripts place its `docs/` changes in that checkout.

In each plan or finding, record enough provenance to reproduce the attempt:

```markdown
- Worktree: /absolute/path/when-useful
- Branch: experiment/candidate-name
- Commit: <sha>
- Baseline check: <command and result>
- Candidate check: <command and result>
```

Paths are useful for an active local checkpoint. Prefer branch names, commits,
and repository-relative artifact paths in durable learnings that may move to
another machine.

## 3. Turn results into evidence

Create a finding after an attempt and label its outcome `confirmed`, `rejected`,
`inconclusive`, or `unverified`. Include:

- what changed;
- the exact check that ran;
- observed results and uncertainty;
- whether the result discriminates between the candidate and its rivals;
- failures, deviations from the plan, and unexpected side effects;
- the artifact version that produced the result.

If a check could not run, say `unverified` and preserve the reason. Do not invent
a score or promote a candidate on missing evidence.

## 4. Review against the declared gate

Create a review when a result may replace the current best or close the task.
Judge it against the acceptance criteria written before the attempt. Use a clear
verdict such as `pass`, `fail`, or `inconclusive`, and make every concern point to
evidence and a bounded action.

Promote a candidate only after the relevant gate passes. Stop iterating when the
acceptance threshold is met or the declared budget is exhausted; repeated changes
without a new hypothesis usually add noise.

## 5. Reflect at checkpoints

A checkpoint should let a fresh agent continue cold. In addition to the standard
checkpoint sections, answer:

- What worked, and which evidence supports it?
- What failed, and what did the failure rule out?
- Which assumption changed?
- What remains uncertain or unverified?
- Which candidates are ready to run now, and what blocks the others?
- What is the smallest next experiment that reduces the most uncertainty?

This reflection is operational state, not a polished retrospective. Preserve
negative results because they prevent later agents from repeating dead ends.

## 6. Graduate stable learning

Use `learn` only when an insight is reusable beyond one attempt. Distill the
condition, action, observed effect, limitations, and links to the supporting
findings. Keep tentative or one-off observations in findings until repeated or
otherwise well supported.
