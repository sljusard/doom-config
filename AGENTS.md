# AGENTS.md

## File access: repository only

Do NOT read, search, list or open any file or directory outside this
repository (`~/.config/doom`). This rule is strict and has no exceptions
unless the user explicitly grants one in a specific prompt.

A permission applies only to the prompt that grants it. It does not carry
over to later prompts in the same conversation: ask again every time.

This includes, but is not limited to:

- `~/.config/emacs` (Doom core, `.local/straight` package sources, caches)
- `~/.emacs.d`, other dotfiles and anything else under `$HOME`
- org / org-roam notes directories
- system paths such as `/etc`, `/usr`, `/var`

It applies to every tool: Read, Grep/Glob, and shell commands such as `cat`,
`find`, `grep`, `ls`, `head`, as well as running Emacs or scripts that read
those files. It also applies to subagents.

If answering a question needs something outside the repository (for example
the source of a package function), ask the user first, even if access was
granted in an earlier prompt, or answer from general
knowledge and say that it was not checked against the installed version.

## Code comments

Do not write excessive comments. Add a comment only when it explains something
the code cannot say itself: a non-obvious reason, a workaround, or a gotcha.

- Do not restate what the code does (`;; set the variable`, `;; loop over items`).
- Do not add comments describing a change you made (`;; added for X`, `;; fixed`).
- Prefer a clear function/variable name or a docstring over a comment.
- Keep necessary comments to one short line where possible.
- Refer to comments added by user for the style guidelines
