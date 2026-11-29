
#!/bin/bash
set -e

# Update system
apt-get update -y
apt-get upgrade -y

# Install Python and required packages
apt-get install -y python3 python3-pip python3-venv git curl

# Install Node.js and npm
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

# Clone project from GitHub
cd /home/ubuntu
git clone https://github.com/anilmoharana999-arch/Deveops-docker-project.git

# Configure Flask backend
cd /home/ubuntu/Deveops-docker-project/backend

python3 -m venv venv
./venv/bin/pip install -r requirements.txt

# Start Flask backend
nohup ./venv/bin/python app.py \
  > /var/log/flask-backend.log 2>&1 &

# Configure Express frontend
cd /home/ubuntu/Deveops-docker-project/frontend

npm install

# Start Express frontend
BACKEND_URL=http://127.0.0.1:5000 \
nohup npm start > /var/log/express-frontend.log 2>&1 &

echo "Flask and Express deployment completed"
