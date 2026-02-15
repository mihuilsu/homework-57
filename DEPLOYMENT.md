# Deployment Guide

This guide covers different ways to deploy the Node.js HTTP Server.

## Local Development

### Quick Start
```bash
git clone <repository-url>
cd nodejs-http-server
node server.js
```

### With Environment Variables
```bash
PORT=8080 node server.js
```

### Using npm
```bash
npm start
```

## Production Deployment

### Using PM2 (Process Manager)

1. Install PM2 globally:
```bash
npm install -g pm2
```

2. Start the server:
```bash
pm2 start server.js --name "http-server"
```

3. Configure PM2 to restart on reboot:
```bash
pm2 startup
pm2 save
```

4. Monitor the server:
```bash
pm2 status
pm2 logs http-server
pm2 monit
```

5. Stop/Restart:
```bash
pm2 stop http-server
pm2 restart http-server
```

### Using systemd (Linux)

1. Create a systemd service file:
```bash
sudo nano /etc/systemd/system/nodejs-http-server.service
```

2. Add the following content:
```ini
[Unit]
Description=Node.js HTTP Server
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/path/to/nodejs-http-server
ExecStart=/usr/bin/node /path/to/nodejs-http-server/server.js
Restart=on-failure
Environment=PORT=3000

[Install]
WantedBy=multi-user.target
```

3. Enable and start the service:
```bash
sudo systemctl daemon-reload
sudo systemctl enable nodejs-http-server
sudo systemctl start nodejs-http-server
```

4. Check status:
```bash
sudo systemctl status nodejs-http-server
```

### Using Docker

1. Create a `Dockerfile`:
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
COPY . .

EXPOSE 3000

CMD ["node", "server.js"]
```

2. Create `.dockerignore`:
```
node_modules
npm-debug.log
.git
.gitignore
README.md
.env
```

3. Build the image:
```bash
docker build -t nodejs-http-server .
```

4. Run the container:
```bash
docker run -d -p 3000:3000 --name my-http-server nodejs-http-server
```

5. With environment variables:
```bash
docker run -d -p 8080:8080 -e PORT=8080 --name my-http-server nodejs-http-server
```

### Docker Compose

Create `docker-compose.yml`:
```yaml
version: '3.8'

services:
  web:
    build: .
    ports:
      - "3000:3000"
    environment:
      - PORT=3000
    restart: unless-stopped
    volumes:
      - ./logs:/app/logs
```

Run with:
```bash
docker-compose up -d
```

## Cloud Deployment

### Heroku

1. Create a `Procfile`:
```
web: node server.js
```

2. Deploy:
```bash
heroku create my-http-server
git push heroku main
heroku open
```

### AWS EC2

1. Connect to your EC2 instance
2. Install Node.js:
```bash
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs
```

3. Clone and run:
```bash
git clone <repository-url>
cd nodejs-http-server
node server.js
```

4. Use PM2 or systemd for process management (see above)

### DigitalOcean Droplet

1. Create a droplet with Ubuntu
2. SSH into the droplet
3. Install Node.js:
```bash
sudo apt update
sudo apt install nodejs npm
```

4. Clone and deploy:
```bash
git clone <repository-url>
cd nodejs-http-server
npm start
```

### Render

1. Connect your GitHub repository to Render
2. Configure build settings:
   - **Build Command:** (leave empty)
   - **Start Command:** `node server.js`
3. Deploy

### Railway

1. Connect your GitHub repository to Railway
2. Railway will auto-detect Node.js
3. Add environment variable `PORT` if needed
4. Deploy

## Reverse Proxy Setup

### Nginx

1. Install Nginx:
```bash
sudo apt install nginx
```

2. Create a config file:
```bash
sudo nano /etc/nginx/sites-available/nodejs-http-server
```

3. Add configuration:
```nginx
server {
    listen 80;
    server_name example.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

4. Enable the site:
```bash
sudo ln -s /etc/nginx/sites-available/nodejs-http-server /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Apache

1. Enable required modules:
```bash
sudo a2enmod proxy
sudo a2enmod proxy_http
```

2. Create virtual host:
```bash
sudo nano /etc/apache2/sites-available/nodejs-http-server.conf
```

3. Add configuration:
```apache
<VirtualHost *:80>
    ServerName example.com
    
    ProxyPreserveHost On
    ProxyPass / http://localhost:3000/
    ProxyPassReverse / http://localhost:3000/
</VirtualHost>
```

4. Enable the site:
```bash
sudo a2ensite nodejs-http-server
sudo systemctl restart apache2
```

## SSL/HTTPS Setup with Let's Encrypt

1. Install Certbot:
```bash
sudo apt install certbot python3-certbot-nginx
```

2. Obtain certificate:
```bash
sudo certbot --nginx -d example.com
```

3. Auto-renewal is configured automatically

## Monitoring and Logging

### Basic Logging
Redirect output to a log file:
```bash
node server.js > server.log 2>&1 &
```

### With PM2 Logs
```bash
pm2 logs http-server
pm2 logs http-server --lines 100
```

### Custom Logging
Consider adding a logging library like `winston` or `pino` for production.

## Security Considerations

1. **Use a reverse proxy** (Nginx/Apache) to handle SSL and static files
2. **Set up a firewall**:
```bash
sudo ufw allow 22
sudo ufw allow 80
sudo ufw allow 443
sudo ufw enable
```

3. **Keep Node.js updated**
4. **Use environment variables** for sensitive configuration
5. **Implement rate limiting** at the reverse proxy level
6. **Regular security updates**:
```bash
sudo apt update && sudo apt upgrade -y
```

## Performance Optimization

1. **Use clustering** for multi-core systems
2. **Implement caching** at the reverse proxy level
3. **Use a CDN** for static assets
4. **Enable gzip compression** in Nginx/Apache
5. **Monitor server resources** (CPU, memory, disk)

## Backup Strategy

1. Backup application files regularly
2. Use version control (Git)
3. Document configuration changes
4. Test restoration procedures

## Health Checks

Create a health check endpoint (future enhancement):
```javascript
// Add to router.js
if (pathname === '/health') {
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('OK');
  return true;
}
```

Use it with monitoring tools:
```bash
curl http://localhost:3000/health
```

## Troubleshooting

### Port Already in Use
```bash
# Find process using port 3000
lsof -i :3000
# or
netstat -tulpn | grep 3000

# Kill the process
kill -9 <PID>
```

### Permission Denied
```bash
# Use a port above 1024 or use sudo (not recommended)
PORT=8080 node server.js
```

### Server Not Starting
```bash
# Check Node.js version
node --version

# Check for syntax errors
node -c server.js
```
