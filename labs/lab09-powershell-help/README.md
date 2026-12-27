# Lab 9 — The Help-System Scavenger Hunt

**Pair:** Kenges Daler (single-student work).

**Date:** 27.12.2026.

**PowerShell Version:** PowerShell 7.7.1.

## Part 1 — PowerShell 7 Questions

### Q1 — Stop a service
**Answer:** `Stop-Service` with the `-Force` parameter.
**Path:** `Get-Command Stop` → `Get-Command -Verb Stop` → `Get-Help Stop-Computer -Parameter Force` → `Get-Help Stop-Service -Parameter Force`

### Q2 — List folder contents and subfolders
**Answer:** `Get-ChildItem` with the `-Recurse` parameter.
**Path:** `Get-Alias ls` → `Get-Help Get-ChildItem -Examples` → `Get-Command Get-ChildItem -Syntax` → `Get-Help Get-ChildItem -Parameter Recurse`

### Q3 — Show hidden files
**Answer:** Yes, there is more than one way on `Get-ChildItem`: `-Force` (shows hidden and system items alongside regular items), `-Hidden` (shows only hidden items), and `-Attributes Hidden` (filters by file attribute).
**Path:** `Get-Help Get-ChildItem -Parameter *` → `Get-Help Get-ChildItem -Parameter Hidden, LiteralPath` → `Get-Help Get-ChildItem -Parameter Force,Hidden,Attributes`

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`
**Path:** `Get-Help Get-WinEvent -Examples` → `Get-Help Get-WinEvent -LogName System -MaxEvents 20` → `Get-WinEvent -LogName System -MaxEvents 20`

### Q5 — Does Get-Process -Name accept wildcards?
**Answer:** Yes — `Accept wildcard characters?  true`
**Path:** `Get-Help Get-Process -Parameter Name`

### Q6 — What is gci, and what are its other aliases on this machine?
**Answer:** `gci` is an alias for `Get-ChildItem`. All aliases for `Get-ChildItem` on this machine: `dir`, `gci`, `ls`.
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — Every cmdlet whose noun is Item
**Answer:** `9` cmdlets: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.
**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count`

### Q8 — Approved verb for creating a user (Create vs. New)
**Answer:** `New` (`Create` is not an approved PowerShell verb). The command `Get-Verb` shows the list of approved verbs.
**Path:** `Get-Command *Verb*` → `Get-Verb Create,New`

### Q9 — Process memory properties (at least three)
**Answer:** `WorkingSet64` (`WS`), `PagedMemorySize64` (`PM`), `VirtualMemorySize64` (`VM`), `NonpagedSystemMemorySize64` (`NPM`), and `PrivateMemorySize64`.
**Path:** `Get-Process | Get-Member -MemberType Properties`

### Q10 — Full type name returned by Get-Service
**Answer:** `System.Service.ServiceController#StartupType` (underlying .NET class `System.ServiceProcess.ServiceController`).
**Path:** `Get-Service | Get-Member`

### Q11 — Comparison operators topic and case-sensitive equality operator
**Answer:** `about_Comparison_Operators`, and the case-sensitive equality operator is `-ceq`.
**Path:** `Get-Help about_*Comparison*` → `Get-Help about_Comparison_Operators`

### Q12 — Check TCP port 443 on example.com
**Answer:** `Test-NetConnection` — command: `Test-NetConnection example.com -Port 443`
**Path:** `Get-Command *NetConnection*` → `Get-Command Test-NetConnection -Syntax` → `Test-NetConnection example.com -Port 443`

### Q13 — What -WhatIf does and which about_ topic explains it
**Answer:** `-WhatIf` displays a message describing the effect of the command instead of executing it. It is explained in `about_CommonParameters`.
**Path:** `Get-Help Stop-Service -Parameter WhatIf` → `Get-Help about_CommonParameters`

### Q14 — Export objects to CSV without overwriting
**Answer:** `Export-Csv` with the `-NoClobber` parameter.
**Path:** `Get-Command *Csv*` → `Get-Command Export-Csv -Syntax` → `Get-Help Export-Csv -Parameter NoClobber`

### Q15 — Current execution policy and user-only scope parameter value
**Answer:** Current policy: `<REPLACE_WITH_YOUR_GET-EXECUTIONPOLICY_OUTPUT>` — cmdlet: `Set-ExecutionPolicy`, parameter value for `-Scope`: `CurrentUser`.
**Path:** `Get-Command *ExecutionPolicy*` → `Get-ExecutionPolicy` → `Get-Help Set-ExecutionPolicy -Parameter Scope`

---

## Part 2 — CMD Equivalents (Q1, Q2, Q3)

### Q1 (CMD) — Stop a service
- **CMD command:** `sc stop <ServiceName>` or `net stop <ServiceName>`
- **Help read:** `sc stop /?` and `net help stop`
- **What could not be found:** Neither `sc stop` nor `net stop` has a non-interactive parameter to force-stop dependent services (`sc stop` fails when dependent services are running, while `net stop` prompts interactively).

### Q2 (CMD) — List folder contents and subfolders
- **CMD command:** `dir /S`
- **Help read:** `dir /?`
- **What could not be found:** No recursion-depth limit parameter equivalent to PowerShell's `-Depth`.

### Q3 (CMD) — Show hidden files
- **CMD command:** `dir /A:H` (or `dir /A`)
- **Help read:** `dir /?`
- **What could not be found:** No standalone named flags like `-Hidden` or `-Force`, and no object properties to filter programmatically.

---

## Closing Comparison
PowerShell's help system is far more structured and searchable than CMD's built-in /? and help commands. In PowerShell, I could discover commands by verb or noun with Get-Command -Verb Stop and Get-Command -Noun Item, resolve aliases like gci with Get-Alias, and list every valid flag at once with Get-Command Get-ChildItem -Syntax after guessing parameter names one by one. Get-Help also let me isolate single parameters like -Parameter Force or -Parameter WhatIf and read conceptual about_ topics instead of scrolling through full manuals. By contrast, CMD has no command-discovery or object-inspection tools like Get-Command and Get-Member, and its help command omits external utilities such as sc.exe. Checking sc stop /?, net help stop, and dir /? produced flat text blocks that also highlighted missing features, including no non-interactive force flag for dependent services and no recursion depth limit like -Depth. Overall, PowerShell connects documentation directly to live objects and parameters, making troubleshooting much faster than reading static CMD text.
