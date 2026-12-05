# Lab 7 — CLI dojo
Pair: Daler (single-person work) · Started: 03:17 PM · Finished: 03:52 PM

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | 03:19 PM |
| 2 | Create `C:\dojo\a\b\c` | `mkdir C:\dojo\a\b\c` | 03:20 PM |
| 3 | Write today's date into `info.txt` | `date /t > C:\dojo\info.txt` | 03:21 PM |
| 4 | Append computer name and print file | `hostname >> C:\dojo\info.txt` & `type C:\dojo\info.txt` | 03:24 PM |
| 5 | Print home folder and computer name | `echo %USERPROFILE% %COMPUTERNAME%` | 03:24 PM |
| 6 | List `net*.exe` in System32 | `dir C:\Windows\System32\net*.exe` | 03:25 PM |
| 7 | Count `.dll` files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 03:25 PM |
| 8 | Show IPv4 address and default gateway | `ipconfig \| findstr /i "IPv4 Gateway"` | 03:25 PM |
| 9 | Show MAC address | `getmac` | 03:25 PM |
| 10 | Ping default gateway twice | `ping -n 2 10.0.2.1` | 03:28 PM |
| 11 | Find IP of `ubuntu.com` and DNS server | `nslookup ubuntu.com` | 03:32 PM |
| 12 | Trace route to `8.8.8.8` without DNS | `tracert -d 8.8.8.8` | 03:33 PM |
| 13 | Show PID listening on port 135 | `netstat -ano \| findstr :135` | 03:33 PM |
| 14 | Turn PID into program name | `tasklist /fi "PID eq 568"` | 03:35 PM |
| 15 | Start and end Notepad | `start notepad` & `taskkill /im notepad.exe` | 03:35 PM |
| 16 | List `svchost.exe` with services | `tasklist /svc /fi "IMAGENAME eq svchost.exe"` | 03:36 PM |
| 17 | List `C:\Windows\Logs` modified in last 7 days | `forfiles /p C:\Windows\Logs /s /d -7` | 03:38 PM |
| 18 | Show last boot time (one line) | `systeminfo \| findstr /c:"System Boot Time"` | 03:40 PM |
| 19 | Mirror `C:\dojo` skipping `*.txt` with log | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:C:\Users\Daler\robocopy.log` | 03:44 PM |
| 20 | Check protected system files without repair | `sfc /verifyonly` — Result: "Windows Resource Protection did not find any integrity violations." (all protected Windows system files are intact and uncorrupted). | 03:52 PM |

## Read the help
- 17: `forfiles /?` — `/p` sets the starting path (`C:\Windows\Logs`), `/s` searches subdirectories recursively, and `/d -7` selects files modified within the last 7 days.
- 19: `robocopy /?` — `/mir` mirrors the directory tree, `/xf *.txt` excludes `.txt` files, and `/log:C:\Users\Daler\robocopy.log` writes the operation log to a file.

## Five hardest
`evidence/output-for-five-hardest.txt` — output of challenges 7, 15, 16, 17, and 19:
- **7 & 15 (Syntax & command complexity):** Combining multiple command keywords, switches, pipes (`|`), and chained execution (`dir /b ... | find /c /v ""` and pairing `start` with `taskkill /im`).
- **16 & 17 (Data & output assessment):** Filtering and interpreting dense system output across hosted `svchost.exe` services and recursive `C:\Windows\Logs` modification dates.
- **19 (Validity & permission troubleshooting):** Verifying file exclusion and mirroring behavior after diagnosing an `Access is denied` log path error and re-running the command with a user-writable log destination.

## What did not work the first time
- Challenge 10: Initially pinged my own IPv4 address (`10.0.2.15`) instead of the Default Gateway (`10.0.2.1`), then re-ran with the gateway IP.
- Challenge 19: Writing the log file directly to `C:\dojo-copy.log` failed with `ERROR 5 Access is denied` because a standard user cannot create files in the root of `C:\`; changing the log path to `C:\Users\Daler\robocopy.log` via administrator command line succeeded.

## AI use
- Used Gemini to clarify Windows CMD flags and format the README table; executed and verified every command personally in `lab02-windows`.
