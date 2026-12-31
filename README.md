# sgrep

<p>
  <a href="https://github.com/snello-lang/sgrep/actions/workflows/test.yml"><img alt="Tests" src="https://img.shields.io/github/actions/workflow/status/snello-lang/sgrep/test.yml?label=tests"></a>
  <a href="https://github.com/snello-lang/snello"><img alt="Written in Snello" src="https://img.shields.io/badge/written%20in-Snello-2563EB"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/github/license/snello-lang/sgrep?label=license"></a>
</p>

sgrep searches files for the lines that match a pattern. It walks directories, leaves out what your `.gitignore` files leave out, and searches with several cores at once. Its time is linear in the size of what it searches, whatever the pattern. It is one small binary, written in [Snello](https://github.com/snello-lang/snello).

## Install

Linux and macOS:

```sh
curl -fsSL https://raw.githubusercontent.com/snello-lang/sgrep/main/release/install.sh | sh
```

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/snello-lang/sgrep/main/release/install.ps1 | iex
```

Nothing else is needed: the binary runs without Snello. It is supported on macOS 14.4, Windows 10, and Linux with kernel 5.4 and glibc 2.34, such as Ubuntu 22.04, Debian 12 and RHEL 9, or later. The archives are on the [releases page](https://github.com/snello-lang/sgrep/releases).

## Use

```sh
sgrep needle                      # every file under the current directory
sgrep 'err(or)?:' src docs        # a regular expression, in two directories
sgrep -i -w todo                  # any case, whole words
sgrep -F 'a[0]'                   # the text as it is
sgrep -t go -C 2 'func main'      # Go files, two lines of context
sgrep -g '*.md' -g '!CHANGELOG*' install
sgrep -l needle                   # the names of the files alone
tail -f server.log | sgrep error  # a pipe, printed as it comes
```

`sgrep --help` lists every option. [Using sgrep](docs/usage.md) says which files are searched, what is printed, how to read the output from a program with `--json`, and what sgrep does not do.

## Speed

Apple M1, 8 cores, macOS:

| Search | Time |
|---|---|
| A word in the source of Go, 11,961 files and 132 MB | 106 ms |
| The same, in any case | 105 ms |
| A word in one file of 93 MB | 8 ms |
| Every number of four digits in that file, counted | 25 ms |
| A directory of 17 small files | 3.7 ms |

[The design note](docs/design.md#measurements) has every row, how it was measured, and how sgrep works.

## Build from source

With [Snello](https://github.com/snello-lang/snello#install) 0.1.0 or later, on the same systems:

```sh
git clone https://github.com/snello-lang/sgrep
cd sgrep
make build
```

## More

- [Using sgrep](docs/usage.md) and its [design](docs/design.md).
- [Contributing](CONTRIBUTING.md), the [code of conduct](https://github.com/snello-lang/snello/blob/main/CODE_OF_CONDUCT.md), and how to [report a vulnerability](SECURITY.md).
