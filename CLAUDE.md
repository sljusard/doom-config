# CLAUDE.md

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
