# Ticket 3 - Network fault diagnosis

**Pair work (both partners submit this same link):**
- **Daler Kenges** - Windows guest (`lab02-windows`, VirtualBox)
- **Tamerlan Shakenov** - Ubuntu guest (`lab01-shakenov`, VMware Workstation)

Daler worked on the Windows machine and Tamerlan on the Ubuntu machine. Logs: [transcript-windows.md](transcript-windows.md) · [transcript-linux.md](transcript-linux.md) · explanation for Madina: [explanation.md](explanation.md).
---

## 1. What was asked

> **From:** Madina S. (Accounts) · **Subject:** internet not working on the new machines
> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

---

## 2. What was actually needed

**What the message tells us**
- *"It was working on Friday"* - something was changed on the machines since then. Nothing physical broke, so the cause is a configuration change and it has to be found and fixed in the configuration, not just undone with a command that disappears at the next restart.
- *"I checked on my machine and everything is fine"* - the office network, router and internet are healthy. The faults are inside the two new computers.
- *"Both new computers have the problem"* - it does **not** say it is the same problem. We assumed, and it turned out, that the two machines have different faults and share only the symptom "cannot reach things". Windows in fact had two separate faults.

**Where the request is wrong**
- *"The internet is broken"* describes a symptom, not the fault. On **Windows** the internet and DNS worked the whole time (ping `8.8.8.8` and `google.com` succeeded, see [`win-ping-internet-before.txt`](evidence/win-ping-internet-before.txt), [`win-dns-before.txt`](evidence/win-dns-before.txt)); what was broken was the second adapter used for the local / shared-folder network. On **Ubuntu** the internet really was unreachable, but not because of the internet, DNS or the router: the only network card was kept switched off by a setting in the network configuration, and DNS was never involved.
- *"The shared folder"* is not a separate thing to fix. Nothing was wrong with the folder or its server; the computers could not reach the network it sits on.

**What was missing, and what we assumed instead**
- No address or name of the shared-folder server, and no list of which network cards each computer uses. We assumed that "the shared folder" stands for any resource on the network, as the step-by-step guide says. On Windows we used the Host-Only network `192.168.56.1` as that resource; on Ubuntu, which has no file server, we used the gateway `192.168.122.2` and the internet by IP and by name.
- No information about who changed what on Friday. We assumed a configuration setting was changed and that the fix must survive a reboot, so a working ping was never treated as the end of the job.
- No permission list. We assumed that we must not turn the firewall off, change the hypervisor's network mode or restore the snapshot, because that hides the fault instead of repairing it (the step-by-step guide says the same).

---

## 3. What I did

Every command, including the dead ends, is in the two transcripts. Both machines were checked bottom-up: link → address → route → internet by IP → names → local overrides → firewall.

### Ubuntu (`lab01-shakenov`) - Tamerlan Shakenov
- **Path:** `ip link` showed `ens33` in state `DOWN` ([`linux-ip-link.txt`](evidence/linux-ip-link.txt)) and `ip addr` showed no address ([`linux-ip-addr.txt`](evidence/linux-ip-addr.txt)). I tried the obvious temporary fix `sudo ip link set ens33 up`; the command reported success but the card stayed `DOWN` ([`linux-ip-addr-after-up.txt`](evidence/linux-ip-addr-after-up.txt); dead end, about 3 minutes). The system journal then showed the reason: `systemd-networkd` printed `Activation policy is "always-down", forcing link down` every time I switched the card on ([`linux-journal-after-up.txt`](evidence/linux-journal-after-up.txt)). A search through the network configuration folders found the source ([`linux-grep-activation.txt`](evidence/linux-grep-activation.txt)): `activation-mode: off` in `/etc/netplan/00-installer-config.yaml`, which netplan turns into `ActivationPolicy=always-down`.
- **Root cause:** a line `activation-mode: off` for `ens33` in the netplan file told the system to keep the only network card permanently off.
- **Fix:** removed that line, with a backup copy first ([`linux-netplan-before.txt`](evidence/linux-netplan-before.txt) → [`linux-netplan-after.txt`](evidence/linux-netplan-after.txt)), then `sudo netplan apply`. The test that had failed now passed: card `UP`, DHCP address `192.168.122.129/24` ([`linux-ip-addr-fixed.txt`](evidence/linux-ip-addr-fixed.txt)), default route, gateway and `8.8.8.8` reachable, `google.com` resolves.
- **After-reboot check:** after `sudo reboot` the card came up by itself with the same address and default route ([`linux-after-reboot-addr.txt`](evidence/linux-after-reboot-addr.txt)); the gateway and `8.8.8.8` answered with 0% loss ([`linux-after-reboot-ping.txt`](evidence/linux-after-reboot-ping.txt)) and `google.com` resolved ([`linux-after-reboot-dns.txt`](evidence/linux-after-reboot-dns.txt)).
- Other layers were checked and excluded: route, DNS, `/etc/hosts`, and the firewall (inactive, never touched).

### Windows (`lab02-windows`) - Daler Kenges
- **Path:** the first checks (`curl.exe -I https://google.com`, `ping 8.8.8.8`, `ping google.com`) all succeeded, so the internet through the NAT adapter was fine (dead end: the symptom Madina described was not present). `ipconfig` listed only the NAT adapter; `netsh interface show interface` then showed `Ethernet 2` (the Host-Only adapter) as `Disabled` ([`win-interfaces-before.txt`](evidence/win-interfaces-before.txt)) and `route print` had no `192.168.56.x` route. A `ping 192.168.56.1` answered even while the adapter was disabled, because VirtualBox NAT carried it to the host ([`win-ping-hostonly-before.txt`](evidence/win-ping-hostonly-before.txt)); `net view` answered `System error 5`, an authorisation error that proves nothing about the network ([`win-netview-before.txt`](evidence/win-netview-before.txt)). Both were dead ends.
- **Fault 1:** the fault script administratively disabled `Ethernet 2`. Fix: `netsh interface set interface "Ethernet 2" admin=enable` ([`win-interfaces-fixed.txt`](evidence/win-interfaces-fixed.txt)).
- **Fault 2:** at first the re-enabled adapter looked fine because it had an address. On a second review of its full configuration ([`win-ipconfig-fixed.txt`](evidence/win-ipconfig-fixed.txt)) the address turned out to be static (`DHCP Enabled: No`) with mask `255.255.255.252` (/30) instead of the `/24` of the Host-Only network, and the route table ([`win-route-fixed.txt`](evidence/win-route-fixed.txt)) had no route to `192.168.56.1`. That also explained why the earlier pings to `192.168.56.1` had always gone through NAT instead of through the adapter. Fix: the adapter was set back to automatic (DHCP) addressing.
- **After-reboot check:** after a restart `Ethernet 2` stays enabled ([`win-interfaces-after-reboot.txt`](evidence/win-interfaces-after-reboot.txt)), has `DHCP Enabled: Yes`, `192.168.56.101` and mask `255.255.255.0` ([`win-ipconfig-after-reboot.txt`](evidence/win-ipconfig-after-reboot.txt)), the `192.168.56.0/24` route exists ([`win-route-after-reboot.txt`](evidence/win-route-after-reboot.txt)), and `192.168.56.1` ([`win-ping-hostonly-after-reboot.txt`](evidence/win-ping-hostonly-after-reboot.txt)), `8.8.8.8` ([`win-ping-internet-after-reboot.txt`](evidence/win-ping-internet-after-reboot.txt)) and `google.com` ([`win-dns-after-reboot.txt`](evidence/win-dns-after-reboot.txt)) all answer with 0% loss.

### Decisions and alternatives
- **Ubuntu - remove the line.** Alternatives: (a) `ip link set ens33 up` - holds only until the policy undoes it, which we saw happen at once; (b) change `activation-mode` to `manual` - the card could be switched on by hand but would not start by itself after a reboot; (c) edit the generated file in `/run/systemd/network/` - it is rebuilt from netplan and disappears at reboot; (d) restore the snapshot - forbidden, it hides the fault. Removing the line returns the file to a plain DHCP configuration, which is what the machine had before the fault.
- **Ubuntu - `sed` instead of an editor.** The same command always produces the same file and is easy to paste into a transcript; a backup copy was made first. The trade-off is that a mistyped pattern would change nothing, which is why the file was printed afterwards.
- **Windows - return `Ethernet 2` to DHCP instead of typing a static `/24`.** A static `192.168.56.101/255.255.255.0` would also have worked, but it hard-codes an address and repeats the kind of setting that broke here. The trade-off is that DHCP depends on the Host-Only DHCP server (`192.168.56.100`) running.
- **Both - bottom-up order.** We did not start from DNS even though "internet not working" suggests it; link and route came first. On Ubuntu this meant DNS never had to be examined.
- **Command line only.** The ticket requires it, and `netsh` / `ip` leave each change recorded in the transcript.

### Which shell made the fault easier to find
Linux (bash) was easier. The decisive evidence was one line from `journalctl`: `Activation policy is "always-down"` says what forces the card off, and `grep -ri activation` over three folders led straight to the file that sets it. The Windows command line showed the state (`Disabled`) with `netsh interface show interface`, but nothing in CMD says who or what disabled the adapter, and `ipconfig` and `route print` hide a disabled adapter instead of listing it, so the missing adapter has to be noticed by its absence. The second Windows fault (wrong mask) was visible only by reading the whole `ipconfig /all` output line by line, while on Linux the configuration is a short text file that can be searched.

---

## 4. Evidence

Every file in `evidence/` starts with a line `# PROVES: …` that says what it proves. All outputs are text copied from the machines; Linux files were copied from the VM with `scp` unchanged except for that first line. Click a file name to open it.

### Ubuntu
| File | What it proves |
| :--- | :--- |
| [`linux-before-fault.txt`](evidence/linux-before-fault.txt) | The original configuration worked (captured afterwards from the snapshot taken before the fault script; labelled in its first line). |
| [`linux-ip-link.txt`](evidence/linux-ip-link.txt) | `ens33` is `DOWN` without the `UP` flag. |
| [`linux-ip-addr.txt`](evidence/linux-ip-addr.txt) | `ens33` has no IPv4 address. |
| [`linux-ip-addr-after-up.txt`](evidence/linux-ip-addr-after-up.txt) | The temporary fix `ip link set up` did not hold (dead end). |
| [`linux-journal-after-up.txt`](evidence/linux-journal-after-up.txt) | `systemd-networkd` forces the link down: `Activation policy is "always-down"`. |
| [`linux-grep-activation.txt`](evidence/linux-grep-activation.txt) | The source: `activation-mode: off` in netplan → `ActivationPolicy=always-down`. |
| [`linux-netplan-before.txt`](evidence/linux-netplan-before.txt) · [`linux-netplan-after.txt`](evidence/linux-netplan-after.txt) | The only change made: the line `activation-mode: off` removed. |
| [`linux-ip-addr-fixed.txt`](evidence/linux-ip-addr-fixed.txt) | After `netplan apply`, `ens33` is `UP` with a DHCP address. |
| [`linux-ip-route.txt`](evidence/linux-ip-route.txt) | A default route exists. |
| [`linux-ping-gateway.txt`](evidence/linux-ping-gateway.txt) · [`linux-ping-internet.txt`](evidence/linux-ping-internet.txt) | Gateway and `8.8.8.8` answer, 0% loss. |
| [`linux-resolvectl.txt`](evidence/linux-resolvectl.txt) · [`linux-getent.txt`](evidence/linux-getent.txt) · [`linux-ping-name.txt`](evidence/linux-ping-name.txt) | DNS works; names resolve. |
| [`linux-hosts.txt`](evidence/linux-hosts.txt) · [`linux-ufw.txt`](evidence/linux-ufw.txt) | No local name override; the firewall is inactive and was not touched. |
| [`linux-after-reboot-addr.txt`](evidence/linux-after-reboot-addr.txt) | After reboot the card is up by itself with address and default route. |
| [`linux-after-reboot-ping.txt`](evidence/linux-after-reboot-ping.txt) | After reboot the gateway and `8.8.8.8` answer, 0% loss. |
| [`linux-after-reboot-dns.txt`](evidence/linux-after-reboot-dns.txt) | After reboot `google.com` resolves and answers, 0% loss. |

### Windows
| File | What it proves |
| :--- | :--- |
| [`win-ping-internet-before.txt`](evidence/win-ping-internet-before.txt) · [`win-dns-before.txt`](evidence/win-dns-before.txt) | The internet and DNS through NAT worked while the fault was present (the ticket's wording was wrong). |
| [`win-interfaces-before.txt`](evidence/win-interfaces-before.txt) | Fault 1: `Ethernet 2` is `Disabled`. |
| [`win-ipconfig-before.txt`](evidence/win-ipconfig-before.txt) · [`win-route-before.txt`](evidence/win-route-before.txt) | While broken there was no Host-Only address and no `192.168.56.x` route. |
| [`win-ping-hostonly-before.txt`](evidence/win-ping-hostonly-before.txt) | Dead end: the ping to `192.168.56.1` answers through NAT even while the adapter is off. |
| [`win-netview-before.txt`](evidence/win-netview-before.txt) | Dead end: `System error 5` is an authorisation error, not a network error. |
| [`win-interfaces-fixed.txt`](evidence/win-interfaces-fixed.txt) | Right after the first fix `Ethernet 2` is enabled. |
| [`win-ipconfig-fixed.txt`](evidence/win-ipconfig-fixed.txt) · [`win-route-fixed.txt`](evidence/win-route-fixed.txt) | Fault 2: static address, mask `255.255.255.252` (/30), and no route to `192.168.56.1`. |
| [`win-interfaces-after-reboot.txt`](evidence/win-interfaces-after-reboot.txt) | After the first reboot both adapters are still `Enabled`/`Connected`. |
| [`win-ipconfig-after-reboot.txt`](evidence/win-ipconfig-after-reboot.txt) · [`win-route-after-reboot.txt`](evidence/win-route-after-reboot.txt) | After the second fix and a reboot: DHCP on, mask `255.255.255.0`, `192.168.56.0/24` route present. |
| [`win-ping-hostonly-after-reboot.txt`](evidence/win-ping-hostonly-after-reboot.txt) · [`win-ping-internet-after-reboot.txt`](evidence/win-ping-internet-after-reboot.txt) · [`win-dns-after-reboot.txt`](evidence/win-dns-after-reboot.txt) | After reboot `192.168.56.1`, `8.8.8.8` and `google.com` answer with 0% loss. |

**Baseline note.** For Ubuntu the "it was working on Friday" evidence is [`linux-before-fault.txt`](evidence/linux-before-fault.txt). For Windows no output was saved before the fault script ran; the two earliest files ([`win-ping-internet-before.txt`](evidence/win-ping-internet-before.txt), [`win-dns-before.txt`](evidence/win-dns-before.txt)) were taken while the fault was present and show that the internet itself was never broken.

---

## 5. What I would do differently

- **Ubuntu (Tamerlan):** I lost about 3 minutes on a dead end because I ran `ip link set ens33 up` and judged only by the result, without asking why a successful command had no effect. Next time, when a command succeeds but nothing changes, I would open `journalctl` straight away instead of repeating it. I also did not save a "before" output before the fault script ran, so the baseline had to be rebuilt afterwards from the pre-fault snapshot; next time I would run and save it first.
- **Windows (Daler):** testing the internet first and then pinging `192.168.56.1` misled us: the ping answered through NAT even while the Host-Only adapter was disabled, and it kept answering through NAT after the first fix, which hid the second fault. Next time we would check every adapter at the link layer first (`netsh interface show interface`), read the whole `ipconfig /all` output including the mask and `DHCP Enabled`, and never use a ping to the host as proof of a Host-Only fix without also checking that the adapter has an on-link route for it. We would also save the baseline before the fault script runs.
