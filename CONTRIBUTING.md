# Contributing to sgrep

Thank you for helping. Snello's [contributing guide](https://github.com/snello-lang/snello/blob/main/CONTRIBUTING.md) and [code of conduct](https://github.com/snello-lang/snello/blob/main/CODE_OF_CONDUCT.md) hold here; this page says what is particular to sgrep.

## Before you start

Open an issue, or comment on one, before starting work that is more than a small fix, so that the change is agreed before it is written. sgrep's design is [docs/design.md](docs/design.md): a change that departs from it changes the document in the same pull request, and says why. How a pattern is searched for is [`x/regexp`](https://github.com/snello-lang/x)'s, and a change to it goes there.

## Setting up

sgrep needs Snello, at least the version [snello.mod](snello.mod) names, and `clang`, which `snello doctor` checks. [Install Snello](https://github.com/snello-lang/snello#install) as its own page says, then:

```sh
git clone https://github.com/snello-lang/sgrep
cd sgrep
make test
```

The Makefile's targets:

```
make build    # the program, ./sgrep
make test     # snello test
make check    # snello check, and snello fmt's layout over every file
make fmt      # lay out every Snello file with snello fmt
```

`SNELLO` names the compiler when it is not `snello` on the path: `make test SNELLO=../snello/bin/snello`.

## What a change needs

- **Tests.** Every `.snello` file has its tests in a `_test.snello` file beside it; a fix comes with the test that failed without it.
- **The documents.** An option or a rule that changes is changed in [docs/usage.md](docs/usage.md) too.
- **Never a panic**, whatever the files, the pattern or the command line hold: a value that may be missing is an option, an operation that may fail returns a `Result`.
- **No recursion** on a path a task runs, since it would give every task a large stack.
- **Measured.** A change made for speed shows its numbers against `main` on the same machine, named with its system and compilers, on a tree and on one large file, and [the measurements](docs/design.md#measurements) are updated when a row changes.
- **The style** is Snello's: [chapter 27 of the book](https://snello-lang.org/book/27-writing-snello/). Constants at the top of a file, each struct followed by its methods, names in full words, and `make fmt` before every commit. Every `.snello` file starts with the license header.

## Releases

A release is a tag that a maintainer pushes. First, in a pull request, the version in `main.snello` is raised and `CHANGELOG.md` gets its section, `## vX.Y.Z`. Once it is merged, the tag `vX.Y.Z` on `main` starts the [release workflow](.github/workflows/release.yml), which builds sgrep on each platform with `release/build.sh`, checks each with `release/smoke.sh`, writes the notes with `release/notes.sh`, publishes, and installs what it published with the two install scripts. A version with a hyphen, `0.1.0-rc.0`, is published as a pre-release. Started by hand from the Actions tab, it does all of that, shows the notes in the run's summary, and publishes nothing.

## Commits and pull requests

A commit message and a pull request's title are [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `type(scope)!: subject`, the type one of `feat`, `fix`, `docs`, `test`, `ci`, `chore`, `refactor`, `perf` or `revert`, the subject in lower case without a period, and a body after a blank line that says what changed and why. CI checks both.

You are the author of what you submit and answer for every line of it in review. Do not credit an AI tool, model or bot as an author anywhere: no `Co-Authored-By` trailer, no "Generated with" footer.

Contributors working with AI tools also follow [AGENTS.md](AGENTS.md).
