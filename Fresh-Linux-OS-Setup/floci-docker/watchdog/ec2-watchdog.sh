#!/bin/sh
# floci ec2-watchdog. Mounted read-only into the ec2-watchdog container (see docker-compose.yml).
#
# 1. Restarts stopped floci-aws-(ec2|rds)-* containers every 30 s (original behaviour).
# 2. Runs /usr/local/sbin/floci-autostart.sh inside each such container that has it
#    (sshd and PostgreSQL inside the EC2 containers), when:
#      a) a matching container starts (docker "start" event, covers watchdog restarts too)
#      b) this watchdog container starts
#      c) every AUTOSTART_EVERY seconds (30 minutes)

PATTERN='^floci-aws-(ec2|rds)-'
AUTOSTART=/usr/local/sbin/floci-autostart.sh
CHECK_EVERY=30          # seconds between restart passes
AUTOSTART_EVERY=1800    # seconds between timer-driven autostart passes

log() {
  echo "$(date -Iseconds) $*"
}

is_running() {
  [ "$(docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null)" = "true" ]
}

# Starts each stopped matching container (same logic as before).
restart_stopped() {
  docker ps -a --filter "name=$PATTERN" --format '{{.Names}} {{.State}}' |
  while read -r c state; do
    case "$state" in
      running|restarting|paused) ;;
      *) log "$c is $state, starting"
         docker start "$c" >/dev/null || log "failed to start $c" ;;
    esac
  done
}

# Runs the autostart script in one container, if that container has it.
# Containers without the script (RDS backends, port-forwarders) are skipped silently.
run_autostart() {
  c=$1
  reason=$2

  is_running "$c" || return 0
  docker exec "$c" sh -c "[ -x $AUTOSTART ]" >/dev/null 2>&1 || return 0

  out=$(docker exec "$c" "$AUTOSTART" 2>&1 < /dev/null)
  rc=$?
  if [ $rc -eq 0 ]; then
    log "$c: autostart ok ($reason)"
  else
    log "$c: autostart FAILED with exit $rc ($reason)"
  fi
  echo "$out" | sed "s/^/$c: /"
}

# Runs the autostart script in every running matching container.
autostart_all() {
  reason=$1
  docker ps --filter "name=$PATTERN" --filter status=running --format '{{.Names}}' |
  while read -r c; do
    run_autostart "$c" "$reason" < /dev/null
  done
}

# Trigger a): watch for container start events. docker events does not replay past events,
# so the loop restarts the watcher if it ever exits.
watch_starts() {
  while true; do
    docker events --filter type=container --filter event=start \
      --format '{{.Actor.Attributes.name}}' |
    while read -r name; do
      case "$name" in
        floci-aws-ec2-*|floci-aws-rds-*) ;;
        *) continue ;;
      esac
      # The start event can arrive before the container's shell is ready: wait up to 20 s.
      i=0
      until docker exec "$name" true >/dev/null 2>&1 || [ $i -ge 20 ]; do
        sleep 1
        i=$((i + 1))
      done
      run_autostart "$name" "container start" < /dev/null
    done
    log "docker events watcher exited, restarting in 5 s"
    sleep 5
  done
}

log "ec2-watchdog: start (restart every ${CHECK_EVERY}s, autostart every ${AUTOSTART_EVERY}s)"

# Trigger a) runs in the background.
watch_starts &

# Trigger b): on watchdog start, bring up stopped containers, then autostart all running ones.
restart_stopped
autostart_all "watchdog start"
last_autostart=$(date +%s)

# Main loop: restart stopped containers, and trigger c) every AUTOSTART_EVERY seconds.
while true; do
  sleep "$CHECK_EVERY"
  restart_stopped
  now=$(date +%s)
  if [ $((now - last_autostart)) -ge "$AUTOSTART_EVERY" ]; then
    autostart_all "30-minute timer"
    last_autostart=$now
  fi
done
