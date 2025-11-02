# Resource Explorer

This folder contains a Python script for exploring and interacting with cloud resources. The script is designed to help users list, filter, and analyze resources in their cloud environment, making it easier to manage infrastructure and assets.

## Files
- **resoruce-explorer.py**: Main Python script for resource exploration.
- **requirements.txt**: Lists required Python packages for running the script.

## Features
- Connects to cloud provider APIs (AWS) to retrieve resource information.
- Allows filtering and searching for specific resources and services.
- Supports listing resources and services in multiple regions by specifying a comma-separated list in the region parameter.
- Can be extended to support additional resource types and providers.

## Usage
### Prerequisites
- Python 3.x installed
- Install dependencies:
  ```bash
  pip install -r requirements.txt
  ```
- Configure cloud provider credentials as required by the script (see code comments for details).

### Arguments
- `-r, --region` (optional): AWS region to list services for. If not provided, uses the `AWS_REGION` environment variable.
- `-s, --services` (optional): Comma-separated list of AWS services to filter.
- `-o, --output` (optional): Output format for results. Allowed values: `table` (default), `json`.

### Running the Script
```bash
python resoruce-explorer.py [-r <region1,region2...>] [-s <service1,service2...>] [-o <table|json>]
```

**Examples:**
- List all resources in a specific region and output as a table:
  ```bash
  python resoruce-explorer.py -r us-east-1 -o table
  ```
- List EC2 and S3 resources in a region and output as JSON:
  ```bash
  python resoruce-explorer.py -r us-west-2 -s ec2,s3 -o json
  ```

## Customization
- Modify the script to add support for more resource types or providers.
- Update `requirements.txt` if you add new dependencies.

## Notes
- Ensure your credentials are set up securely and not hard-coded in the script.
- Review the script for provider-specific configuration and usage instructions.
