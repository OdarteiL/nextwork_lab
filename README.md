# NextWork VPC Infrastructure

This Terraform configuration creates a complete VPC infrastructure with public and private subnets, EC2 instances, and security groups as described in the NextWork networking guidance.

## Prerequisites

1. **AWS Credentials**: Configure AWS credentials using one of these methods:
   ```bash
   # Option 1: Environment variables
   export AWS_ACCESS_KEY_ID=your_access_key
   export AWS_SECRET_ACCESS_KEY=your_secret_key
   export AWS_DEFAULT_REGION=us-east-1
   
   # Option 2: AWS CLI
   aws configure
   ```

2. **SSH Key Pair**: Generate an SSH key pair for EC2 access:
   ```bash
   # Generate new SSH key pair
   ssh-keygen -t rsa -b 2048 -f ~/.ssh/nextwork-key
   
   # Display public key (copy this to main.tf)
   cat ~/.ssh/nextwork-key.pub
   ```

## Setup Instructions

1. **Update SSH Key**: Replace the placeholder public key in `main.tf` line 159 with your actual public key from the step above.

2. **Deploy Infrastructure**:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. **Connect to Instances**:
   ```bash
   # Connect to public instance
   ssh -i ~/.ssh/nextwork-key ec2-user@<public_ip>
   
   # Connect to private instance (via public instance)
   ssh -i ~/.ssh/nextwork-key -J ec2-user@<public_ip> ec2-user@<private_ip>
   ```

## Infrastructure Components

- **VPC**: NextWork VPC (10.0.0.0/16)
- **Public Subnet**: 10.0.0.0/24 with internet access
- **Private Subnet**: 10.0.1.0/24 without internet access
- **Internet Gateway**: For public subnet connectivity
- **Route Tables**: Separate routing for public/private subnets
- **Security Groups**: HTTP access for public, SSH from public SG for private
- **Network ACLs**: Permissive for public, restrictive for private
- **EC2 Instances**: One in each subnet for testing

## Clean Up

```bash
terraform destroy
```

## Security Notes

- Private instance only accepts SSH from public security group
- Private subnet has no internet gateway route
- Network ACL on private subnet denies all traffic by default
- Follow principle of least privilege for production use