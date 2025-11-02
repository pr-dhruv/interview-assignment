# Task 3: Terraform Infrastructure Configuration

This folder contains Terraform scripts for provisioning and managing cloud infrastructure resources. The configuration is modular and uses variable and output files for flexibility and reusability.

## Files
- **main.tf**: Main Terraform configuration file. Defines the resources to be created (such as compute, networking, storage, etc.).
- **variables.tf**: Declares input variables used throughout the configuration, allowing customization of resource properties.
- **dev.tfvars**: Example variable values for a development environment. Use this file to provide specific values for variables when applying the configuration.
- **output.tf**: Specifies output values to display after Terraform applies the configuration (such as resource IDs, IP addresses, etc.).

## How It Works
1. **Define Resources**: Resources are described in `main.tf` using variables from `variables.tf`.
2. **Customize with Variables**: Use `dev.tfvars` to set environment-specific values for your deployment.
3. **Apply Configuration**: Terraform provisions the infrastructure based on the configuration and variable values.
4. **View Outputs**: After applying, outputs defined in `output.tf` are displayed for easy reference.

## Usage
### Prerequisites
- [Terraform](https://www.terraform.io/downloads.html) installed
- Cloud provider credentials configured (e.g., AWS, Azure, GCP)

### Steps
1. Initialize Terraform:
   ```bash
   terraform init
   ```
2. Review and customize `dev.tfvars` as needed.
3. Apply the configuration using the variable file:
   ```bash
   terraform apply -auto-approve -var-file="dev.tfvars"
   ```

## Notes
- You can create additional `.tfvars` files for other environments (e.g., staging, production).
- Always review resource definitions and variable values before applying to avoid unwanted changes.
- Outputs in `output.tf` help you quickly find important resource information after deployment.
