# Changelog

Every release of sgrep, newest first, in the [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form.

## v0.1.0

### Added

- Search of files, directories and pipes with regular expressions in linear time, by several cores: `-e`, `-f`, `-F`, `-i`, `-S`, `-w`, `-x`, `-v`.
- `.gitignore` and `.ignore` files, hidden and binary files left out unless asked for: `-g`, `-t`, `-T`, `-d`, `-L`, `-u`, `--files`.
- Lines with their names, numbers, columns, context and colors, counts, names alone, and JSON events: `-n`, `-c`, `-l`, `-o`, `-q`, `-m`, `-A`, `-B`, `-C`, `--json`.
- Releases for Linux, macOS and Windows, on x86-64 and arm64, and an install script for each system.
