cat << 'EOF' > ~/void-linux-dotfiles/install.sh
set -e

sudo xbps-install -Syu
sudo xbps-install -y stow $(cat packages.txt)

stow --adopt .
git checkout -- .

while read -r svc; do
  [ -e "/etc/sv/$svc" ] && sudo ln -sf "/etc/sv/$svc" /var/service/
done < services.txt
EOF

chmod +x ~/void-linux-dotfiles/install.sh
