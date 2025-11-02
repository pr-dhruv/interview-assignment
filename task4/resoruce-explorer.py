import argparse
import json
import os

import boto3.session


def list_aws_services(region_name=None):
    # Create a new session
    session = boto3.session.Session()

    # List all available AWS services in boto3
    aws_services = session.get_available_services()

    # Filtering services based on region availability
    if region_name:
        return [
            service for service in aws_services
            if region_name in session.get_available_regions(service_name=service)
        ]
    else:
        return aws_services


if __name__ == '__main__':
    # Defining the argument parser
    arg_parser = argparse.ArgumentParser()
    arg_parser.add_argument('-r', '--region', required=False, type=str,
                            help='AWS region to list services for, if not provided then will use AWS_REGION env variable')
    arg_parser.add_argument('-s', '--services', required=False, type=str, help='Comma separated services to filter')
    arg_parser.add_argument('-o', '--output', required=False, type=str, default="table", help='Output file to save the results. Allowed Outputs: table, json')
    
    # Parsing the arguments
    args = arg_parser.parse_args()

    # Extracting parameters
    # Regions can be comma separated so that script can support for multiple regions, if not provided then will use AWS_REGION env variable.
    regions = args.region.split(',') if args.region else ([os.environ.get('AWS_REGION')] if os.environ.get('AWS_REGION') else None)
    # Services can be comma separated, which needs to be filtered.
    services = args.services.split(',') if args.services else None
    # Output format
    output = args.output if args.output in ["table", "json"] else "table"

    # Validating regions
    if not regions:
        print("Error: Region not specified in parameter or not found in environment variable AWS_REGION")
        exit(1)
    else:
        region_list = json.load(open("regions.json", "r"))
        for region in regions:
            if region not in region_list:
                print(f"Error: Region {region} is not valid")
                exit(1)
    
    # Validating services
    if not services:
        print("Error: Services not specified in parameter")
        exit(1)
    else:
        services_list = list_aws_services()
        for service in services:
            if service not in services_list:
                print(f"Error: Service {service} is not valid")
                exit(1)

    try:
        # Iterating through each region
        for region in regions:
            # Initializing Resource Explorer client
            resource_explorer = boto3.client('resource-explorer-2', region_name=region)
            # Fetching default view ARN, as we are using trial account it will have only one view initially.
            view_response = resource_explorer.list_views(MaxResults=1)
            if not view_response.get('Views'):
                print(f"No view found in this region: {region}. Skipping...")
                exit(0)
            view_arn = view_response['Views'][0]

            # Fetch resources
            paginator = resource_explorer.get_paginator('search')
            pages = paginator.paginate(ViewArn=view_arn, QueryString='*')

            resources = {}
            # Iterating through each page to get resources
            for page in pages:
                # Iterating through each resource in the page
                for resource in page.get('Resources', []):
                    # Initializing resource type list if not already present
                    if resources.get(resource["ResourceType"], None) is None:
                        resources[f"{resource["ResourceType"]}"] = []
                    # Filtering based on region and services
                    if resource["Region"] == region and resource["Service"] in services:
                        resources[f"{resource["ResourceType"]}"].append(resource)
                        resource["ResourceType"] = resource['ResourceType'].split(':')[1]
                        # Extracting Name property if present
                        if resource["Properties"] and len(resource["Properties"]) > 0:
                            for prop in resource["Properties"]:
                                for data in prop.get("Data", []):
                                    if data["Key"] == "Name":
                                        resource["Name"] = data["Value"]

            # Adjusting the output formats
            if output == "table":
                print(f"| {'ResourceType':<30} | {'Service':<10} | {'Name':<20} | {'Arn':<90}")
                print("-" * 170)
            if output == "json" and not os.path.exists(region):
                os.makedirs(region)
            for service, res_list in resources.items():
                if output == "json":
                    json.dump(res_list, open(f"{region}/{service}.json", 'w'), indent=4, default=str)
                else:
                    for data in res_list:
                        print(f"| {data['ResourceType']:<30} | {data['Service']:<10} | {data.get('Name', ''):<20} | {data['Arn']:<90}")
            if output == "table":
                print('`' + ("-" * 170))

    except Exception as e:
        print(f"Error: fetching resources in region. Error message: {e}")
        exit(1)
