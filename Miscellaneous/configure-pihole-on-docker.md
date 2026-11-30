# Configure Pi-hole on Docker (Ryzen 9 host)

Run Pi-hole in a Docker container on the host, while still serving DNS to every device on the home network (TV, phones, laptops, etc.).

---

## How it works

- Pi-hole runs as a container and listens on **port 53** (DNS) and **port 80/443** (web UI).
- Docker publishes those ports on the **host's LAN IP**, so other devices can send DNS queries to the host.
- The router (or each device) is pointed at the host's IP as its DNS server.
- Pi-hole blocks ad/tracker domains and forwards everything else to upstream DNS.

---

## Prerequisites

- Ubuntu/Debian host (Ryzen 9) with Docker and Docker Compose installed
- Admin (`sudo`) access on the host and the router
- A free static LAN IP for the host (example used below: `192.168.1.202`)
- Gateway/router at `192.168.1.1`

Check Docker:

```bash
docker --version
docker compose version
```

---

## Step 1 — Give the host a static IP

Pi-hole must always be at the same address, so give the host a fixed IP with NetworkManager. See `Fundamentals/network-configuration-persistent-networking.sh` for the basics.

Find the connection name and interface:

```bash
nmcli connection show
ip -br addr
```

Set a static IP, gateway, and a public DNS server. Use a public resolver here, not `127.0.0.1`, because Pi-hole isn't running yet and the host would lose name resolution:

```bash
sudo nmcli con modify "<connection-name>" \
  ipv4.method manual \
  ipv4.addresses 192.168.1.202/24 \
  ipv4.gateway 192.168.1.1 \
  ipv4.dns "1.1.1.1 9.9.9.9" \
  ipv4.ignore-auto-dns yes

sudo nmcli con down "<connection-name>" && sudo nmcli con up "<connection-name>"
```

Verify:

```bash
ip -br addr show <interface>
ping -c 3 192.168.1.1
```

> Tip: a DHCP reservation on the router for the host's MAC address also works, and is simpler if you prefer to keep DHCP.

---

## Step 2 — Free port 53 on Ubuntu/Debian

On Ubuntu, `systemd-resolved` runs a stub DNS listener on port 53 that blocks Pi-hole. Check first:

```bash
sudo ss -tulpn | grep ':53 '
```

If `systemd-resolved` is listed, disable the stub listener:

```bash
sudo mkdir -p /etc/systemd/resolved.conf.d
sudo tee /etc/systemd/resolved.conf.d/pihole.conf >/dev/null <<'EOF'
[Resolve]
DNSStubListener=no
EOF

sudo systemctl restart systemd-resolved
```

Fix the host's own `/etc/resolv.conf` so the host can still resolve names:

```bash
sudo ln -sf /run/systemd/resolve/resolv.conf /etc/resolv.conf
```

Confirm port 53 is free:

```bash
sudo ss -tulpn | grep ':53 '   # should be empty before starting Pi-hole
```

---

## Step 3 — Create the Pi-hole Compose file

Create a project directory:

```bash
mkdir -p ~/pihole && cd ~/pihole
```

Create `docker-compose.yml`:

```yaml
services:
  pihole:
    image: pihole/pihole:latest
    container_name: pihole
    restart: unless-stopped
    environment:
      TZ: "Asia/Kolkata"                      # placeholder: set your own timezone (e.g. America/New_York)
      FTLCONF_webserver_api_password: "CHANGE_ME"   # web UI password
      FTLCONF_dns_listeningMode: "all"        # accept queries from the LAN
      FTLCONF_dns_upstreams: "1.1.1.1;9.9.9.9"      # upstream resolvers
    ports:
      - "53:53/tcp"
      - "53:53/udp"
      - "80:80/tcp"          # web UI (http://192.168.1.202/admin)
    volumes:
      - ./etc-pihole:/etc/pihole
      - ./etc-dnsmasq.d:/etc/dnsmasq.d
    cap_add:
      - NET_ADMIN            # needed for DHCP/network features; harmless otherwise
```

Notes:

- Replace `CHANGE_ME` with a real password, and don't commit it to git.
- Environment variable names differ between Pi-hole major versions. The `FTLCONF_*` names above are for Pi-hole v6. For v5, use `WEBPASSWORD`, `DNS1`, `DNS2`, and `ServerIP`. Check the image's documentation if the container doesn't pick up settings.
- The `53:53` mapping binds to all host interfaces. To limit it to the LAN IP only, use `"192.168.1.202:53:53/udp"` and similar.

---

## Step 4 — Start Pi-hole and verify

```bash
cd ~/pihole
docker compose up -d
docker compose ps
docker compose logs -f pihole     # Ctrl+C to exit
```

Check that the container answers DNS on the host's LAN IP:

```bash
# From the host
dig @192.168.1.202 google.com +short

# Should return 0.0.0.0 (blocked by Pi-hole's default blocklist)
dig @192.168.1.202 doubleclick.net +short
```

Open the admin UI from a browser on your network: `http://192.168.1.202/admin`

---

## Step 5 — Point the network at Pi-hole

### Option A (recommended): set DNS on the router

Set the router's DHCP DNS server to `192.168.1.202`. Every device that gets a DHCP lease (including the TV) will use Pi-hole automatically.

- Renew DHCP on clients afterwards (reconnect Wi-Fi, or reboot the device).
- Optional: set the host's DNS to `127.0.0.1` (via `nmcli` as in Step 1) once Pi-hole is running, so the host also uses Pi-hole. Keep a public resolver as a fallback if you do.

### Option B: set DNS per device

- **TV:** Settings → Network → (Wi-Fi/Ethernet) → IP settings → DNS → Manual → `192.168.1.202`
- **Phone/laptop:** set the DNS server in the Wi-Fi network settings.

---

## Step 6 — Verify from a client (e.g. the TV or a laptop)

- Browse a site and check the Pi-hole dashboard: queries should appear in the log.
- Check the device's DNS in use:

```bash
# On a Linux client
resolvectl status | grep 'DNS Servers'
```

- On the Pi-hole dashboard, the client should show its own IP (see gotchas below for a caveat).

---

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `docker compose up` fails with "port is already allocated" on 53 | `systemd-resolved` still on port 53 | Redo Step 2, then `docker compose up -d` |
| Container runs but `dig @192.168.1.202` times out | Firewall (`ufw`) blocking 53 | `sudo ufw allow 53/tcp` and `sudo ufw allow 53/udp` |
| Web UI loads but no queries appear | Clients not using Pi-hole yet | Check router DHCP DNS or device DNS (Step 5) |
| Some sites don't load after switching | Blocklist too aggressive | Whitelist the domain in the admin UI |
| TV still shows ads | TV uses hardcoded DNS (e.g. `8.8.8.8`) or DNS-over-HTTPS | Set DNS on the TV directly, or block outbound 53 to other resolvers at the router |
| Whole network loses internet when host is down | Host is the only DNS server | Add a second DNS server (router, or another Pi-hole) to clients |

Useful commands:

```bash
docker compose logs --tail=100 pihole
docker exec -it pihole pihole status
docker exec -it pihole pihole -up        # update Pi-hole (v6 may use: pihole updatePihole)
```

---

## Gotchas

- **Client names in the dashboard:** with bridge networking, Docker NAT hides real client IPs, so per-device stats and rules are inaccurate. For real client IPs, use `network_mode: host` (Linux only; then remove the `ports:` section) or a macvlan network.
- **Single point of failure:** when the host is off, devices lose DNS. Keep the host running, or add a fallback DNS server.
- **Secure DNS:** browsers with DNS-over-HTTPS may bypass Pi-hole. Disable "Secure DNS" in the browser settings if you need Pi-hole to apply to that browser.
- **Updates:** `docker compose pull && docker compose up -d` updates the container. Config and blocklists persist in the `./etc-pihole` volume.

---

## Rollback

To stop Pi-hole and restore normal DNS:

```bash
cd ~/pihole
docker compose down

# Restore systemd-resolved stub listener (undo Step 2)
sudo rm -f /etc/systemd/resolved.conf.d/pihole.conf
sudo systemctl restart systemd-resolved
sudo ln -sf ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

Then set the router's DHCP DNS (or device DNS) back to the router or a public resolver.

---

## References

- Pi-hole Docker image: https://github.com/pi-hole/docker-pi-hole
- Pi-hole documentation: https://docs.pi-hole.net
- Related note: `Fundamentals/network-configuration-persistent-networking.sh`
