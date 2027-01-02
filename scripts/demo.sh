#!/usr/bin/env bash
# One-command Smart Shopping demo: every service (with the online shop), the M-Pesa simulator and simulated shelf sensors,
# with demo products loaded. Needs only Docker. Walkthrough: docs/demo-walkthrough.md
#
#   ./scripts/demo.sh                   start (first run sets up .env and prints the staff password)
#   ./scripts/demo.sh --tier standard   switch to the standard tier: no shelf sensors (docs/tiers.md), then start
#   ./scripts/demo.sh --tier smart      switch back to smart shelves (simulated sensors), then start
#   ./scripts/demo.sh --mode airport    an airport shop: Scan & Go asks for a boarding pass (docs/demo-walkthrough.md)
#   ./scripts/demo.sh --mode shop       back to an ordinary shop
#   ./scripts/demo.sh --reset           wipe all demo data and start fresh
#   ./scripts/demo.sh --stop            stop the demo (data is kept)
set -euo pipefail
# Git Bash on Windows rewrites arguments that start with / into Windows paths, which breaks paths inside the
# containers (/tmp/..., /etc/caddy/...). Turn that off; it does nothing on Linux or macOS.
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'
cd "$(dirname "$0")/.."

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }

command -v docker >/dev/null || { echo "Docker is not installed. Get Docker Desktop: https://docs.docker.com/get-docker/"; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker is installed but not running. Start Docker Desktop and try again."; exit 1; }

usage() { echo "Usage: $0 [--tier standard|smart | --mode shop|airport | --reset | --stop]"; exit 1; }
tier=""; mode=""
case "${1:-}" in
  --stop)  docker compose --profile demo --profile shelf-sim stop; exit 0 ;;
  --reset)
    say "Wiping demo data (products, stock, sales, payments)..."
    docker compose --profile demo --profile shelf-sim down -v ;;
  --tier)
    tier="${2:-}"
    [ "$tier" = standard ] || [ "$tier" = smart ] || usage ;;
  --mode)
    mode="${2:-}"
    [ "$mode" = shop ] || [ "$mode" = airport ] || usage ;;
  "") ;;
  *) usage ;;
esac

if [ ! -f .env ]; then
  say "First run: creating .env in demo mode"
  secret="$(od -An -tx1 -N24 /dev/urandom | tr -d ' \n')"
  db_password="$(od -An -tx1 -N24 /dev/urandom | tr -d ' \n')"
  sed -e "s|^CALLBACK_SECRET=.*|CALLBACK_SECRET=${secret}|" \
      -e "s|^DB_PASSWORD=.*|DB_PASSWORD=${db_password}|" \
      -e "s|^STORE_NAME=.*|STORE_NAME=Smart Shopping Demo Store|" \
      .env.example > .env
  chmod 600 .env
fi

if [ ! -f .demo-logins ]; then
  say "Creating demo logins: 'manager' (prices, counts), 'staff' (restock, exit check) and 'rider' (deliveries)"
  : > .demo-logins
  for login in manager staff rider; do
    pw="$(od -An -tx1 -N6 /dev/urandom | tr -d ' \n')"
    if ./scripts/staff.sh list | grep -q "^$login "; then
      ./scripts/staff.sh password "$login" --password "$pw"
    else
      case "$login" in
        manager) ./scripts/staff.sh add manager --manager --password "$pw" ;;
        rider) ./scripts/staff.sh add rider --rider --password "$pw" ;;
        *) ./scripts/staff.sh add staff --password "$pw" ;;
      esac
    fi
    echo "$login $pw" >> .demo-logins
  done
  chmod 600 .demo-logins
fi
if ! grep -q '^rider ' .demo-logins; then  # logins made before riders existed
  pw="$(od -An -tx1 -N6 /dev/urandom | tr -d ' \n')"
  if ./scripts/staff.sh list | grep -q "^rider "; then ./scripts/staff.sh password rider --password "$pw"
  else ./scripts/staff.sh add rider --rider --password "$pw"; fi
  echo "rider $pw" >> .demo-logins
fi
if ! grep -q '^DB_PASSWORD=.' .env; then  # .env from before the shared database
  grep -q '^DB_PASSWORD=' .env || echo 'DB_PASSWORD=' >> .env
  sed -i.bak "s|^DB_PASSWORD=.*|DB_PASSWORD=$(od -An -tx1 -N24 /dev/urandom | tr -d ' \n')|" .env && rm -f .env.bak
fi
set_env() {  # set_env NAME VALUE: replace the line, or add it
  if grep -q "^$1=" .env; then sed -i.bak "s|^$1=.*|$1=$2|" .env && rm -f .env.bak; else echo "$1=$2" >> .env; fi
}
if grep -q '^COMPOSE_PROFILES=demo' .env; then
  grep -q '^CARD_PROVIDER=' .env || echo 'CARD_PROVIDER=simulator' >> .env  # .env from before card payments
  grep -q '^SMS_PROVIDER=' .env || echo 'SMS_PROVIDER=simulator' >> .env  # .env from before texts
  # A demo pays from one number again and again, and shows spending points straight after joining.
  grep -q '^STK_LIMIT_PER_PHONE=.' .env || set_env STK_LIMIT_PER_PHONE 20
  grep -q '^LOYALTY_WELCOME_POINTS=.' .env || set_env LOYALTY_WELCOME_POINTS 150
  grep -q '^STORE_MODE=' .env || set_env STORE_MODE shop  # .env from before airport mode
  if ! grep -q '^STORE_TIER=' .env; then  # .env from before tiers: it had the simulated shelves
    set_env STORE_TIER smart
    set_env COMPOSE_PROFILES demo,shelf-sim
  fi
  if [ -n "$tier" ]; then
    set_env STORE_TIER "$tier"
    if [ "$tier" = smart ]; then set_env COMPOSE_PROFILES demo,shelf-sim
    else set_env COMPOSE_PROFILES demo; docker compose --profile shelf-sim stop shelf_sim >/dev/null 2>&1 || true
    fi
  fi
  if [ "$mode" = airport ]; then  # Jomo Kenyatta International, with a demo departures board
    set_env STORE_MODE airport; set_env AIRPORT_CODE NBO; set_env FLIGHTS_FILE scan_and_go/demo_flights.json
  elif [ "$mode" = shop ]; then
    set_env STORE_MODE shop
  fi
else
  echo "Note: .env is not in demo mode (COMPOSE_PROFILES=demo); the simulators won't start."
  [ -z "$tier$mode" ] || { echo "Change the tier or store type of a real store with ./scripts/configure.sh"; exit 1; }
fi
# A missing line is fine (the defaults apply); without '|| true' the script would stop here without a word.
tier="$(grep '^STORE_TIER=' .env | tail -n 1 | cut -d= -f2 || true)"
mode="$(grep '^STORE_MODE=' .env | tail -n 1 | cut -d= -f2 || true)"

say "Building and starting the services (the first build takes a few minutes)..."
docker compose up -d --build

say "Waiting for the services..."
for _ in $(seq 1 60); do
  curl -fs -o /dev/null http://localhost/shop/ && break
  sleep 2
done
curl -fs -o /dev/null http://localhost/shop/ || { echo "The site didn't come up. Check: docker compose ps; docker compose logs"; exit 1; }

say "Loading demo products, prices and stock..."
docker compose cp scripts/seed_demo.py inventory:/tmp/seed_demo.py >/dev/null
docker compose cp services/shelf/config.example.json inventory:/tmp/catalogue.json >/dev/null
docker compose exec -T inventory python /tmp/seed_demo.py --url http://localhost:8010 --catalogue /tmp/catalogue.json

lan_ip="$( (hostname -I 2>/dev/null || ipconfig getifaddr en0 2>/dev/null || true) | awk '{print $1}')"
manager_pw="$(awk '$1=="manager"{print $2}' .demo-logins 2>/dev/null)"
staff_pw="$(awk '$1=="staff"{print $2}' .demo-logins 2>/dev/null)"
rider_pw="$(awk '$1=="rider"{print $2}' .demo-logins 2>/dev/null)"
say "Demo is running"
cat <<EOF
  Store dashboard   http://localhost/dashboard/
                    manager / ${manager_pw:-?}   (can change prices and correct counts)
                    staff   / ${staff_pw:-?}   (can restock and do exit checks)
  Scan & Go         http://localhost/shop/${lan_ip:+     on a phone on the same Wi-Fi: http://${lan_ip}/shop/}
  Online shop       http://localhost/store/${lan_ip:+    on a phone on the same Wi-Fi: http://${lan_ip}/store/}
  Rider app         http://localhost/rider/${lan_ip:+    on a phone on the same Wi-Fi: http://${lan_ip}/rider/}
                    rider   / ${rider_pw:-?}

  M-Pesa simulator: any phone number pays after 3 s; ending 000 cancels; ending 111 fails.
  Card simulator:   4084 0840 8408 4081 pays; 4000 0000 0000 0002 is declined.
$(if [ "$tier" = standard ]; then
  echo "  Tier: standard (no shelf sensors). Stock comes from barcodes and counts.  Smart shelves: ./scripts/demo.sh --tier smart"
else
  echo "  Tier: smart shelves. Sensors are simulated: new shelf activity every few seconds.  Without: ./scripts/demo.sh --tier standard"
fi)
$(if [ "$mode" = airport ]; then
  echo "  Airport mode (NBO): Scan & Go asks for a boarding pass. Type a flight instead: KQ 100 to LHR, ET 309 to ADD."
  echo "                      The exit check shows each traveller's flight.  Ordinary shop: ./scripts/demo.sh --mode shop"
fi)
  Barcodes to type in Scan & Go: 6161000000040 (milk), 6161000000026 (sugar), 6161000000064 (bread)

  Walkthrough:  docs/demo-walkthrough.md
  Stop:         ./scripts/demo.sh --stop       Fresh start:  ./scripts/demo.sh --reset
EOF
