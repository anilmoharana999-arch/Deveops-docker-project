#!/bin/bash
set -eux

apt-get update -y
apt-get install -y git curl

curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

cd /home/ubuntu

git clone ${repo_url} Deveops-docker-project

cd /home/ubuntu/Deveops-docker-project/frontend

npm install

BACKEND_URL="http://${backend_private_ip}:5000" \
PORT=3000 \
nohup node server.js > /var/log/express-frontend.log 2>&1 &

echo "Express frontend installation completed"
