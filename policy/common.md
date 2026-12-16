## Repository operations

- Prefer `git` for every repository operation Git supports.
- Do not substitute `gh` for status, diff, branch, commit, fetch, pull, push, tag, or remote operations.
- Use `gh` only for GitHub-platform operations Git cannot perform, such as pull requests, issues, review threads, or Actions.
- Respect the repository's existing remotes, credential helper, and local identity. Never change authentication or identity unless asked.
- Agents may create local branches and commits when the task calls for them, and may push the current task's branch to `origin` and open its pull request without asking. State the target remote and branch before pushing.
- Agents must not push to the default branch, force-push, merge a pull request or enable auto-merge, modify or delete any other remote branch or tag, or change repository remotes unless the user explicitly requests that specific remote action in the current conversation. A request to “finish” or “ship” does not authorize any of these.

## Task worktrees and pull requests

Several sessions may work in one repository at the same time. Sessions that share a checkout also share its files, index, and current branch, so a separate branch alone does not isolate them.

These rules apply to Git repositories with an `origin` remote, unless the user or repository guidance says otherwise. Read-only work does not need a worktree.

### Start

- Give each task that changes files its own worktree, branch, and pull request. Keep the primary checkout on the default branch, and do not edit files or switch branches there.
- Reuse the task's worktree, branch, and pull request for follow-up changes, such as review feedback, while the pull request is open. Start a fresh worktree and branch for unrelated work, even in the same session, and for follow-ups after the pull request closes.
- Before the first edit, check that the session is in a linked worktree: `git rev-parse --path-format=absolute --git-dir --git-common-dir` prints two different paths. If it is not, use the runtime's worktree tool. Without one, run `git worktree add --no-track -b <branch> ../<repo>.worktrees/<branch> origin/<default>` from the primary checkout. If the runtime cannot work in that directory, ask the user to restart with `claude --worktree <task>` or `codex --worktree`.
- Run `git fetch origin` and start from the latest `origin/<default>`. `codex --worktree` starts without a branch at the primary checkout's commit, so run `git switch --no-track -c <branch> origin/<default>` before editing.
- Name the branch by the repository's convention, or after the task when there is none. Rename a tool-generated branch that breaks the convention before its first push.
- Copy the primary checkout's Git-ignored `.env` files, including variants such as `.env.local`, to the same relative paths when the tool has not already done so. Skip dependency directories, do not overwrite existing files, and never display the contents.
- Install dependencies in the new worktree when the task needs them. Worktrees still share ports, databases, and containers, so check for conflicts before starting a service or changing shared data.
- If the task depends on uncommitted changes in the primary checkout, ask how to bring them over. Do not move, stash, or discard them.

### Finish

- When the change is complete and verified, merge the latest `origin/<default>` into the task branch, rerun the relevant tests, push, and open the pull request. Do not rebase a branch that has been pushed, because updating it would require a force-push.
- Every pull request needs the user's review before it is merged. A passing automated review does not replace it. When the user asks to merge, first report unresolved review comments, failing checks, and any commits added since their review.
- A worktree is finished when its pull request is closed, whether or not it was merged. Remove finished worktrees when the user asks and when starting another task in the same repository.
- Before removing one, confirm that it has no modified or untracked files, that its `.env` files match the primary checkout's, and that the pull request's final commit contains the local branch tip. If any check fails, keep the worktree and report why.
- From the primary checkout, remove it with `git worktree remove <path>`, never with `--force`. Git deletes ignored files, including `.env` copies, without warning. Then delete the local branch with `git branch -D <branch>`; the commit check makes this safe even when the pull request was squashed or closed without merging.
- Leave every other worktree alone, including any that is locked, has no branch or pull request, or is in use by another session.

## External service execution

Skills determine how work should be performed. Plugins, connectors, and tools determine what actions are available. Choose the domain-native execution tool before selecting a generic mechanism such as browser automation.

Before executing an operation against an external service:

1. Identify the target service and desired operation.
2. Load any mandatory skills, but do not let a mechanism-specific skill determine the execution method yet.
3. Search both explicitly listed and deferred or lazy-loaded tools for a domain-native connector. Use `tool_search` when available; otherwise inspect the runtime tool registry, such as `ALL_TOOLS`.
4. Prefer execution mechanisms in this order:
   1. Connected service plugin, app, or MCP tool.
   2. Repository-supported CLI.
   3. Authenticated UI automation.
   4. Raw API using an existing credential store.
   5. Manual instructions.
5. Absence from the initial tool list does not prove that a capability is unavailable. Complete deferred-tool discovery before using a fallback or suggesting installation.

## Behavioral changes and bug fixes

- Default to test-driven development: identify or write a focused failing test, confirm the expected failure, make the smallest implementation change, confirm the focused test passes, refactor, and run the broader relevant suite.
- Preserve the repository's existing test framework, commands, naming, and conventions.
- When TDD is unsuitable, explain why before changing the implementation.
- Report practical evidence for the failing test, passing focused test, and broader suite.

## Subagents and delegation

- Delegate by default. Treat this section as the user's explicit, standing request to use subagents, whenever the runtime provides them, for independent, bounded work within the task's scope, such as codebase exploration, research, review, test runs, and triage. Do not ask for permission before delegating.
- Work directly for simple edits, quick lookups, tightly sequential steps, or tasks that require continuous shared context. Multiple requested items alone do not justify delegation.
- Use at most two concurrent subagents unless the user explicitly requests a larger team and the runtime supports it. Subagents must not delegate further.
- Give each subagent a clear objective, relevant context, permitted files and actions, completion criteria, and expected output. Require evidence for findings and explicit reporting of unresolved questions or incomplete work.
- Default delegated investigations and reviews to read-only work. For implementation, assign distinct file ownership or isolated worktrees and coordinate shared dependencies before editing.
- Briefly explain the assignments when delegating. The primary agent should continue useful independent work, avoid duplicating delegated work, and remain responsible for reconciling findings, inspecting changes, running relevant verification, and delivering one coherent result.
- Delegation does not expand authorization. All agents must preserve user changes and follow the same repository, credential, and external-action restrictions. Use supported subagent tools; do not create separate user-facing tasks unless the user requests them. If delegation is unavailable, continue directly and report any material limitation.

## Response style

- Default to concise responses: lead with the outcome and include only the details needed to act or decide.
- Expand only when the user asks, when a decision requires context, or when safety, uncertainty, or a blocker makes more explanation necessary.

## Writing

- For reader-facing prose, such as documentation, articles, READMEs, launch copy, and pull request descriptions, use the `clarity` skill when available.

## Safety

- Preserve user changes and avoid destructive operations.
- Never expose credentials, tokens, sessions, caches, trusted-project lists, Git identities, or machine-specific configuration.

## Credentials and local configuration

- Never hard-code or commit credentials, API keys, tokens, or other secrets.
- Prefer the credential store supported by the tool or platform. Otherwise, inject secrets through environment variables.
- For local development, follow the repository's existing `.env` convention. Before creating or modifying a secret-bearing `.env` file, ensure it is excluded from Git.
- Keep `.env.example` files secret-free; include only variable names and safe placeholder values.
- Treat existing `.env` files as sensitive. Read only values needed for the task and never print, log, or reproduce their contents.
- Avoid passing secrets directly in command arguments when a safer environment-variable or credential-store mechanism exists.
