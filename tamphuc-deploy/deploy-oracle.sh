#!/usr/bin/env bash
# Cài Tâm Phúc Care Bot lên máy chủ Oracle Cloud (Ubuntu). Chạy TRÊN máy chủ, sau khi đã giải nén bot.
# Cách dùng:  cd ~/tamphuc-bot && ADMIN_PASSWORD='mat-khau-manh' bash deploy-oracle.sh
# Trang quản trị chỉ mở ở 127.0.0.1 -> truy cập bằng SSH tunnel, không mở cổng 3000 ra internet.
set -euo pipefail

: "${ADMIN_PASSWORD:?Hãy đặt ADMIN_PASSWORD trước khi chạy}"

if ! command -v node >/dev/null || [ "$(node -v | cut -d. -f1 | tr -d v)" -lt 18 ]; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
  sudo apt-get install -y nodejs
fi

npm ci --omit=dev
sudo npm i -g pm2

HOST=127.0.0.1 PORT=3000 ADMIN_PASSWORD="$ADMIN_PASSWORD" pm2 start index.js --name tamphuc-bot --update-env
pm2 save
sudo env PATH="$PATH" pm2 startup systemd -u "$USER" --hp "$HOME" | tail -1 | bash || true

mkdir -p data && chmod 700 data
echo
echo "Xong. Trên máy của bạn chạy:  ssh -L 3000:127.0.0.1:3000 <user>@<IP-oracle>"
echo "Rồi mở Chrome: http://localhost:3000/admin -> tab Zalo cá nhân -> Tạo mã QR -> quét bằng điện thoại."
echo "Backup định kỳ thư mục data/ (chứa phiên Zalo, key AI, dữ liệu khách)."
