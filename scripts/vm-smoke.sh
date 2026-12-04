#!/usr/bin/env bash
# Runs inside a Debian, Ubuntu, Rocky Linux or AlmaLinux machine, as a normal user with passwordless sudo,
# next to install.sh (the published installer), expected.env (the pins of that
# release, from components.lock) and nothing else. It installs the way the
# README says and then asks the questions install-check.yml asks of a fresh
# Ubuntu: it is the system EXPECT_ID and EXPECT_VERSION_ID name, the services are up and are this release, the dashboard answers on
# both ports, a first user can sign in, loopback alone is not a service.
# On Rocky Linux and AlmaLinux (dnf, no apt-get: the reduced box, firewalld already
# running) it asks other questions where Debian's are about Docker's packages: the
# core refuses System packages and the OS upgrade there, SELinux is still enforcing,
# smb.service runs, every firewall rule is on the running and the permanent
# configuration, a guest share takes a file over SMB, an app writes through its
# volume, the installer run again changes nothing and leaves 443 closed, and
# SELinux logged no denial.
set -euo pipefail

. /etc/os-release
echo "os: ${PRETTY_NAME} (VERSION_ID=${VERSION_ID})"
# the family: dnf and no apt-get
rhel=false
if command -v dnf >/dev/null && ! command -v apt-get >/dev/null; then rhel=true; fi
test "${ID}" = "${EXPECT_ID}"
if ${rhel}; then
  # Rocky and Alma report "9.5", the pin says "9"
  [ "${VERSION_ID}" = "${EXPECT_VERSION_ID}" ] || [ "${VERSION_ID%%.*}" = "${EXPECT_VERSION_ID}" ]
else
  test "${VERSION_ID}" = "${EXPECT_VERSION_ID}"
fi

set -a
. ./expected.env
set +a

# INSTALLER_ARGS is unquoted on purpose: a list of options, empty for most systems
# shellcheck disable=SC2086
sudo -E bash install.sh --no-telemetry ${INSTALLER_ARGS:-} 2>&1 | tee install.log
test "${PIPESTATUS[0]}" -eq 0

# only for the questions below; the installer ran without them
if ${rhel}; then
  # only what is missing: curl is often curl-minimal already, and asking dnf for curl then conflicts
  pkgs=()
  command -v curl >/dev/null || pkgs+=(curl)
  command -v jq >/dev/null || pkgs+=(jq)
  command -v openssl >/dev/null || pkgs+=(openssl)
  command -v smbclient >/dev/null || pkgs+=(samba-client)
  command -v ausearch >/dev/null || pkgs+=(audit)
  if [ "${#pkgs[@]}" -gt 0 ]; then sudo dnf install -y -q "${pkgs[@]}" >/dev/null; fi
else
  sudo apt-get install -y -qq curl jq openssl >/dev/null
fi

echo "docker $(sudo docker version --format '{{.Server.Version}}'), storage driver $(sudo docker info --format '{{.Driver}}')"

# a derivative gets Docker from Docker's repository for its Ubuntu base, not get.docker.com
if [ "${EXPECT_ID:-}" = linuxmint ]; then
  # not piped into grep -q: it leaves on the first match and pipefail takes apt-cache's SIGPIPE (141) for a failure
  policy="$(apt-cache policy docker-ce)"
  grep -q 'download.docker.com/linux/ubuntu noble' <<<"${policy}"
fi

for unit in casaos-gateway casaos-message-bus casaos-user-service casaos-local-storage casaos-app-management rclone casaos; do
  state="$(systemctl is-active "${unit}.service" || true)"
  echo "${unit}: ${state}"
  test "${state}" = active
done
marker="$(cat /var/lib/casaos/fork-release)"
echo "fork-release marker: ${marker}"
test "${marker}" = "${CASAOS_RELEASE_TAG}"
core="$(casaos -v)"
echo "casaos -v: ${core}"
test "${core}" = "${CASAOS_TAG}"
version="$(rclone --version | sed -n 1p)"
echo "rclone: ${version}"
test "${version}" = "rclone ${RCLONE_TAG}"

# tailscale, for the Fleet over a relay: here when the installer says so, never running
if grep -q 'tailscale installed; tailscaled is stopped and disabled' install.log; then
  echo "tailscale: $(tailscale version | sed -n 1p)"
fi
state="$(systemctl is-active tailscaled.service || true)"
enabled="$(systemctl is-enabled tailscaled.service 2>/dev/null || true)"
echo "tailscaled: ${state}, ${enabled:-no unit}"
test "${state}" = inactive
test "${enabled}" != enabled

if grep -n 'Job for' install.log; then
  echo 'a service failed its first start'
  exit 1
fi
echo 'no first-start failure in the install log'

port="$(sudo sed -nE 's/^[[:space:]]*HttpPort[[:space:]]*=[[:space:]]*([0-9]+).*/\1/p' /etc/casaos/gateway.ini | sed -n 1p)"
port="${port:-80}"
url="http://127.0.0.1:${port}"
echo "dashboard: ${url}"
code=000
for _ in $(seq 1 30); do
  code="$(curl -s -o /dev/null -w '%{http_code}' "${url}/" || true)"
  [ "${code}" = 200 ] && break
  sleep 2
done
echo "dashboard answers: ${code}"
test "${code}" = 200

for _ in $(seq 1 20); do
  curl -k -fsS -o /dev/null https://127.0.0.1:443/ && break
  sleep 3
done
curl -k -fsS https://127.0.0.1:443/ping | grep pong >/dev/null
echo 'https on 443 answers'

key="$(curl -fsS "${url}/v1/users/status" | jq -r '.data.key')"
test -n "${key}" && test "${key}" != null
curl -fsS -X POST "${url}/v1/users/register" -H 'content-type: application/json' \
  -d "{\"username\":\"smoke\",\"password\":\"Smoke-test-1\",\"key\":\"${key}\"}" >/dev/null
token="$(curl -fsS -X POST "${url}/v1/users/login" -H 'content-type: application/json' \
  -d '{"username":"smoke","password":"Smoke-test-1"}' | jq -r '.data.token.access_token')"
test -n "${token}" && test "${token}" != null
echo 'first user registered and signed in'

for path in /v2/app_management/compose /v1/users/current /v1/storage; do
  code="$(curl -s -o /dev/null -w '%{http_code}' "${url}${path}")"
  echo "${path} without a token: ${code}"
  test "${code}" = 401
done
code="$(curl -s -o /dev/null -w '%{http_code}' "${url}/v1/users/current" -H "Authorization: ${token}")"
echo "/v1/users/current with the token: ${code}"
test "${code}" = 200

curl -fsS --max-time 300 "${url}/v1/sys/packages" -H "Authorization: ${token}" >packages.json
if ${rhel}; then
  # the core refuses, in words, what it does not manage there
  jq '.data | {supported, reason}' packages.json
  jq -e '.data.supported == false and (.data.reason | test("Debian-family"))' packages.json
  readiness="$(curl -fsS "${url}/v1/sys/os/readiness" -H "Authorization: ${token}")"
  echo "os readiness: $(jq -c '.data' <<<"${readiness}")"
  jq -e '.data.state == "unsupported"' <<<"${readiness}"
else
jq '.data | {supported, count, docker}' packages.json
jq -e '.data.supported == true' packages.json
jq -e '.data.docker.installed == true and (.data.docker.version | test("^[0-9]"))' packages.json
if jq -r '.data.updates[].name' packages.json | grep -E '^(docker-ce|docker-ce-cli|docker-ce-rootless-extras|containerd\.io|docker-buildx-plugin|docker-compose-plugin|docker-model-plugin|docker\.io|containerd)$'; then
  echo "a package of Docker's is in the list the System packages update installs"
  exit 1
fi
echo 'System packages shows Docker on a line of its own'
fi

if ${rhel}; then
  enforcing="$(getenforce)"
  echo "selinux: ${enforcing}"
  test "${enforcing}" = Enforcing
  booleans="$(getsebool samba_export_all_rw samba_share_fusefs)"
  echo "${booleans}"
  test "$(grep -c -e '--> on$' <<<"${booleans}")" = 2
  for unit in smb firewalld; do
    state="$(systemctl is-active "${unit}.service" || true)"
    echo "${unit}: ${state}"
    test "${state}" = active
  done
  # each rule is on the running firewall and on the permanent configuration, and nothing reloads one into the other
  for query in --query-port="${port}/tcp" --query-port=443/tcp --query-service=samba; do
    running="$(sudo firewall-cmd "${query}" || true)"
    permanent="$(sudo firewall-cmd --permanent "${query}" || true)"
    echo "firewall ${query}: running ${running}, permanent ${permanent}"
    test "${running}" = yes
    test "${permanent}" = yes
  done
  echo "machine-settings: $(sudo stat -c %a /var/lib/casaos/machine-settings)"
  sudo cat /var/lib/casaos/machine-settings
  test "$(sudo stat -c %a /var/lib/casaos/machine-settings)" = 644

  # a guest share: its name is the folder's (route/v1/samba.go: Name = filepath.Base(path))
  sudo mkdir -p /DATA/smoke-share
  sudo chmod 0777 /DATA/smoke-share
  curl -fsS -X POST "${url}/v1/samba/shares" -H "Authorization: ${token}" -H 'content-type: application/json' \
    -d '[{"path":"/DATA/smoke-share","anonymous":true}]' | jq -c '.data'
  share=smoke-share
  echo "share ${share}: put /etc/hostname over SMB as a guest"
  for _ in $(seq 1 10); do
    smbclient -N "//127.0.0.1/${share}" -c 'put /etc/hostname h; ls' && break
    sleep 2
  done
  echo "on the host: $(sudo cat /DATA/smoke-share/h)"
  sudo test -f /DATA/smoke-share/h
  sudo cmp /etc/hostname /DATA/smoke-share/h

  # an app whose volume is under /DATA writes there from inside its container
  sudo mkdir -p /DATA/AppData/smokevol
  cat > smokevol.yml <<'YAML'
name: smokevol
services:
  web:
    image: nginx:alpine
    container_name: smokevol
    volumes:
      - /DATA/AppData/smokevol:/usr/share/nginx/html
x-casaos:
  main: web
  title:
    en_us: Smokevol
YAML
  curl -fsS -X POST "${url}/v2/app_management/compose" \
    -H "Authorization: ${token}" -H 'content-type: application/yaml' \
    --data-binary @smokevol.yml | jq .
  for _ in $(seq 1 60); do
    sudo docker ps --format '{{.Names}} {{.Status}}' | grep '^smokevol Up' >/dev/null && break
    sleep 3
  done
  sudo docker ps --format '{{.Names}} {{.Status}}' | grep '^smokevol Up'
  sudo docker exec smokevol sh -c 'echo ok > /usr/share/nginx/html/probe'
  probe="$(sudo cat /DATA/AppData/smokevol/probe)"
  echo "probe written in the container, read on the host: ${probe}"
  test "${probe}" = ok

  # the installer run again, as an update does: it changes none of the machine settings
  before="$(sudo sha256sum /var/lib/casaos/machine-settings)"
  echo "machine-settings before: ${before}"
  sudo firewall-cmd --permanent --remove-port=443/tcp >/dev/null
  sudo firewall-cmd --remove-port=443/tcp >/dev/null
  # shellcheck disable=SC2086
  sudo -E bash install.sh --no-telemetry ${INSTALLER_ARGS:-} 2>&1 | tee -a install-again.log
  test "${PIPESTATUS[0]}" -eq 0
  for unit in casaos-gateway casaos-message-bus casaos-user-service casaos-local-storage casaos-app-management rclone casaos; do
    state="$(systemctl is-active "${unit}.service" || true)"
    echo "after the second run, ${unit}: ${state}"
    test "${state}" = active
  done
  after="$(sudo sha256sum /var/lib/casaos/machine-settings)"
  echo "machine-settings after: ${after}"
  test "${after}" = "${before}"
  running="$(sudo firewall-cmd --query-port=443/tcp || true)"
  permanent="$(sudo firewall-cmd --permanent --query-port=443/tcp || true)"
  echo "443 closed by hand, after the second run: running ${running}, permanent ${permanent}"
  test "${running}" = no
  test "${permanent}" = no
  # open again: the leg asks the dashboard from outside next
  sudo firewall-cmd --permanent --add-port=443/tcp >/dev/null
  sudo firewall-cmd --add-port=443/tcp >/dev/null

  # no output and a non-zero status is the passing case: ausearch says <no matches>
  denials="$(sudo ausearch -m avc -ts boot 2>&1 || true)"
  echo "selinux denials since boot: ${denials}"
  test "${denials}" = '<no matches>'
fi

echo "${PRETTY_NAME}: all questions answered"
