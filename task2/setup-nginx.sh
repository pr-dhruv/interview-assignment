#!/bin/bash

# Install and configure NGINX on Amazon Linux 2
yum update -y
amazon-linux-extras install nginx1.12 -y

# Starting and enabling NGINX service
systemctl start nginx
systemctl enable nginx

# Customize the default NGINX welcome page
NGINX_HTML_DIR="/usr/share/nginx/html"
cp ${NGINX_HTML_DIR}/index.html ${NGINX_HTML_DIR}/index.html.bak
echo '<h2 style="text-align: center">Hello, DevOps!</h2><hr>' > ${NGINX_HTML_DIR}/index.html
