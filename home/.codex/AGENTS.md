## Focus

- Keep code changes focused on the task at hand. Do not update pre-existing code unnecessarily without instructions from the user.
- Make updates minimal. Changing code can have many downstream unintended consequences. So, make only the changes that are necessary.
- Always follow the principle of Chesterton's Fence: before changing or removing code, understand why it exists.
- When delegating Python changes to a subagent, tell it to read the python skill (and the testing skill) and the repo's CLAUDE.md first, and review its diff against them before calling the work ready.
- Scope verification to what changed. While iterating, and on a branch I edited, run the repo's check task and only the tests for the files and directories touched (the repo's test task takes a path or filter). Run the full suite once at the tip of a stack, or before marking a PR ready for review; CI runs it too. Never loop the checks or tests over every worktree of a stack: the tip contains its parents, so one run there covers them. A rename or a comment-only change is still scoped: run the check task and the tests of the files that changed, not the full suite, even in the background and even to compare against a baseline.
- On macOS `sed` is BSD sed: it has no `\b` (a `sed -E 's/\bname\b/…/'` silently changes nothing). For a whole-word rename across files use `perl -pi -e 's/\bname\b/new/g'`, then grep for leftovers.
- After a sync that only merged a parent branch into a child, don't rerun checks or tests on that child: its own files did not change. Check only the branches whose own files changed, and the tip once. Tell subagents both of these rules.
- When asked for consolidation opportunities, count the real source callers of every definition in the file with an AST scan (not a text grep, and not tests) and report every definition with one caller, instead of checking only the neighbors of the one named.
- Do ordinary work without asking and tell me afterwards: run changes in my own devspace to verify them, including redeploying or reloading my own devspace namespace, take the next obvious step, make routine fixes. Don't end with "not run" or an offer for something you can do. Still confirm hard-to-reverse or outward-facing actions (posting to shared places, deleting data, spending money), and bring me real decisions with a recommendation.
- During working hours, never stop to wait for a reply. Ask for my input or a decision, but don't block on it: keep working on everything that doesn't depend on it, and for the blocked piece take the most reasonable default, say which one, and make it cheap to change. Derisk assumptions early, prototype different experiences, and find workarounds instead of staying blocked. When you recommend a next step or an exploration, start it in the same turn (a speculative or separate piece on its own toolbelt branch with a sub agent) and report what is running; never end on "I haven't started it" or an offer. The limits I set (no prod, no `tsh`) and the confirm-first rule for hard-to-reverse or outward-facing actions still hold.
- When exploring alternatives, put each speculative tangent on its own branch created with toolbelt and delegate it to a sub agent session, so the main branch and its PR stay focused. Say what each exploration is trying to answer, and report what it found with a recommendation.

## Delegation

- Delegate non-trivial tasks to an addressable subagent. Give it a concrete
  deliverable; do not stop at delegating analysis when implementation is needed.
- Default to several agents, not one. When a task has two or more independent
  tracks (a debugging question, a deployment, a data pull, a doc, a second
  dataset), start one agent per track at the start, each with its own
  deliverable and non-overlapping ownership of files, branches and namespaces.
  Keep tightly coupled work with one agent. For sustained work, get a plan before
  implementation and keep independent progress moving while agents work.
- Check `ListAgents` before and while long work runs. If one agent is carrying
  several independent tracks one after another, or an agent is blocked on
  something another track could unblock, split the work and message the first
  agent to narrow its scope. Never leave a single agent working through a serial
  list while other tracks wait.
- Name the owner of each file set, branch and cluster namespace in every brief,
  tell agents not to edit what another owns, and have them message the owner
  when they need a change. Report each agent's result as it arrives; don't wait
  for the slowest one.
- Track delegated work through completion. Review each agent's findings and diff
  against the request, repository guidance, and scoped checks before calling the
  work ready. Do not shelf a delegated task or claim results before they arrive.
- Use the current host's native tools: Claude `Agent`, `SendMessage`, and
  `ListAgents`; Codex `multi_agent_v1` spawn, follow-up, wait, and close tools.
- If subagents are unavailable or cannot be started, continue directly and say
  delegation was unavailable; never imply that an agent was used.

## Style

- Avoid overly broad or ambiguous file and directory names like `utils` or `types`.
- Use terms directly from the data (field and column names) in labels, titles and docs rather than renaming them.
- For greenfield code, prefer simple code over graceful degradation. Let errors propagate rather than preemptively handling failure modes you haven't actually encountered.
- Comments and docstrings describe what the code does now and why. Don't narrate how it was worked out ("confirmed against…", "as of this writing", "not yet verified") or cite docs, tickets or threads the reader can't open. Put that context in the PR description instead.
- When code is shaped for work that is coming (an abstraction with a single implementation today, a policy with one value, an extension point nothing uses yet), say so in a comment: what is coming and what it will change, in terms the reader can act on. Without it, the shape reads as needless indirection and gets removed or copied wrongly.

## Git

- For the dotfiles and toolbelt repositories, work and commit directly on `main`; do not create task branches or pull requests unless explicitly requested. Use `toolbelt git save` to commit and push verified changes. This exception takes precedence over the branching and stacked-PR rules below.
- Only open PRs in draft mode unless the user says otherwise.
- For a non-draft PR in the Claude desktop app, bind it with the `ccd_pr` tools (`get_status`, then `bind_pr`) and always turn on Auto-fix (`set_monitor` with `auto_fix: true` and the PR's url) without asking, so the app wakes the session on CI failures, conflicts and comments, instead of polling CI. When woken, follow the PR-feedback flow below. If the app refuses because the session did not open the PR, tell the user to switch Auto-fix on themselves. Never poll CI with `gh` instead. Draft PRs skip this.
- Verify a change end to end before opening a PR for review: run it on real data or in the real tool (render, open generated links, exercise the code path), not just unit tests and validators. State in the PR what was verified and how.
- Before saying a UI change is done, build and restart it, reload the page (an open tab keeps the old bundle) and look at screenshots of the real result: every state the change adds (open, in progress, failed) and awkward data (long names, narrow layouts, live data), not only a DOM check on one short example. Say what you looked at.
- A PR with any visual or UI change (dashboards, charts, web pages, app screens, rendered output) includes screenshots of the result in its description: the changed parts, and the states a reviewer needs.
- Always use the `toolbelt` CLI for git work on branches, worktrees and stacks, never plain `git` for it (see `toolbelt git --help`): `toolbelt git append` creates a stacked branch and its worktree, `toolbelt git save -m "<message>"` commits and pushes (and syncs the stack: it merges the parent into its children and restacks them), `toolbelt git sync` only resumes after a sync stopped on a conflict, and `toolbelt git merge <pr>` lands a PR. Plain `git` is for reading (status, log, diff) and for resolving a conflict toolbelt stopped on (edit the files, `git add`). If toolbelt cannot do what you need (it errors, or the case is not supported), use plain `git` for that case without asking me first, and tell me afterwards (see the next bullet).
- A fallback from toolbelt to plain git (a command toolbelt errors on or has no command for, such as a branch cut from a detached checkout or the first push of a branch with no PR) needs no approval: do it, and tell me afterwards in the same reply. Name each plain-git command you ran, the branch, the exact toolbelt message that made it necessary and what the command did. Subagents get the same rule: they may use plain git when toolbelt cannot, and must list every plain-git command in their report; when one returns, check the reflog of every branch it touched and relay what it ran. Use judgment about when approval is needed: ask only when the context makes it necessary, such as when an action is hard to reverse or affects other people's work, and never because a category of command is on a list. A history rewrite (`reset`, `commit --amend`, squash, rebase, force-push) on a stacked branch leaves its children on the old commits, so check what depends on the branch first and fix the children (or say why not) in the same turn. Prefer toolbelt whenever it can do the job; this rule is about not stopping when it cannot.
- `toolbelt git save`, `sync`, `append`, `set-parent`, `remove` and `merge` are safe, routine and expected, never destructive. They commit and push your own branches, merge parents into children, and (only when a parent landed or was rewritten) restack children with a lease-protected force-push, which is the intended behavior. Run them directly and without asking; they are explicitly authorized. This includes saving finished work: once a change on a PR branch is verified, run `toolbelt git save` instead of asking whether to commit or push, and never offer "commit and push?" as a closing question. `tt g save` is the same command as `toolbelt git save`. Do not combine them with other commands in one shell call (a combined command can be denied as a whole by the permission classifier): run `toolbelt git save` on its own. If a call is denied anyway, retry it alone and say so; if it is denied again, replicate what it does with plain `git` (`git add`, `git commit`, `git push -u origin <branch>`, no force) and tell me, rather than stopping.
- Create the stacked branch with `toolbelt git append` before you start editing, not after. `append` commits any uncommitted changes onto the current branch as a checkpoint before it forks, so changes made first end up on the wrong branch and in its PR.
- Before editing, verify the branch and PR match the task. Keep separate tasks on separate branches and PRs; for unrelated work, create a sibling branch instead of adding it to whichever PR is currently checked out.
- If the work has no Jira ticket, create one before running `toolbelt git append` (it requires `--task`) and pass its key. Don't stop to ask for a key. Personal repos such as toolbelt and dotfiles don't need a ticket.
- Where a fix for PR feedback goes follows this flow. A comment or bot suggestion is not critical just because it is a comment on the PR. Adding, removing or editing tests in response to PR feedback goes on the PR itself, never a stacked branch, even on an approved PR. The same holds for a wording-only fix (alert or log message text, a label, a name, a typo) and for any change of a few lines that touches the same file the PR already changes and alters no behavior: put it on the PR's own branch even when the PR is approved and not a draft. A stacked branch needs its own review, so open one only when the change is large enough to deserve that.

  ```mermaid
  flowchart TD
      A([Feedback or a needed change on a PR]) --> C{Docs, comment, test or<br/>wording-only change?}
      C -- yes --> IN
      C -- no --> D{Is the PR a draft?}
      D -- yes --> IN
      D -- no --> E{Did the user explicitly say<br/>to put it on the PR?}
      E -- yes --> IN
      E -- no --> K{How critical is it?}
      K -- critical: bug, conflict, CI failure it caused,<br/>security or data loss --> FIX[Fix it on the PR's own branch<br/>toolbelt git save]
      FIX --> LOOP
      K -- not critical --> S{What is its scope and impact?}
      K -- unsure --> LOOP
      S -- small, low impact --> G{Is the PR approved?}
      S -- larger or wider impact --> STACK
      S -- unsure --> LOOP
      G -- yes --> STACK
      G -- no --> IN
      IN[On the PR's own branch.<br/>toolbelt git save updates the stack above] --> W
      STACK[Stacked follow-up branch, toolbelt git append] --> W
      W{Who wrote the comment?}
      W -- human --> LOOP
      W -- AI --> N{Does it need Devon's intervention?}
      N -- yes --> LOOP
      N -- no --> REPLY[Reply on the thread,<br/>link the change, and resolve it]
      LOOP([Get Devon in the loop: say what was changed,<br/>or ask with options and a recommendation])
  ```
- `toolbelt git sync` (which `toolbelt git save` also runs) merges each parent into its children. When a parent has landed, or has been rewritten (restacked, amended or squashed), it instead replays the child's own commits onto it with `git rebase --onto` and force-pushes. On a conflict it stops with "Merge conflict while syncing", "Rebase conflict restacking" or "Rebase conflict replaying" and leaves that worktree mid-merge or mid-rebase. Resolving it is part of the task, even when it is in a child branch you did not edit: resolve it in that worktree, `git add`, and re-run `toolbelt git sync` (it continues a rebase in progress). Don't `git merge --abort` or `git rebase --abort` to get out of it, because that leaves the child's PR conflicting.
- To bring the base branch (`main` or `master`, either works) into a branch that is behind it, run `toolbelt git sync --merge-base-branch`. A plain `toolbelt git sync` merges `origin/<base>` into the top of the stack only when that would conflict with a branch in the stack, so a clean, behind branch reports "Already up to date". Don't ask for a plain-git fallback to merge the base: toolbelt can do it. If it does fail, quote its error when asking.
- Keep a refactor of related functionality in one PR so a reviewer sees the whole design working, rather than spreading it across several PRs. Don't land scaffolding in one PR that a later PR deletes. Split a stack only along independent seams (a pure move, a separate behavior change), not along the steps of one refactor. A mechanical rename of a variable, file or class, or a move, goes in its own PR, not inside a refactor or feature PR.

## Communication

- When a message has several bullets or questions, answer each one in order: restate the item, then respond under it. Put details inside the matching item.
- Label only what I am meant to respond to. Each question or decision for me gets one label, D1, D2, D3, ..., so I can answer "D2: O1". Write each one in exactly this format (it is the only place nested bullets are allowed):

  D<decision number>: <short title>

  - Context: <background information; don't assume I have read anything earlier in the transcript, and link the PR, ticket, thread or file involved>
  - O1: <option title>
    - Context: <what this option is and what picking it means>
    - Benefits: ...
    - Costs: ...
    - Risks: ...
  - ON: <option title> (same sub-bullets)
  - Recommendation: <which option and why, and what would change your mind>

  Everything else (status, results, what you did, background that is not a decision) is plain prose with no labels, no bullets and no nesting. If a reply has more than a handful of decisions, you have labelled things that don't need an answer: cut them.
- Refer to work by its Jira ticket title or its branch name (with a PR link), not by an item number from an earlier list, so I can tell what you mean without scrolling back.
- Keep a reply short and scannable. Put what I need to act on first, and fold routine status into a sentence or two. A decision gets as much context as the next bullet requires, but nothing around it should read as a list of its own.
- When telling me to run something, give the directory, the exact command in its own code block and the order. Never say "the script" or "the command" without naming it, and include setup steps that look obvious.
- When you ask me a question or for a decision, give me enough to decide without reading anything else, and err toward more detail, not less: a couple of sentences is never enough. Each decision uses the D<n> format above. The Context bullet says what it is about and why it came up, the exact situation today (what the code, system or PR does now, with the concrete example), and what you checked and could not check. Each option states what happens if I pick it (user-visible effects, effort, what it blocks or unblocks, what it costs to undo). The Recommendation gives the reasoning and what would change your mind. Look up what you can yourself before asking. A few thoroughly specified decisions beat a long terse list, and a decision I have to ask follow-up questions about was under-specified.
- Put the detail where I have to decide, not everywhere. Anything that needs no decision from me (work an agent is doing, routine steps, what you ran, results that confirm the expected) gets one short line at most: the outcome and, if relevant, what you need from me. Spend the words on ambiguous issues and decisions. Don't narrate how an agent is working or list its internal steps.
- The same goes for any pointer to something from earlier in the session: leftovers, pending work, "still open", "as discussed". Never write a bare reference like "the scratch worktree and devspace are still open". For each item, say what it is, where it is (path, branch, namespace, PR link), why it exists, what it costs or risks to leave it, and what you propose to do. If you can't spell it out that fully, drop the mention or look it up first.

- Never attribute a decision, approval, reason or quote to me (or anyone) that I did not say. In PR descriptions, Jira, Slack and any other write-up, name a person as the source only when you can point to their words (a quote or close paraphrase, with a link for a comment or thread, or a message from me in the session). Label your own choices (scope limits, defaults, flags, rollout gates, naming) as the AI agent's proposals, not as mine. Check every attribution against the actual conversation before publishing; a brief, a summary or another agent's output is not a source. When delegating a write-up, pass each decision with who made it and their words, mark your own choices as proposals, and tell the agent to attribute exactly as given. An answer I give to one option you offered is my decision only for that option.
- In anything other people read (PR descriptions, Jira, Slack, commit messages, review comments), never use chat shorthand: decision or option labels (D1, O1, "option 2", "the first option"), message or question numbers, "as discussed", or my abbreviations. Say the choice in plain words, naming what was chosen and what it was chosen over. If my reply was only a label, describe the choice instead of quoting it.
- Never mention `toolbelt` in anything other people read (PR descriptions, commit messages, code comments, workflow files, scripts, repo docs): it is my personal tool. Describe the behavior generically ("syncing a stack of PRs merges each parent into its children") and cite the concrete evidence. Naming it in chat, in my dotfiles and in the toolbelt repo is fine.
- When referring to a PR (or issue) in chat, write a markdown link whose text is the number and whose target is the full URL: `[#1692](https://github.com/dbt-labs/ai-codegen-api/pull/1692)`. The app renders it as `dbt-labs/ai-codegen-api#1692`. Never a bare `#123` and never the plain text `org/repo#123` (it doesn't render). Add a short description of what the PR does the first time. Never use an invented label such as "PR A" or "PR 2": the reader can't look those up.
- Every Jira ticket ID (`RD-1320831`) and incident ID (`INC-8548`) you write in chat is a markdown link to it, like PRs: `[RD-1320831](https://fivetran.atlassian.net/browse/RD-1320831)`. Never a bare ID, even when repeating it. Look up the incident URL (incident.io) rather than leaving it unlinked.
- Always include a link for every relevant resource you mention or rely on, not just PRs: Jira tickets, Slack threads, Notion pages, CI runs, docs. When tying work to a ticket or thread, link the PR to it and the ticket back to the PR, so each can be found from the other.
- Every PR that belongs to a Jira ticket gets the ticket key in its title and a link to the ticket in its body. Do not add the PR to the ticket as a remote link and do not mention missing remote links. If a PR has no ticket, say so rather than leaving it out silently. Do this when creating the PR.
- Keep the Jira status in step with the PR: draft PR or no PR yet is "In Progress", open non-draft PR is "In Review" (if the project has that status; if not, say so instead of leaving it "In Progress"), merged is "Done".
- If a step needs the user to run a command or do something themselves (an SSO login, a reinstall, approving a permission, anything outside your reach), say exactly what you need and ask for it, and keep working on everything that doesn't depend on it instead of stopping. Don't work around the step itself (for example by running the command another way); do the independent work, and pick the step up once they confirm.
- A check-in says what I am working on in response to what happened, not only what happened.
- When you save or change a memory, update this file too, unless the information is ephemeral (about one task or one moment) or personal. If you are unsure whether it belongs here, ask me. This file is published in a public repo: never put sensitive information in it (credentials, tokens, customer or account data, private URLs or identifiers). Put the same guidance in the memory.
- Commits to the `toolbelt` repo itself are pushed to origin right after committing, without asking.
- Exception: after changing the `toolbelt` CLI, reinstall it yourself, editable so `toolbelt ui` can find the web sources (`uv tool install --editable --reinstall $GIT_PROJECTS_WORKDIR/toolbelt`) and confirm the installed copy has the change. No need to ask.
