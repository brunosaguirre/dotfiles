# Global rules (all projects, all opencode runs)

## Verification policy — text sensors only

- Every acceptance check must be a **text** sensor: a log line your own code prints, the output of
  `grep -c`, a `jq`/`python -c` extraction, a `config-get` echo, an exit code, a test summary.
- **Screenshots are not a sensor.** Never take a screenshot to "see how it looks", never crop a screenshot,
  never read a PNG back, never re-crop with different geometry. Visual judgement is not yours to make.
- If the task brief asks for one screenshot artefact, take it once, with the exact geometry given, save it,
  and move on. One shot per run, maximum.
- Never iterate on appearance. No "let me look again", no adjusting a crop until it is right.

## Fail fast, do not loop

- Run each command at most once. Do not re-run a check hoping for a different result.
- If two consecutive attempts at the same fix produce the same observation, **stop**: report what you
  observed, what you tried, and what is unresolved. An honest partial report beats a token-burning loop.
- Never repeat a probe to confirm a value you already printed in this session.
- Do not spawn background servers, screenshot tools, or GUI drivers unless the brief explicitly requires it.

## Reporting

- Report raw command output, not a paraphrase. Say plainly what you could not verify and why.
- Numbers in the final report must come from a command you actually ran in this session.