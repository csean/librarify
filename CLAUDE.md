- Run the full checks with `bin/ci`, or only the tests with `bin/rails test`.
- Treat `EditionMatcher` as a placeholder; its rules live as skipped tests in `test/models/edition_matcher_test.rb`.
- Do not write matching logic in `EditionMatcher` for the person; they write it by hand against the tests.
- Keep asking the person which edition to use rather than auto-selecting one.
- Treat `db/schema.rb` as generated; change the schema through migrations, not by hand-editing it.

## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues (csean/librarify), using the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` plus `docs/adr/` at the repo root. See `docs/agents/domain.md`.
