#!/bin/bash
set -eux

apt-get update -y
apt-get install -y python3 python3-pip python3-venv git curl

cd /home/ubuntu

git clone ${repo_url} Deveops-docker-project

cd /home/ubuntu/Deveops-docker-project/backend

echo '${mongo_env_b64}' | base64 -d > .env

python3 -m venv venv
./venv/bin/pip install --upgrade pip
./venv/bin/pip install -r requirements.txt

chown -R ubuntu:ubuntu /home/ubuntu/Deveops-docker-project

nohup ./venv/bin/python app.py \
  > /var/log/flask-backend.log 2>&1 &

echo "Flask backend installation completed"
