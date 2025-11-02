# EC2 Security Implementation Documentation

This document outlines the security measures implemented for EC2 instances and network communication in our AWS infrastructure.

## Network Architecture Deep Dive
## Overall Diagram
![VPC Diagram](./VPC.png)

### Component Details

1. **Internet Gateway**
   - Entry/exit point for internet traffic
   - Attached to the VPC
   - Enables public subnet resources to access internet
   - Allows inbound internet access to public resources

2. **NAT Gateway**
   - Deployed in public subnet
   - Has Elastic IP for consistent outbound communication
   - Enables private subnet resources to access internet
   - Prevents inbound internet connections to private resources
   - Managed by AWS (high availability, auto-scaling)

3. **Route Tables**
   - Public Route Table:
     - Local route for VPC internal communication
     - Route to Internet Gateway for external traffic (0.0.0.0/0)
   - Private Route Table:
     - Local route for VPC internal communication
     - Route to NAT Gateway for external traffic (0.0.0.0/0)

4. **Network Flow**
   - Internet → Internet Gateway → Public Subnet → Web Server
   - Web Server → NAT Gateway → Internet (for updates/patches)
   - Web Server → Private Subnet → DB Server (internal communication)
   - DB Server → NAT Gateway → Internet (for updates/patches)

### Availability Zones
- Public Subnet: Located in AZ ${var.REGION}a
- Private Subnet: Located in AZ ${var.REGION}b
- Multi-AZ design improves fault tolerance

## Network Security Architecture

### VPC Configuration
- VPC CIDR: Defined by variables `VPC_START_IP` and `NETWORK_BITS`
- DNS Support: Enabled both DNS hostnames and DNS support
- Network Segregation: Implemented public and private subnets in different availability zones

### Subnet Structure
1. **Public Subnet**
   - Located in availability zone `${REGION}a`
   - Contains:
     - Web server EC2 instance
     - NAT Gateway
   - Auto-assigns public IPs
   - Direct internet access via Internet Gateway

2. **Private Subnet**
   - Located in availability zone `${REGION}b`
   - Contains:
     - Database EC2 instance
   - No public IP assignment
   - Internet access through NAT Gateway only

## Traffic Control

### Inbound Security

1. **Web Application Security Group (`web_app_sg`)**
   - Allows inbound traffic on:
     - Port 80 (HTTP)
     - Port 443 (HTTPS)
     - Port 22 (SSH)
   - **Security Concern**: Currently allows access from any IP (`0.0.0.0/0`). Recommendation: Restrict SSH access to specific IP ranges.

2. **Database Security Group (`db_sg`)**
   - Allows inbound traffic only from web application servers:
     - Database port (variable `DB_PORT`)
     - Port 80 (HTTP)
     - Port 8080
     - Port 443 (HTTPS)
     - ICMP (ping) for network diagnostics
   - Follows principle of least privilege by only allowing access from web tier

### Outbound Security

1. **Web Application Security Group**
   - Currently allows all outbound traffic (`0.0.0.0/0`)
   - **Recommendation**: Restrict to necessary services and ports only

2. **Database Security Group**
   - Also allows all outbound traffic
   - **Recommendation**: Restrict to specific services needed for updates and operations

## Instance Security

### Web Server Instance
- Uses latest Amazon Linux 2 AMI
- Automated updates via user data script
- Nginx web server installation and configuration
- Public key authentication using RSA 4096-bit key
- Located in public subnet with public IP

### Database Instance
- Uses latest Amazon Linux 2 AMI
- No public IP assignment
- Located in private subnet
- PostgreSQL server installation
- Restricted to private network access only

## Network Routing

### Public Routes
- Internet Gateway attached to VPC
- Public route table with route to Internet Gateway (0.0.0.0/0)
- Associated with public subnet

### Private Routes
- NAT Gateway deployed in public subnet with Elastic IP
- Private route table with route to NAT Gateway (0.0.0.0/0)
- Associated with private subnet

## Security Recommendations

1. **Inbound Traffic Restrictions**
   - Restrict SSH access to specific IP ranges
   - Implement bastion host for secure SSH access
   - Consider AWS Systems Manager Session Manager for SSH-less management

2. **Outbound Traffic Control**
   - Implement more granular egress rules
   - Use VPC endpoints for AWS services
   - Consider implementing proxy or NAT instance for better traffic control

3. **Instance Hardening**
   - Implement regular patching schedule
   - Enable detailed monitoring
   - Implement host-based firewall rules
   - Use AWS Inspector for vulnerability assessments

4. **Additional Security Measures**
   - Enable VPC Flow Logs for network monitoring
   - Implement AWS GuardDuty for threat detection
   - Use AWS CloudTrail for API activity monitoring
   - Consider implementing AWS WAF for web application protection

5. **Access Management**
   - Implement IAM roles for EC2 instances
   - Use AWS Secrets Manager for sensitive data
   - Implement MFA for AWS management access

## Monitoring and Logging
- Implement CloudWatch monitoring for instances
- Enable VPC Flow Logs
- Set up alerts for suspicious activities
- Regular security audits and compliance checks

## Compliance and Best Practices
- Follow AWS Well-Architected Framework security principles
- Regular security assessments
- Keep all systems updated with latest security patches
- Document and review security procedures regularly