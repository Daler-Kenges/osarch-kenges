# Lab 8 — Bandit 0–12, and my first bash script
Pair: Daler Kenges (single person work) · Date: 2026-12-13

## Levels

| Level | Command | Reasoning |
| :--- | :--- | :--- |
| 0 → 1 | `cat readme` | The level goal says the password is stored in a file named `readme` in the home directory, so `cat` displayed its contents. |
| 1 → 2 | `cat ./-` | Because `cat -` reads standard input instead of a file, prefixing `./` forces `cat` to treat `-` as a regular filename. |
| 2 → 3 | `cat "./--spaces in this filename--"` | Double quotes prevent word splitting and option parsing on the spaces and leading dashes in the filename. |
| 3 → 4 | `ls -la inhere && cat inhere/...Hiding-From-You` | `ls -la inhere` revealed the hidden dotfile `...Hiding-From-You` inside `inhere`, and `cat` read it. |
| 4 → 5 | `file inhere/*` then `cat inhere/-file07` | The goal notes only one file in `inhere` is human-readable; `file` identified `-file07` as `ASCII text` and `cat` printed it. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable -exec cat {} +` | `find` located the only non-executable regular file in `inhere` with an exact size of `1033` bytes (`c`) and printed it. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null -exec cat {} +` | Searching from `/` by owner `bandit7`, group `bandit6`, and size `33` bytes while hiding permission errors via `2>/dev/null` found the password file. |
| 7 → 8 | `grep "millionth" data.txt` | `grep` searched `data.txt` for the line containing the unique word `millionth` next to the password. |
| 8 → 9 | `sort data.txt \| uniq -u` | Sorting `data.txt` grouped duplicate lines together so `uniq -u` could output the single line occurring only once. |
| 9 → 10 | `strings data.txt \| grep "=="` | `strings` extracted printable sequences from the binary file and `grep` matched the `=` markers preceding the password. |
| 10 → 11 | `base64 -d data.txt` | The level goal specifies base64-encoded data in `data.txt`, which `base64 -d` decoded into plain ASCII text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | `tr` reversed the ROT13 letter shift by translating both uppercase and lowercase letters 13 positions forward. |
| 12 → 13 | `xxd -r data.txt > out` + `file` / `gunzip` / `bunzip2` / `tar -xvf` | Converting the hexdump back to binary in a `mktemp -d` folder and checking `file` at each step guided unpacking nested `gzip`, `bzip2`, and `tar` archives to plain text. |

## The script
`scripts/bandit.sh` automates connecting to any Bandit level on `bandit.labs.overthewire.org` (port `2220`), replacing the repeated `ssh banditN@bandit.labs.overthewire.org -p 2220` commands used across all 13 levels. It is called as `./scripts/bandit.sh <level>`. Before invoking `ssh`, it runs three checks and prints an error to `stderr` with a non-zero exit code if validation fails:
1. **Argument count (`$# -ne 1`):** Refuses if zero or multiple arguments are given and prints usage instructions.
2. **Numeric check (`[[ ! "$1" =~ ^[0-9]+$ ]]`):** Refuses non-digit arguments (such as letters, empty strings, or negative values).
3. **Range check (`0–12`):** Refuses level numbers outside the `0–12` range covered in this lab.

## What did not work the first time
During Level 12 unpacking, running `mv out.gz` with only one argument failed with `mv: missing destination file operand after 'out.gz'`, and later running `bunzip2 out.bz2` while an earlier `out` file still existed failed with `bunzip2: Output file out already exists.` Passing both source and destination filenames to `mv` and removing the old `out` file with `rm -f out` before decompressing fixed both errors.

## Evidence
- `evidence/script-run-level-5.txt` — the script connecting as `bandit5`
- `evidence/script-run-no-argument.txt` — the refusal and its exit code
- `evidence/shellcheck-clean.txt` — ShellCheck with no findings

## AI Usage Disclosure
- **Tool:** Google Gemini
- **Date:** 2026-12-13
- **How it was used:** Environment setup troubleshooting (`git clone`, permissions, SSH connection workflow), step-by-step guidance through Linux CLI commands for OverTheWire Bandit Levels 0–12, input-validation structure for `scripts/bandit.sh`, and formatting `README.md` and `evidence/` logs.
- **Verification:** Every command was executed directly by the student on the OverTheWire server and local Ubuntu environment, verified with `shellcheck`, and audited to ensure zero Bandit passwords were committed.
