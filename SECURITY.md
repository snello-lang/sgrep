# Security policy

Snello's [security policy](https://github.com/snello-lang/snello/blob/main/SECURITY.md) holds here: how a vulnerability is reported, what the reporter can expect, and how a fix is disclosed. Report one privately, never in a public issue: on the **Security** tab, choose **Report a vulnerability**, or use [the form](https://github.com/snello-lang/sgrep/security/advisories/new).

## What counts in sgrep

- **What a file, a name or an ignore file can do to the program that searches it**: a crash, a panic, a hang, or time that is more than linear in what is searched.
- **A file read outside the paths given**, other than the ignore files of the directories above them and git's own settings.
- **A memory-safety hole** is the compiler's, since sgrep binds no C: report it to [Snello](https://github.com/snello-lang/snello/security/advisories/new), with the code that shows it.

These are not vulnerabilities: sgrep prints lines as they are, control characters of a terminal included; and a file cut short by another program while it is searched ends sgrep, with a message.

## Versions that get fixes

The latest release gets fixes.
