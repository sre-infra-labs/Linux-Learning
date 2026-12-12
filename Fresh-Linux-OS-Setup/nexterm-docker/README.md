# Deploy nexterm inside docker in lab-network

- https://github.com/gnmyt/Nexterm

Nexterm runs as the `nexterm/aio` image (server, web client and engine in one container). It is attached to the existing `lab-network` Docker network.

## Files

- `compose.yml`: the Nexterm service, the `lab-network` link, the persistent volume and the host entries.
- `.env.example`: settings to copy to `.env`. `.env` holds the encryption key, so it is not committed.

## Deploy

Run these commands from this `nexterm/` directory.

```bash
cp .env.example .env
openssl rand -hex 32                  # copy the output
nano .env                             # paste it as ENCRYPTION_KEY, then save
docker compose up -d
docker compose ps
docker compose logs -f nexterm
```

Open `http://<ryzen9-lan-ip>:6989`. The first visitor creates the admin account.

Keep a copy of `ENCRYPTION_KEY` somewhere safe. Without it, the saved passwords, SSH keys and passphrases in the data volume cannot be decrypted.

## Hosts in the container

The container needs to reach `ryzen9`, which is the host's address on `lab-network` (`172.18.0.1`). The entry is set in `compose.yml`:

```yaml
extra_hosts:
  - "ryzen9:172.18.0.1"
```

To add more hosts, add a line under `extra_hosts` in `compose.yml`, then run:

```bash
docker compose up -d
```

Don't add entries to `/etc/hosts` inside the running container. Docker rewrites that file when the container starts, so those entries would disappear after a restart or reboot.

## Persistent data

Nexterm's data is kept in the named volume `nexterm-data`, mounted at `/app/data`. It holds the database, logs and settings. It survives restarts, `docker compose down` and image upgrades.

Only `docker compose down -v` deletes it.

Backup:

```bash
docker run --rm -v nexterm_nexterm-data:/data -v "$PWD":/backup alpine \
  tar czf /backup/nexterm-data.tgz -C /data .
```

The volume name includes the folder name, `nexterm`. Check the name with `docker volume ls`.

## Restart policy and port

- `RESTART_POLICY` in `.env` sets the restart behaviour (`unless-stopped` by default).
- `NEXTERM_PORT` sets the host port. Change it, then run `docker compose up -d`.
- `NEXTERM_BIND` sets the host address to publish on. Use the LAN IP to limit it.

## Upgrade

```bash
docker compose pull && docker compose up -d
```

Nexterm is in beta. Pin `NEXTERM_VERSION` to a tag you have tested before upgrading.

## Firewall

Docker publishes ports through its own iptables rules, and ufw does not filter them. Restrict access by binding to the LAN IP (`NEXTERM_BIND`), or by adding a rule in Docker's `DOCKER-USER` chain. The same options are described in the `headlamp-docker` README in the Kubernetes-Learning repository.
