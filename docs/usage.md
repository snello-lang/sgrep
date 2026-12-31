# Using sgrep

`sgrep [OPTIONS] PATTERN [PATH...]` prints the lines of files that match a pattern. `sgrep --help` lists every option; this page says what they do together.

- [Patterns](#patterns)
- [Which files are searched](#which-files-are-searched)
- [What is printed](#what-is-printed)
- [Output for a program](#output-for-a-program)
- [Exit status](#exit-status)
- [What sgrep does not do](#what-sgrep-does-not-do)

## Patterns

A pattern is a regular expression in [RE2's syntax](https://github.com/google/re2/wiki/Syntax), matched against each line by itself: `^` and `\A` are the line's start, `$` and `\z` its end, and nothing matches a line break. `-F` takes the pattern as text instead.

`-e` gives a pattern and may be repeated; `-f` reads patterns from a file, one a line. A line is found when any of them matches, and every operand is then a path.

| Option | Effect |
|---|---|
| `-i` | a letter matches its other case |
| `-S` | the same, unless the pattern holds a letter in upper case |
| `-w` | a match may not be part of a longer word |
| `-x` | a match must be the whole line |
| `-v` | the lines that do not match are found |

## Which files are searched

With no path, sgrep searches what is piped to it, or the current directory when nothing is. A file named on the command line is always searched. In a directory, sgrep leaves out:

- **what ignore files say**: `.gitignore`, `.git/info/exclude` and your own git ignore file, in a git repository and by git's rules; and `.ignore`, in the same form, anywhere. A `.ignore` file wins over git's files, and a file deeper in the tree over one above it. The directories above the one searched count too.
- **hidden files and directories**, whose name starts with a dot, unless a rule keeps them. `-t` finds hidden files of its type too.
- **binary files**, which hold a zero byte in their first 64 KB. One named on the command line is searched, and sgrep says only that it matches. A pipe is looked at as it comes: when a zero byte follows lines already printed, sgrep says so in place of the rest.
- **symbolic links**, unless `-L` is given.

| Option | Effect |
|---|---|
| `-g GLOB` | search only files that match, whatever ignore files say; after a `!`, leave out what matches. The last that matches decides |
| `-t TYPE`, `-T TYPE` | search only, or not, the files of a type; `--type-list` prints the types |
| `-d N` | go down at most N directories |
| `--hidden`, `--no-ignore`, `--binary` | search what is otherwise left out |
| `-u`, `-uu`, `-uuu` | the same three: ignored files, then hidden ones too, then binary ones too |
| `-a` | search binary files as text |
| `--files` | print the files that would be searched |

A glob is written as in `.gitignore`: `*` and `?` stop at a `/`, `**` does not, `[a-z]` and `[[:digit:]]` are one byte of a set, and one with a `/` in it is matched from the current directory on. `-g` also takes choices in braces, `*.{c,h}`.

A text in UTF-16 that starts with its mark is read as UTF-8, and UTF-8's own mark is left out.

## What is printed

Each line found, after its file's name when a directory or several files are searched. On a terminal the name stands above the file's lines, the lines have their numbers, and matches are in color; `--no-heading`, `--no-line-number` and `--color never` turn that off, and `--heading`, `-n` and `--color always` turn it on elsewhere.

Files are printed as they are searched, in no fixed order, and the lines of one are never among those of another. `--sort path` prints them in order, searching one at a time. `-j N` sets how many are searched at once, up to 256; 0 is the default.

| Option | Prints |
|---|---|
| `-A N`, `-B N`, `-C N` | N lines after, before, or around each line found, `--` between groups |
| `-o` | each match alone; an empty match is not printed |
| `--column` | the column of the first match, from 1, in bytes |
| `-c`, `--count-matches` | how many lines, or matches, each file has, when it has any; with `-v` both count lines |
| `-l`, `--files-without-match` | the names of the files with, or without, a match |
| `-m N` | at most N lines of each file |
| `-q` | nothing, and sgrep ends at the first match; with more than one task, though a pipe it also reads is still open |
| `-0` | a zero byte after each name, for `xargs -0` |

## Output for a program

`--json` prints one JSON object a line. Each file with a match has a `begin`, a `match` for each line found, a `context` for each line around one, and an `end`:

```json
{"type":"begin","data":{"path":{"text":"a.txt"}}}
{"type":"match","data":{"path":{"text":"a.txt"},"lines":{"text":"a needle\n"},"line_number":2,"absolute_offset":4,"submatches":[{"match":{"text":"needle"},"start":2,"end":8}]}}
{"type":"end","data":{"path":{"text":"a.txt"},"matched_lines":1,"matches":1}}
```

| Field | Meaning |
|---|---|
| `path`, `lines`, `match` | `{"text": ...}`, or `{"bytes": ...}` in base64 when the bytes are not UTF-8 |
| `line_number` | from 1 |
| `absolute_offset` | the byte of the file the line starts at, from 0 |
| `start`, `end` | the match's bytes in the line, from 0, the end excluded |

## Exit status

| Status | Meaning |
|---|---|
| 0 | something was found |
| 1 | nothing was found |
| 2 | something could not be searched, or the command line is wrong; with `-q`, a match still gives 0 |

## What sgrep does not do

- **Backreferences and lookaround**, which cannot be matched in linear time.
- **Matches over several lines.**
- **Words beyond ASCII**: for `-w`, `\w` and `\b` a word is ASCII letters, digits and `_`. `\p{L}` matches a letter of any script.
- **Replacing text**, and searching inside compressed files.
- **Leaving out its own output.** When the output goes to a file in the directory searched, that file is searched too: leave it out with `-g '!NAME'`.
