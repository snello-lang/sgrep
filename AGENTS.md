# Instructions for AI agents

This file is read by coding agents working in this repository. sgrep searches files for the lines that match a pattern: a program people run, written in Snello.

Snello's own [AGENTS.md](https://github.com/snello-lang/snello/blob/main/AGENTS.md) holds here in full: how work is done, the definition of done, the constraints that need a human to change, and **no AI authorship**: no tool, model or bot credited as an author anywhere, no `Co-Authored-By` trailer, no "Generated with" footer. Read it first. What follows is particular to sgrep.

## Read first

1. [docs/design.md](docs/design.md): how sgrep works and why. The code follows it; when they disagree, report it, and do not silently change either.
2. [docs/usage.md](docs/usage.md): what sgrep promises to someone who runs it.
3. [CONTRIBUTING.md](CONTRIBUTING.md): what a change needs.
4. [Chapter 27 of the book](https://snello-lang.org/book/27-writing-snello/): how Snello code is written.

## How work is done here

- **One slice at a time.** Land one small, runnable, tested piece, explain it, and stop so the owner can read it.
- **Snello alone.** No C and no function without a body. A capability the standard library lacks is reported to the owner, not worked around here; how a pattern is searched for is `x/regexp`'s.
- **Never a panic** on a file, a pattern or a command line, and no recursion on a path a task runs.
- **Measured** against `main` before any claim of speed, the machine named. The documents give sgrep's own numbers and compare it with no other program.
- **Do not commit or push**, and do not open an issue or a pull request, without the owner's word for that step.

## Commands

```
make build    # the program, ./sgrep
make test     # snello test
make check    # snello check, and snello fmt -l
make fmt      # snello fmt over every Snello file
```

## Layout

| Path | Contents |
|---|---|
| `main.snello`, `options.snello`, `plan.snello` | The program: its command line, and the plan every task reads |
| `pattern.snello`, `lines.snello` | The patterns compiled to one, and the lines of a text it matches |
| `search.snello`, `queue.snello`, `tasks_*.snello` | The tasks, the queue they take work from, and how many there are on each system |
| `walk.snello`, `ignore.snello`, `rules.snello`, `glob.snello`, `types.snello` | Which files are searched: the walk of a directory, the ignore files that hold in it, their rules and globs, and the types of files |
| `filesearch.snello`, `reader.snello`, `stretch.snello` | One file: how it is read, searched and, when it is large, split among tasks |
| `printer.snello`, `output.snello` | What is printed: lines, JSON events, and the output the tasks share |
| `docs/` | [design.md](docs/design.md), with the measurements, and [usage.md](docs/usage.md) |
| `release/` | `build.sh` packs sgrep for the machine it runs on, `smoke.sh` checks that a binary searches, `notes.sh` writes the release notes, and `install.sh` and `install.ps1` are the one-line installs, served from `main` |
| `.github/workflows/` | `test.yml` installs the Snello release `SNELLO_VERSION` names and runs `make check`, `make test` and `make build`; `release.yml` builds, checks and publishes sgrep for each platform on a tag; `commitlint.yml` and `pr-title-checker.yml` hold commits and titles to Conventional Commits |
