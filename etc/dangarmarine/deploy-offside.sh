#!/bin/sh
# Redeploy JACL (and so OFFSIDE) from the latest master. Installed on the
# server as /usr/local/sbin/deploy-offside, owned by root, and run with
#   sudo /usr/local/sbin/deploy-offside
# which /etc/sudoers.d/deploy-offside allows without a password:
#   stuart ALL=(root) NOPASSWD: /usr/local/sbin/deploy-offside
# The installed copy is root-owned and NOT run from this checkout on purpose:
# a script a user (or a push to the repo) can change, run as root with no
# password, would be a root escalation. After changing this file, install it:
#   sudo install -o root -g root -m 755 etc/dangarmarine/deploy-offside.sh /usr/local/sbin/deploy-offside
# Leaves OFFSIDE's live data alone ('make install' only copies the repo's
# tracked CSVs, and OFFSIDE's are never committed).
set -e

REPO=$(find /root /home /opt /usr/local/src -maxdepth 3 -name Makefile.in -path '*/src/*' 2>/dev/null \
       | xargs -r grep -l 'JACL Apache2' | head -1 | xargs -r dirname | xargs -r dirname)
[ -n "$REPO" ] || { echo "Couldn't find the JACL checkout"; exit 1; }
echo "=== Using checkout $REPO"

cd "$REPO"
git pull
cd src
./configure > /dev/null
make apache

echo "=== Checking"
curl -s -o /dev/null -w "page %{http_code}\n" https://offside.dangarmarine.com.au/
