# Ticket 3 — The intern cannot see the shared folder

**Team & Responsibility Split:**
- **Daler Kenges** — Windows guest (`lab02-windows`)
- **[Partner's Full Name]** — Ubuntu guest (`[Ubuntu VM name]`)

---

## 1. What was asked

> **From:** Madina S. (Accounts) · **Subject:** internet not working on the new machines  
> “The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.”

---

## 2. What was actually needed

- **What the message tells us:**
  - *"It was working on Friday"* — both virtual machines had working configurations previously, so a local configuration change broke them rather than a hardware failure.
  - *"I checked on my machine and everything is fine"* — the underlying network, router, and shared server are healthy; the faults are isolated inside the two guest operating systems.
- **What the message gets wrong:**
  - *"the internet is broken"* — on the Windows guest, outbound internet and DNS resolution via NAT (`Ethernet`) were actually working the entire time; only the local Host-Only adapter (`Ethernet 2`) used to reach the shared folder subnet was broken.
- **What was missing & what we assumed:**
  - Missing details: the exact hostnames/IP addresses of the two affected computers, the address of the shared folder server, and which network adapters each VM uses.
  - Assumptions: we assumed the Windows guest uses a dual-adapter VirtualBox setup (`Ethernet` on NAT for internet access and `Ethernet 2` on Host-Only `192.168.56.0/24` to represent the local office/shared-folder network), and that fixes must persist across a reboot without disabling firewalls or altering hypervisor settings.

---

## 3. What I did

- **Windows guest (`lab02-windows` — Daler Kenges):**
  - Full log: [transcript-windows.md](transcript-windows.md)
  - **Diagnostic path:** Initial checks (`curl.exe -I https://google.com`, `ping 8.8.8.8`, `ping google.com`) succeeded, proving NAT outbound internet and DNS were intact. Running `ipconfig` showed only the NAT interface (`10.0.2.15`), and `netsh interface show interface` revealed the root cause at Layer 1: `Ethernet 2` (the Host-Only adapter) was `Disabled`. Checking `route print` confirmed the `192.168.56.0/24` route was completely missing.
  - **Root cause & fix:** The fault script administratively disabled `Ethernet 2`. Re-enabled it via `netsh interface set interface "Ethernet 2" admin=enable`, verified the new `192.168.56.x` lease and `On-link` route, rebooted with `shutdown /r /t 0`, and re-verified that `Ethernet 2` remained `Enabled`/`Connected` and could reach `192.168.56.1`, `8.8.8.8`, and `google.com`.
- **Ubuntu guest (`[Ubuntu VM name]` — [Partner's Name]):**
  - Full log: [transcript-linux.md](transcript-linux.md)
  - **Diagnostic path:** `[TODO: Summarize bottom-up commands run on Ubuntu — ip link, ip addr, ping gateway, ip route, resolvectl/etc/hosts, etc.]`
  - **Root cause & fix:** `[TODO: State what the script broke on Ubuntu, the permanent config fix applied (e.g., /etc/netplan/*.yaml or /etc/hosts), and confirmation that it survived sudo reboot.]`
- **Which shell made the fault easier to find (and why):**
  - **Linux (`bash`)** made diagnosing network layers faster and cleaner than Windows (`CMD`) because `ip link`, `ip addr`, and `ip route` show interface state, IPv4 prefixes, and routing tables in a few compact lines, whereas Windows `ipconfig /all` and `route print` hide disabled interfaces completely—forcing a separate `netsh interface show interface` check just to see that `Ethernet 2` existed. *(Update if your partner had a stronger reason from the Ubuntu side.)*

---

## 4. Evidence

### Windows Guest Evidence (`evidence/`)
- `evidence/win-ping-internet-before.txt` — Proves outbound IPv4 connectivity (`8.8.8.8`) worked via NAT before any fix.
- `evidence/win-dns-before.txt` — Proves DNS resolution (`google.com`) worked via NAT before any fix.
- `evidence/win-interfaces-before.txt` — Proves Layer 1 root cause: `Ethernet` was `Enabled`/`Connected` while `Ethernet 2` (Host-Only) was `Disabled`/`Disconnected`.
- `evidence/win-ipconfig-before.txt` — Proves Windows held only the `10.0.2.15` NAT lease and had no `192.168.56.x` Host-Only address while broken.
- `evidence/win-ping-hostonly-before.txt` — Documents the NAT routing dead end: `ping 192.168.56.1` replied in `1ms` through the `10.0.2.1` NAT gateway despite `Ethernet 2` being disabled.
- `evidence/win-route-before.txt` — Proves `Ethernet 2` was absent from the Interface List and no `192.168.56.0/24` route existed in the IPv4 routing table.
- `evidence/win-netview-before.txt` — Proves SMB shared-folder enumeration (`net view \\192.168.56.1`) failed (`System error 5: Access is denied`) prior to the fix.
- `evidence/win-interfaces-fixed.txt` — Proves `Ethernet 2` returned to `Enabled`/`Connected` immediately after `netsh interface set interface "Ethernet 2" admin=enable`.
- `evidence/win-ipconfig-fixed.txt` — Proves `Ethernet 2` received an active `192.168.56.x` IPv4 lease after being re-enabled.
- `evidence/win-route-fixed.txt` — Proves the second adapter and `192.168.56.0/24` `On-link` route were restored to the IPv4 routing table.
- `evidence/win-interfaces-after-reboot.txt` — Proves both `Ethernet` and `Ethernet 2` remained `Enabled` and `Connected` after `shutdown /r /t 0`.
- `evidence/win-ipconfig-after-reboot.txt` — Proves both NAT (`10.0.2.15`) and Host-Only (`192.168.56.x`) leases persisted after reboot.
- `evidence/win-route-after-reboot.txt` — Proves both the default gateway route and `192.168.56.0/24` local route persisted after reboot.
- `evidence/win-ping-hostonly-after-reboot.txt` — Proves `192.168.56.1` (Host-Only / shared-folder subnet) is reachable after reboot with 0% loss.
- `evidence/win-ping-internet-after-reboot.txt` — Proves `8.8.8.8` remains reachable after reboot with 0% loss.
- `evidence/win-dns-after-reboot.txt` — Proves `google.com` resolves and replies after reboot with 0% loss.

### Ubuntu Guest Evidence (`evidence/`)
- `evidence/linux-before-fault.txt` — `[TODO: Baseline working ping output before fault injection]`
- `[TODO: Add each linux-*.txt evidence file and one sentence explaining what it proves]`

---

## 5. What I would do differently

- **Dead end that cost time:** On the Windows guest, testing internet connectivity first (`curl.exe -I https://google.com`, `ping 8.8.8.8`, `ping google.com`) led us to believe the fault script had failed to run at all, and running `ping 192.168.56.1` gave a misleading `1ms` reply because VirtualBox NAT routed the ICMP packet to the host even while the Host-Only adapter was disabled.
- **What we would check first next time:** Always start strictly at Layer 1 (`netsh interface show interface` / `ip link`) and verify **every** configured network adapter—including secondary Host-Only or Internal adapters—before running higher-layer `ping` or `curl` tests, and save the Step 0 baseline `windows-before-fault.txt` output before running the fault injector.