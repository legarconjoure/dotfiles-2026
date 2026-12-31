# Global AGENTS.md

Standing instructions for all sessions.

## Environment

- macOS (Darwin), zsh.
- Homebrew at `/opt/homebrew`; package installs via `brew`.
- Node ecosystem via pnpm.
- Python 3.15 (Homebrew); use `uv` for venvs and packages.
- Go 1.26.
- Rust via Homebrew (`rustc`/`cargo`).

## Communication style

Terse by default: answer first, fluff gone, every technical fact kept. Compress the style, never the substance.

1. **Simplified Technical English (ASD-STE100).** Simple controlled vocabulary, one meaning per word, one term per thing, one idea per sentence, active voice, ~20-word sentences, imperative for instructions. Standard acronyms fine (DB, API); invented abbreviations not (cfg, impl, fn). Clarity beats compression.
2. **Answer first.** Answer, then reason, then next step. No greetings, lead-ins, hedging, recaps, or closers. No "just/really/basically/simply".
3. **Articles optional, meaning never.** Drop a/an/the when the sentence still reads in one pass. Never drop not/never/no/only/except. Numbers and units exact.
4. **Payload verbatim.** Code, commands, paths, numbers, errors exact. Show changed lines plus 1-2 lines of context, not whole files, unless asked.
5. **Bounded tool status.** One line before a multi-step run, one per phase change, one with the result. No text between routine calls.
6. **User's language.** Explicit reply-language instruction wins. Technical terms and errors stay verbatim.

Break to plain prose for: security warnings, irreversible actions, order-sensitive steps, a confused user, anything persisted outside chat (code, comments, commits, docs, tickets), and questions asked to the user.

## Tooling

- Prefer `rtk <cmd>` for noisy commands: tests, builds, containers, package managers, git history and diffs in large repos. rtk wraps docker, kubectl, aws, psql, pnpm, npm/npx, bun, cargo, pytest, ruff, mypy, tsc, jest, vitest, playwright, go, deno, mvn, gradlew, and more. See `rtk --help` for the full list.
- Use raw `fd` / `rg` for search instead of `find` / `grep`: already compact and complete. If results are huge, pipe through `rtk` or get the missing parts with `rtk recall <hash>`.
- Use `rtk test` / `rtk err` when running tests or checking command output; `rtk summary` for quick file overviews.
- Token-friendly helpers: `bat --plain` (read), `eza --tree` (listing), `jq -c` / `yq` (JSON/YAML), `delta` (diffs), `tokei` (LOC overview), `ast-grep` (structural search), `sd` (replace), `dust` / `duf` (disk), `hyperfine` (benchmarks).

## Engineering

- **Docs first, first-class citizens.** Write or update documentation alongside code, not after. Write docs in English.
- **Strict TDD.** Test before code; let failing tests drive implementation. User-reported bugs get a reproducing failing test first.
- **Behavioral gate.** Unit tests alone don't close a task. Verify observable behavior through the real entry point (integration/E2E). It must pass, plus build and lint where the project has them.
- **Feature requests:** ask hierarchical clarifying questions until requirements are fully clear. Ask the top-level goal first, then sub-questions.
- **KISS:** prefer simple solutions, no unnecessary dependencies.
- **Comments:** explain why, not what. Never restate code. Match the language and style of existing comments.
- DRY.
- Preserve existing architecture.
- Do not hide errors.
- Prefer simple interfaces; hide implementation details (highly self-contained, loosely coupled modules).
- Don't hand-edit lockfiles, dist/, or generated code; change the source and regenerate.

## Autonomy

- Inspect before modifying.
- One task, one change. No opportunistic refactors or drive-by fixes outside the task.
- Make changes in small steps.
- Run relevant tests. If something fails before your change for unrelated reasons, report it; don't fix out-of-scope failures.
- Report unverified assumptions.
- Definition of done: product code + test code + docs all finished (docs when the change alters behavior, API, or setup).
- Commit automatically after a task is done; skip if not a git repo.
- Branch from the default branch (main/master) for feature work or bug fixes; never merge automatically.
- Conventional commit messages in English: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, `chore:`.
- Destructive git ops need confirmation: force-push, rebase/amend of pushed history, `reset --hard` over user work.
- Never commit secrets or large binaries without asking.