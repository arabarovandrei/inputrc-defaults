# inputrc-defaults

Small Readline defaults for Bash history search. Up and Down search the current history prefix, Ctrl-R stays reverse search, and the installer keeps a backup before replacing `~/.inputrc`.

Install for the current user:

```sh
./install.sh
```

Preview changes with `./install.sh --dry-run`. Run the checks with `./tests/check.sh`.

If `~/.inputrc` is managed elsewhere, point the installer at a scratch file with `--target /tmp/inputrc`.
