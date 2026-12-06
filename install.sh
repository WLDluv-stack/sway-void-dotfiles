#!/bin/sh
set -e
cd "$(dirname "$0")"

sudo xbps-install -Syu
sudo xbps-install -y stow $(cat packages.txt)

stow --adopt .
git checkout -- .

while read -r svc; do
  [ -e "/etc/sv/$svc" ] && sudo ln -sf "/etc/sv/$svc" /var/service/
done < services.txt
