# easy-local-fw

Small outbound firewall profile switcher for Linux using `iptables` and `ip6tables`.

## What it does

- `firewall.sh` applies one profile: `strict`, `maintenance`, or `open`
- `99-firewall-maintenance` (optional) lets `apt` use `maintenance` during updates, then returns to `strict`

This project manages outbound (`OUTPUT`) policy only.

## Profiles

- `strict`: `OUTPUT DROP` + loopback, established traffic, DNS, ICMP, WireGuard (`51820/udp`), and `10.0.0.0/8`
- `maintenance`: same as `strict` + web access (`80/tcp`, `443/tcp`)
- `open`: everything `ACCEPT` (IPv4 + IPv6)

## Install

```bash
sudo install -m 0755 firewall.sh /usr/local/bin/firewall.sh
sudo install -m 0644 99-firewall-maintenance /etc/apt/apt.conf.d/99-firewall-maintenance  # optional
sudo /usr/local/bin/firewall.sh strict
```

## Use

```bash
sudo /usr/local/bin/firewall.sh strict
sudo /usr/local/bin/firewall.sh maintenance
sudo /usr/local/bin/firewall.sh open
```

## Check

```bash
sudo iptables -L OUTPUT -n -v
sudo ip6tables -L OUTPUT -n -v
```

Expected:
- `strict` / `maintenance` -> `OUTPUT` policy `DROP`
- `open` -> `OUTPUT` policy `ACCEPT`

## Notes

- Run as root.
- Rules are flushed and reapplied on each run.
- Not persistent across reboot unless you add your own startup/persistence method.
