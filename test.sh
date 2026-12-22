```bash
#!/bin/bash
# install.sh

set -e

cd ~

# =================================
# CONFIGURATION
# =================================

GITHUB_PAT="YOUR_NEW_GITHUB_PAT"

ZIP_URL="https://api.github.com/repos/qolbudr/public-kbot/contents/zip/kbot-linux-arm.zip?ref=main"

SYMLINK_URL="https://raw.githubusercontent.com/qolbudr/public-kbot/refs/heads/main/symlink.sh"

# =================================
# SETUP STORAGE
# =================================

echo "================================"
echo "       Kbot Installation"
echo "================================"

termux-setup-storage

# Cleanup old installation
rm -rf /storage/emulated/0/kbot-main
rm -rf /storage/emulated/0/Kbot

mkdir -p /storage/emulated/0/Kbot/1

# =================================
# UPDATE TERMUX
# =================================

pkg update -y
yes | pkg upgrade -y

pkg install proot-distro wget unzip curl -y

# =================================
# INSTALL UBUNTU
# =================================

if ! proot-distro list | grep -q "installed.*ubuntu"; then
    proot-distro install ubuntu
fi

proot-distro login ubuntu -- bash -c '
apt update -y &&
apt install wget unzip -y
'

# =================================
# DOWNLOAD Kbot ZIP
# =================================

echo "[1/4] Downloading Kbot ZIP..."

curl -fLsS \
    -H "Authorization: Bearer ${GITHUB_PAT}" \
    -H "Accept: application/vnd.github.raw" \
    "$ZIP_URL" \
    -o /storage/emulated/0/Kbot/kbot.zip

# =================================
# EXTRACT AND INSTALL
# =================================

echo "[2/4] Extracting Kbot..."

proot-distro login ubuntu -- bash -c '
set -e

ZIP="/storage/emulated/0/Kbot/kbot.zip"
DEST="/storage/emulated/0/Kbot/1"

# Verify ZIP
unzip -tq "$ZIP"

mkdir -p /tmp/kbot-extract

# Extract ZIP
unzip -oq "$ZIP" -d /tmp/kbot-extract

# Copy accounts
cp -r /tmp/kbot-extract/accounts "$DEST/"

# Copy binary
cp /tmp/kbot-extract/kbot-linux-arm ~/kbot-linux-arm

# Set executable permission
chmod +x ~/kbot-linux-arm

# Cleanup
rm -rf /tmp/kbot-extract "$ZIP"

echo "Accounts installed"
echo "Binary installed"
'

# =================================
# DOWNLOAD SYMLINK
# =================================

echo "[3/4] Downloading symlink.sh..."

curl -fLsS \
    "$SYMLINK_URL" \
    -o ~/symlink.sh

chmod +x ~/symlink.sh

# =================================
# SETUP BASHRC
# =================================

echo "[4/4] Configuring bashrc..."

if ! grep -qF '# kbot' ~/.bashrc; then
cat >> ~/.bashrc << 'EOF'

# kbot
alias kbot="bash ~/symlink.sh"
bash ~/symlink.sh < /dev/tty
EOF
fi

# =================================
# COMPLETE
# =================================

unset GITHUB_PAT

echo ""
echo "================================"
echo "       Installation Complete"
echo "================================"
echo "Accounts : /storage/emulated/0/Kbot/1/accounts"
echo "Binary   : Ubuntu ~/kbot-linux-arm"
echo "Symlink  : ~/symlink.sh"
echo "================================"

# Run symlink
bash ~/symlink.sh < /dev/tty
```
