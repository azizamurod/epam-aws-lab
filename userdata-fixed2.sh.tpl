#!/bin/bash -xe

exec > >(tee /var/log/cloud-init-output.log | logger -t user-data -s 2>/dev/console) 2>&1

LB_DNS_NAME='${alb_dns_name}'
DB_HOST='${db_endpoint}'

SSM_DB_PASSWORD="/ghost/dbpassw"

REGION=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone | sed 's/[a-z]$//')

DB_PASSWORD=$(aws ssm get-parameter \
    --name "$SSM_DB_PASSWORD" \
    --with-decryption \
    --query Parameter.Value \
    --region "$REGION" \
    --output text)

echo "Region: $REGION"
echo "ALB: $LB_DNS_NAME"
echo "DB: $DB_HOST"

if [ -z "$DB_PASSWORD" ]; then
    echo "ERROR: DB password is empty"
    exit 1
fi

echo "DB password retrieved successfully."

EFS_ID=$(aws efs describe-file-systems \
    --query 'FileSystems[?Name==`ghost_content`].FileSystemId' \
    --region "$REGION" \
    --output text)

###############################################################################
# Install prerequisites
###############################################################################

yum update -y

yum install -y \
    amazon-efs-utils \
    git \
    gcc-c++ \
    make \
    tar \
    xz

###############################################################################
# Install Node.js 14
###############################################################################

if ! command -v node >/dev/null 2>&1; then
    cd /tmp

    curl -LO https://nodejs.org/dist/v14.21.3/node-v14.21.3-linux-x64.tar.xz

    tar -xf node-v14.21.3-linux-x64.tar.xz

    cp -r node-v14.21.3-linux-x64/* /usr/local/

    ln -sf /usr/local/bin/node /usr/bin/node
    ln -sf /usr/local/bin/npm /usr/bin/npm
fi

npm install -g ghost-cli@1.24.0

###############################################################################
# Create Ghost user
###############################################################################

id ghost_user >/dev/null 2>&1 || adduser ghost_user
usermod -aG wheel ghost_user

###############################################################################
# Install Ghost (only once)
###############################################################################

cd /home/ghost_user

cd /home/ghost_user

su - ghost_user -c '
export PATH=/usr/local/bin:/usr/bin:/bin
cd /home/ghost_user
ghost install 4.12.1 \
  --no-prompt \
  --no-setup \
  --no-start \
  --db mysql \
  --dbhost "'"$DB_HOST"'" \
  --dbuser ghost \
  --dbpass "'"$DB_PASSWORD"'" \
  --dbname ghost \
  --url "http://'"$LB_DNS_NAME"'"
'

###############################################################################
# Stop Ghost
###############################################################################

sudo -u ghost_user env PATH=/usr/local/bin:/usr/bin:/bin \
    ghost stop || true

###############################################################################
# Mount EFS
###############################################################################

mkdir -p /home/ghost_user/content

mountpoint -q /home/ghost_user/content || \
mount -t efs -o tls $${EFS_ID}:/ /home/ghost_user/content

###############################################################################
# Initialize EFS directories
###############################################################################

mkdir -p /home/ghost_user/content/data
mkdir -p /home/ghost_user/content/images
mkdir -p /home/ghost_user/content/themes
mkdir -p /home/ghost_user/content/logs
mkdir -p /home/ghost_user/content/adapters

###############################################################################
# Copy Casper theme (only once)
###############################################################################

if [ ! -d "/home/ghost_user/content/themes/casper" ]; then
    cp -a \
        /home/ghost_user/current/content/themes/casper \
        /home/ghost_user/content/themes/
fi

###############################################################################
# Fix permissions
###############################################################################

chown -R ghost_user:ghost_user /home/ghost_user/content

###############################################################################
# Configure Ghost
###############################################################################

cat >/home/ghost_user/config.development.json <<EOF
{
  "url": "http://$${LB_DNS_NAME}",
  "server": {
    "host": "0.0.0.0",
    "port": 2368
  },
  "database": {
    "client": "mysql",
    "connection": {
      "host": "$${DB_HOST}",
      "port": 3306,
      "user": "ghost",
      "password": "$${DB_PASSWORD}",
      "database": "ghost"
    }
  },
  "mail": {
    "transport": "Direct"
  },
  "logging": {
    "transports": [
      "file",
      "stdout"
    ]
  },
  "process": "local",
  "paths": {
    "contentPath": "/home/ghost_user/content"
  }
}
EOF

chown ghost_user:ghost_user /home/ghost_user/config.development.json

echo "========== config.development.json =========="
cat /home/ghost_user/config.development.json
echo "============================================"

###############################################################################
# Start Ghost
###############################################################################

cd /home/ghost_user

sudo -u ghost_user env PATH=/usr/local/bin:/usr/bin:/bin sudo -u ghost_user env PATH=/usr/local/bin:/usr/bin:/bin ghost start || {
    echo "Ghost failed to start"
    sudo -u ghost_user env PATH=/usr/local/bin:/usr/bin:/bin ghost log
    exit 1
}

###############################################################################
# Wait until Ghost is responding
###############################################################################

for i in {1..30}; do
    if curl -s http://127.0.0.1:2368 >/dev/null; then
        echo "Ghost started successfully."
        exit 0
    fi
    sleep 2
done

echo "Ghost failed to start."

sudo -u ghost_user env PATH=/usr/local/bin:/usr/bin:/bin \
    ghost log || true

exit 1