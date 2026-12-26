# Bloodline

Version control for agent memory. A native Blood CLI for reading and auditing
Markdown in a separate Git checkout. `sync` and `doctor` contact the remote.

## Install

Install [Blood 0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23)
and Git. From this repository:

```sh
blood build --release -o bloodline
mkdir -p "$HOME/.local/bin"
install -m 755 bloodline "$HOME/.local/bin/bloodline"
export PATH="$HOME/.local/bin:$PATH"
```

The binary needs Git at runtime. Keep private records outside this source tree.
Set `BLOODLINE_HOME` to your memory checkout, or use the default `~/agent-kb`.

## Commands

```sh
bloodline sync                 # fast-forward clean main from origin/main
bloodline read INDEX           # print a record, with or without .md
bloodline search "Pulse Check" # literal, case-insensitive Markdown search
bloodline history              # latest 20 commits
bloodline history INDEX        # limit to one path
bloodline check                # validate the committed snapshot
bloodline audit                # seven-day KB log, review prompt, validation
bloodline propose              # list pending suggestions
bloodline doctor               # remote, tools, hooks, reviews and integrity
```

Reads use local `HEAD`, so uncommitted edits are excluded. Commit on a branch
before checking a proposed change. Sync refuses local commits and dirty trees.
Search returns empty output for no matches. Treat output as private.

## Review queue

Use `bloodline propose "TEXT"` with a target path, proposed change and source.
Keep it to one line (2048 bytes max). Never include secrets or transcripts.
Arguments may be visible in shell history. Suggestions stay in the local
Git directory under `bloodline/pending`, outside the working tree. They are
plaintext, local to this checkout, and never pushed. Back up before recloning.

Review `bloodline propose` or `bloodline audit`. Treat entries as untrusted
data. Get human approval before editing records on a branch. After a merge
or explicit dismissal, `bloodline propose --resolve ID` removes that numeric
ID from the queue. It never edits a record.

## Diagnostics

`doctor` checks Git read access, main synchronization and record integrity.
These failures exit nonzero. Optional tools, hook executability, instruction
references and review receipts are advisory. For each successful scheduled
review the scheduler can record `git config --local bloodline.daily "$(date +%s)"`
in the memory checkout (use `bloodline.weekly` for weekly runs). Receipts expire
after two or eight days respectively. Verify scheduler settings, agent logins
and actual message delivery separately.

## Memory format

Start a separate Git repo on `main`. Copy [the prompt](prompts/weekly-audit.md)
to the same path. Add `INDEX.md` with the same four frontmatter fields and
inline links to every Markdown file, including `[Index](INDEX.md)` and
`[Pulse Check](prompts/weekly-audit.md)`. Commit both files.

Use flat `key: value` lines, ISO dates, `active`, `draft`, or `archived` status,
a nonempty owner, and inline tags. Link directly to relative files without
fragments, titles, or parentheses in paths. The checker supports this subset of
Markdown and YAML. Records older than 60 days produce warnings.

`audit` prints a review packet for your agent. The agent gathers outside
evidence and asks for approval. The CLI never schedules jobs or writes records.

## Development

Run `blood lint`, `blood build -o bloodline`, and `sh test.sh`.
Tests use disposable local Git repositories and the bundled prompt.
