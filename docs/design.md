# sgrep: design

sgrep searches files for the lines that match a pattern. This note says how it works, why, and how fast it is.

- [What it is for](#what-it-is-for)
- [How a search runs](#how-a-search-runs)
- [Which files](#which-files)
- [Reading](#reading)
- [Finding lines](#finding-lines)
- [Printing](#printing)
- [One large file](#one-large-file)
- [Memory safety](#memory-safety)
- [What it leaves out, and why](#what-it-leaves-out-and-why)
- [Tests](#tests)
- [Measurements](#measurements)

## What it is for

A person who looks for something in a source tree or a log, and a program that does so for them. So sgrep has to start at once, search only the files that matter, use the machine it runs on, and never take more than linear time, whatever the pattern.

It is written in Snello alone. The regular expressions are [`x/regexp`](https://github.com/snello-lang/x/blob/main/docs/regexp.md), whose note says how a pattern is searched for; the command line, files, tasks and locks are the standard library's.

## How a search runs

```
options ─> plan ─> work queue ─> tasks ─> output
                      ^            │
                      └── found ───┘
```

The options become a **plan**, which every task reads and none changes. The work is a queue of pieces: a file the command line names, a directory to walk, or up to 32 files found in one. A task takes a piece, does it, and adds what it found. The last piece added is taken first, so a tree is walked down before across and few pieces wait. The search is over when no piece is pending and no task is busy, or at once when `-q` has its match or the output can take no more: a task that then waits for a pipe is not waited for.

There is a task for each core, but on macOS for half of them. Its kernel makes the tasks of one program take turns at part of opening a file, so more tasks wait for each other: on an M1, searching a tree took 120 ms with eight tasks and 104 with four, for half the processor time.

## Which files

A directory's rules are those of its own ignore files after those of the directories above it. A directory with no ignore file shares its parent's rules, so most cost nothing. git's rules start anew at each repository, and `.ignore` files hold everywhere.

A glob is kept as the text it starts with, the parts in between, and the text it ends with. Most names fail on one of the two ends, which takes two comparisons. The parts are walked with no recursion: where the glob and the path disagree, the walk goes back to the last `*`, or else to the last `**`, and gives it one byte more. That is enough, since an earlier one could take nothing that the last cannot.

A symbolic link is followed only when asked, and never to a directory it is in, by the paths with no links in them.

## Reading

Each task has one buffer, which grows to the largest file it has read. A file of 4 MB or more is mapped into memory instead: that copies nothing, but for a small file costs more than reading it.

A pipe is read as it comes. What is found in the whole lines so far is printed before the next read, so `tail -f` can be piped to sgrep; what may still be printed as context is kept at the buffer's start. UTF-8's mark is looked for once, where the file starts.

## Finding lines

The text is searched as a whole, not line by line. `x/regexp` compiles the pattern so that each line is a text of its own: no match crosses a line break, and every anchor is the line's. What is found therefore does not depend on where the text is cut, and sgrep looks for a line's ends only where a match is. A text with few matches is then read at the speed of the search for its rarest bytes.

`-v` finds the gaps between the lines that match.

## Printing

A task prints a file into a buffer of its own, and gives whole files to the output under a lock, so two files never mix. Between two files the buffer is written when it holds 64 KB, when the task runs out of work, and always on a terminal. A file that prints more than 1 MB is written in parts: its task then claims the output until the file is done, and the others wait when they have something to write. So a file that one task searches takes little more than 1 MB of output in memory, and beside that no more than what one line prints with its context. The stretches of a large file, below, are each held whole until their turn.

Line numbers are counted up to each line printed, and not at all when they are not asked for.

## One large file

A mapped file is searched by several tasks, in stretches of 2 MB that end at a line break. At most as many stretches are searched at once as there are tasks, and each is printed in its turn, so what is held in memory is bounded by those in flight. The number of a stretch's first line comes from the one before it, which counts its line breaks, far quicker than searching, before it searches.

A search with context or with `-m` looks at the lines around a match or at those before it, so it is done by one task.

## Memory safety

A match is two numbers and borrows nothing. A line is lent from the task's buffer, and the compiler refuses one that would outlive the next read. The pages of a mapped file are shared by a count, and unmapped with the last stretch. A buffer lives as long as its task; there is no garbage collector.

A file that another program cuts short while it is mapped ends sgrep with a message that says so, as the standard library's `os.MapFile` documents.

## What it leaves out, and why

- **Backreferences and lookaround**: no known method matches them in linear time.
- **Matches over several lines**: a line is what sgrep finds and prints.
- **Unicode words**: `\w`, `\b` and `-w` are ASCII, as in RE2.
- **A zero byte after the first 64 KB** does not make a file binary. A long log with one stray byte is searched to its end, and nothing found in it is lost. A pipe has no known end, and what it gives may go to a terminal, so there every byte that comes after the first part is looked at.

## Tests

Every source file has its tests beside it. The printer is held to one rule in particular: a text cut at any line break prints the same bytes as when it is whole. A large file is searched by one task and by several, for every report, and the two are compared.

## Measurements

**How they are taken.** Apple M1, 8 cores, 16 GB, macOS 27.3.1; sgrep 0.1.0 built with Snello 0.1.0 at 3db4f9a. Each command is run 11 times after one that is not counted, so the files are in the system's cache, and its output goes to a pipe that is read to its end. Time is the median of the runs, from start to exit, with the fastest and the slowest beside it. Processor time is added over all cores. Memory is the most resident at once, and counts the pages of a mapped file, which the system can take back.

### A source tree

The source of Go 1.27.5: 11,961 files, 132 MB, searched as `sgrep PATTERN .` with every default.

| Command | Time, ms | Fastest to slowest | Processor, ms | Memory, MB |
|---|---|---|---|---|
| `--files`, which searches none | 23.5 | 22.2 to 95.5 | 78 | 5 |
| `zzzqqq`, in no file | 106.7 | 102.3 to 118.5 | 414 | 18 |
| `ErrUnexpectedEOF` | 105.8 | 102.0 to 110.5 | 409 | 20 |
| `-i errunexpectedeof` | 105.0 | 102.7 to 110.2 | 410 | 21 |
| `[A-Z][a-z]+Error\(` | 107.0 | 100.6 to 128.8 | 417 | 20 |
| `Reader\|Writer\|Closer` | 104.6 | 103.4 to 111.1 | 409 | 20 |
| `-w the` | 113.0 | 109.6 to 121.1 | 440 | 21 |
| `-n the` | 121.1 | 114.6 to 152.7 | 466 | 24 |
| `-c the` | 105.5 | 104.0 to 109.6 | 413 | 19 |
| `-l func` | 102.8 | 100.2 to 130.2 | 401 | 19 |
| `[a-q][^u-z\n]{13}x`, with no text to look for | 174.8 | 171.1 to 224.8 | 683 | 54 |

Nearly every row takes the same time, because most of it is the system opening and reading the files.

### One large file

Go source files joined into one: 93 MB, 2,988,684 lines.

| Command | Time, ms | Fastest to slowest | Processor, ms | Memory, MB |
|---|---|---|---|---|
| `zzzqqq`, not in the file | 7.5 | 7.3 to 9.9 | 15 | 96 |
| `ErrUnexpectedEOF` | 7.7 | 7.5 to 9.6 | 15 | 97 |
| `-i error` | 14.2 | 13.5 to 16.0 | 38 | 100 |
| `Reader\|Writer\|Closer` | 10.6 | 10.2 to 12.3 | 25 | 98 |
| `-c 'if\|for\|func'` | 19.2 | 19.0 to 20.5 | 55 | 97 |
| `-c '[0-9]{4}'` | 24.5 | 24.3 to 24.9 | 68 | 97 |
| `-o '[a-zA-Z]+ing'` | 22.8 | 22.7 to 23.4 | 65 | 98 |
| `-n the` | 15.5 | 15.4 to 16.4 | 39 | 103 |
| `-c the` | 11.1 | 11.0 to 11.6 | 27 | 96 |
| `-c -v e` | 23.8 | 23.5 to 24.2 | 73 | 96 |
| `-c '\p{Greek}+'` | 9.2 | 8.8 to 11.1 | 20 | 97 |
| `[a-q][^u-z\n]{13}x`, with no text to look for | 71.5 | 68.6 to 73.2 | 230 | 133 |

### A small directory

17 files of a line each: 3.7 ms, from 3.6 to 3.8, over 21 runs. That is the time sgrep takes to start and end. The binary is 1.1 MB.

No other processor and no other system has been measured yet.

