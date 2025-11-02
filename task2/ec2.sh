#!/usr/bin/env bash
set -e
function getLatestAmiId() {
  LATEST_AMZN2_AMI=$(aws ec2 describe-images --owners amazon --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" "Name=state,Values=available" --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --output text)
  echo -n ${LATEST_AMZN2_AMI}
}

function getDefaultVPCId() {
    VPC_ID=$(aws ec2 describe-vpcs --filters "Name=isDefault,Values=true" --query "Vpcs[0].VpcId" --output text)
    echo -n ${VPC_ID}
}

function getSubnetId() {
    : ${1:?"VPC ID is required as the first argument"}
    SUBNET_ID=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=${1}" --query "Subnets[0].SubnetId" --output text)
    echo -n ${SUBNET_ID}
}

function generateKeyPair() {
    : ${1:?"Key pair name is required as the first argument"}
    aws ec2 create-key-pair --key-name ${1} --query 'KeyMaterial' --output text > ${1}.pem
    chmod 0400 ${1}.pem
    echo "Key pair ${1} created and saved to ${1}.pem"
}

function generateSecurityGroup() {
    : ${1:?"VPC ID is required as the first argument"}
    : ${2:?"Security group name is required as the second argument"}
    SG_ID=$(aws ec2 create-security-group --group-name ${2} --description "Security group for ${2}" --vpc-id ${1} --query 'GroupId' --output text)
    echo -n ${SG_ID}

    # Allow SSH, HTTP, HTTPS for everyone (not recommended for production)
    aws ec2 authorize-security-group-ingress --group-id "$SG_ID" --protocol tcp --port 22 --cidr "0.0.0.0/0" >/dev/null 2>&1
    aws ec2 authorize-security-group-ingress --group-id "$SG_ID" --protocol tcp --port 80 --cidr "0.0.0.0/0" >/dev/null 2>&1
    aws ec2 authorize-security-group-ingress --group-id "$SG_ID" --protocol tcp --port 8080 --cidr "0.0.0.0/0" >/dev/null 2>&1
    aws ec2 authorize-security-group-ingress --group-id "$SG_ID" --protocol tcp --port 443 --cidr "0.0.0.0/0" >/dev/null 2>&1
}

function launchEC2() {
    : ${1:?"AMI ID is required as the first argument"}
    : ${2:?"Key pair name is required as the second argument"}
    : ${3:?"Security group ID is required as the third argument"}
    : ${4:?"Subnet ID is required as the fourth argument"}
    INSTANCE_ID=$(aws ec2 run-instances --image-id "${1}" \
        --instance-type t2.micro \
        --key-name "${2}" \
        --security-group-ids "${3}" \
        --subnet-id "${4}" \
        --count 1 \
        --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=MyAmazonLinux2Instance}]' \
        --query 'Instances[0].InstanceId' --output text)

    aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
    echo -n "$INSTANCE_ID"
}

AMI_ID=$(getLatestAmiId)
echo -e "✅ Latest Amazon Linux 2 AMI ID: ${AMI_ID}"

VPC_ID=$(getDefaultVPCId)
echo -e "✅ Default VPC ID: ${VPC_ID}"

SUBNET_ID=$(getSubnetId "${VPC_ID}")
echo -e "✅ Subnet ID in Default VPC: ${SUBNET_ID}"

SG_NAME="MySecurityGroup"
SG_ID=$(generateSecurityGroup "${VPC_ID}" "${SG_NAME}")
echo -e "✅ Security Group Id: ${SG_ID}"

KEY_PAIR_NAME="sshKey"
generateKeyPair "${KEY_PAIR_NAME}"

export INSTANCE_ID=""
INSTANCE_ID=$(launchEC2 "${AMI_ID}" "${KEY_PAIR_NAME}" "${SG_ID}" "${SUBNET_ID}")
echo -e "🚀 EC2 Instance Id: ${INSTANCE_ID}"

export PUBLIC_IP=""
PUBLIC_IP=$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" --query "Reservations[0].Instances[0].PublicIpAddress" --output text)
export PUBLIC_IP_DNS=""
PUBLIC_IP_DNS=$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" --query "Reservations[0].Instances[0].PublicDnsName" --output text)

# Setup NGINX on the EC2 instance
EC2_USER="ec2-user"
scp -i "${KEY_PAIR_NAME}.pem" setup-nginx.sh ${EC2_USER}@${PUBLIC_IP_DNS}:/home/${EC2_USER}/setup-nginx.sh
ssh -i "${KEY_PAIR_NAME}.pem" ${EC2_USER}@${PUBLIC_IP_DNS} "sudo bash /home/${EC2_USER}/setup-nginx.sh"

echo -e "🌐 Setup completed! You can access your NGINX server at http://${PUBLIC_IP}/"