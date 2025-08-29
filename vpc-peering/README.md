# VPC Peering with Terraform

This Terraform script creates the complete VPC peering setup from the NextWork project.

## What it creates:
- Two VPCs (10.1.0.0/16 and 10.2.0.0/16)
- Public subnets in each VPC
- Internet gateways for internet access
- VPC peering connection between the VPCs
- Route tables with peering routes
- Security groups allowing SSH and ICMP traffic
- EC2 instances in each VPC for testing

## Usage:

1. Initialize Terraform:
```bash
terraform init
```

2. Plan the deployment:
```bash
terraform plan
```

3. Apply the configuration:
```bash
terraform apply
```

4. Test connectivity by SSH into instance 1 and ping instance 2:
```bash
# Use the output IPs to connect via EC2 Instance Connect
ping <instance_2_private_ip>
```

5. Clean up resources:
```bash
terraform destroy
```

## Testing VPC Peering:
After deployment, you can test the peering connection by:
1. Connecting to Instance 1 via EC2 Instance Connect
2. Pinging Instance 2's private IP address
3. Verifying successful ICMP responses