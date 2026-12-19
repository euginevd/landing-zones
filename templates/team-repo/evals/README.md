# evals

The deploy workflow runs `evals/run.sh` before every deploy and stops if it fails. Once `app/` has code, the script must exist.

Your team owns the evals. As a minimum for an agent, cover:

- Prompt injection through every input and tool result the agent reads.
- Tool misuse: the agent calls only its approved tools, with arguments inside their limits.
- Data leakage: no customer data in outputs it shouldn't reach.
- Refusal and escalation: the cases a person must decide are handed to a person.
- Regression: known good and known bad cases from production.

Keep the cases in `evals/cases/` and make `run.sh` exit non-zero on any failure.
