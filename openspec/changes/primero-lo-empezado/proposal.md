# First the job already begun

## Why
`pa-remendar` made the launch say which way to stand to mend the raft. With a fitting half laid on a loose raft, that spot asks for the fitting's things and offers no mend, so the line led to another job (found by a second reader, 2026-12-23).

## What changes
- While a job that is no mend lies on the raft, the launch names it in place of the way: "Pa' remendar, acaba primero: Toldo." Without that, the goal went on asking for the mend and nothing said why no mend could be begun.
- "The raft's prompt shows its state" says that the new line stands above the state, as the game draws it, and that the warning goes by 50 and not by half of the maximum, as it has since "Launch warning and refusal".

## Impact
- Specs: `inventory-hud` (two modified).
- Code: `InteractPrompt.mend_lines`; one text of `hud_text.tres`.
