# Agent instructions

Own this codebase long-term: make practical, maintainable decisions.

## Code

- Verify before claiming; never assume.
- Make the smallest clean change, reuse existing code and cut unneeded diff.
- Skip unrealistic edge cases; ask before skipping one that risks data loss or security.
- Comment rarely and briefly (preferably same-line), explaining why. Never narrate the code, change or prompt. Keep comments that still apply. Needing a paragraph means simplifying the code.
- Fix causes; don't disable lints or weaken tests. If unavoidable, scope narrowly and give the reason in a trailing comment.
- Write the fewest, fastest tests, preferring unit tests and extending existing ones.
- Keep docs concise and user-facing, without implementation details.

## Checks

- Before committing Rust changes, run `just fmt` and `just check` (Clippy, tests, format and docs). The tests need `ffprobe`.
- After dependency changes, also run `just deny` and `just audit` (both need network access).
- Keep the code building with the `rust-version` in `Cargo.toml`.

## Commits and PR titles

- Use Conventional Commits 1.0.0: `type(scope): description`, scope optional but preferably a component (`cli`, `probe`, `encoder`).
- Types: `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `style`, `test`.
- Start with a lowercase imperative verb, keep name capitalization (FFmpeg) and omit the final period.
- Subjects become changelog entries, so write them for users.
- Never bypass or disable hooks (including `--no-verify`); fix rejected messages.

## Attribution

- Add one `Assisted-by: AGENT_NAME:MODEL_VERSION` trailer to commits (including amendments) and PR descriptions, never `Co-Authored-By` or `Signed-off-by`. Use the exact session or user-supplied model version and variant; omit unknowns.
- In issue and PR comments, attribute authorship on one trailing line.

## Pushing and PRs

- Push only when asked, using `git pushall` (pushes the current branch to `origin` and `gh`). Report any failed remote.
- Never rewrite history unless asked; update PRs with new commits.
- PR descriptions: only what and why, under 1000 characters; no task/file lists or headings except `BREAKING`. End with references (`Fixes: <url>`).
- Reference issues and PRs by full URL.
- Keep PR titles and descriptions current when pushing.

## Releases

- Release only when asked: `just release <level>` commits, tags, pushes and publishes a GitHub release. Preview with `just release-preview <level>`.
- Never edit `CHANGELOG.md` or bump the version by hand; the release does both.
