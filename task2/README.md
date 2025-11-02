# Task 2: Automated EC2 Provisioning and NGINX Setup

This folder contains scripts to automate the provisioning of an Amazon EC2 instance running Amazon Linux 2, and the installation of NGINX on it. The process uses AWS CLI commands and SSH to fully set up a web server in the cloud.

## Overview
- **`ec2.sh`**: Automates the creation and configuration of an EC2 instance, including networking, security, and key management. It also transfers and executes the NGINX setup script on the new instance.
- **`setup-nginx.sh`**: Installs and configures NGINX on the EC2 instance, replacing the default index page with a custom message.

## How It Works
1. **AMI, VPC, and Subnet Discovery**: The script finds the latest Amazon Linux 2 AMI, the default VPC, and a subnet within that VPC.
2. **Security Group Creation**: A new security group is created, allowing SSH (22), HTTP (80, 8080), and HTTPS (443) from anywhere (for demo purposes; not recommended for production).
3. **Key Pair Generation**: A new SSH key pair is generated and saved locally for secure access to the instance.
4. **EC2 Launch**: The instance is launched with the specified AMI, key pair, security group, and subnet. The script waits until the instance is running.
5. **NGINX Setup**: The `setup-nginx.sh` script is copied to the instance and executed via SSH, installing and starting NGINX, and customizing the welcome page.
6. **Access Information**: The public IP and DNS of the instance are displayed, and you can access the NGINX server via your browser.

## Usage
### Prerequisites
- AWS CLI installed and configured with appropriate permissions.
- SSH client and SCP available.
- The scripts must be executable:
  ```bash
  chmod +x ec2.sh setup-nginx.sh
  ```

### Steps
1. Run the main provisioning script:
   ```bash
   ./ec2.sh
   ```
2. The script will:
   - Discover resources and create networking/security components.
   - Launch an EC2 instance and set up SSH access.
   - Install and configure NGINX automatically.
   - Print the public IP and DNS for access.

## Files
- **`ec2.sh`**: Main automation script for EC2 provisioning and NGINX setup.
- **`setup-nginx.sh`**: Installs NGINX and customizes the default web page.

## Output
- SSH key pair file (`sshKey.pem`) for accessing the instance.
- Security group and EC2 instance created in your AWS account.
- NGINX web server running and accessible at the printed public IP.

## Notes
- The security group allows open access for demonstration. For production, restrict access as needed.
- The key pair is saved locally; keep it secure and do not share it.
- The scripts are intended for learning and demo purposes. Review and modify for production use.
