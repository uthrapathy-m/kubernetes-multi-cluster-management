#!/usr/bin/env python3
"""
AWS Cost Analysis Script
Author: Uthrapathy M
Purpose: Analyze and optimize AWS infrastructure costs
"""

import boto3
from datetime import datetime, timedelta
import json
from tabulate import tabulate

def get_eks_cluster_costs():
    """Get EKS cluster costs"""
    ce = boto3.client('ce', region_name='us-east-1')
    
    end_date = datetime.now().date()
    start_date = end_date - timedelta(days=30)
    
    response = ce.get_cost_and_usage(
        TimePeriod={
            'Start': start_date.strftime('%Y-%m-%d'),
            'End': end_date.strftime('%Y-%m-%d')
        },
        Granularity='MONTHLY',
        Metrics=['UnblendedCost'],
        GroupBy=[
            {'Type': 'TAG', 'Key': 'kubernetes.io/cluster/production-cluster'},
            {'Type': 'SERVICE'}
        ]
    )
    
    return response

def get_underutilized_instances():
    """Identify underutilized EC2 instances"""
    cloudwatch = boto3.client('cloudwatch', region_name='us-east-1')
    ec2 = boto3.client('ec2', region_name='us-east-1')
    
    instances = ec2.describe_instances(
        Filters=[{'Name': 'instance-state-name', 'Values': ['running']}]
    )
    
    underutilized = []
    
    for reservation in instances['Reservations']:
        for instance in reservation['Instances']:
            instance_id = instance['InstanceId']
            
            # Get CPU utilization
            cpu_stats = cloudwatch.get_metric_statistics(
                Namespace='AWS/EC2',
                MetricName='CPUUtilization',
                Dimensions=[{'Name': 'InstanceId', 'Value': instance_id}],
                StartTime=datetime.now() - timedelta(days=7),
                EndTime=datetime.now(),
                Period=3600,
                Statistics=['Average']
            )
            
            if cpu_stats['Datapoints']:
                avg_cpu = sum(d['Average'] for d in cpu_stats['Datapoints']) / len(cpu_stats['Datapoints'])
                
                if avg_cpu < 20:  # Less than 20% average CPU
                    underutilized.append({
                        'InstanceId': instance_id,
                        'InstanceType': instance['InstanceType'],
                        'AvgCPU': f"{avg_cpu:.2f}%",
                        'State': instance['State']['Name']
                    })
    
    return underutilized

def get_ebs_optimization_opportunities():
    """Find EBS optimization opportunities"""
    ec2 = boto3.client('ec2', region_name='us-east-1')
    
    volumes = ec2.describe_volumes()
    
    opportunities = []
    
    for volume in volumes['Volumes']:
        # Unattached volumes
        if volume['State'] == 'available':
            opportunities.append({
                'VolumeId': volume['VolumeId'],
                'Size': f"{volume['Size']} GB",
                'Type': volume['VolumeType'],
                'Issue': 'Unattached',
                'Recommendation': 'Delete if not needed'
            })
        
        # GP2 to GP3 migration opportunity
        if volume['VolumeType'] == 'gp2' and volume['Size'] > 100:
            opportunities.append({
                'VolumeId': volume['VolumeId'],
                'Size': f"{volume['Size']} GB",
                'Type': volume['VolumeType'],
                'Issue': 'GP2 volume > 100GB',
                'Recommendation': 'Migrate to GP3 for cost savings'
            })
    
    return opportunities

def generate_report():
    """Generate comprehensive cost report"""
    print("=" * 80)
    print("AWS COST OPTIMIZATION REPORT")
    print(f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 80)
    print()
    
    # Underutilized instances
    print("UNDERUTILIZED EC2 INSTANCES")
    print("-" * 80)
    underutilized = get_underutilized_instances()
    if underutilized:
        print(tabulate(underutilized, headers="keys", tablefmt="grid"))
        print(f"\nTotal underutilized instances: {len(underutilized)}")
    else:
        print("No underutilized instances found")
    print()
    
    # EBS optimization
    print("EBS OPTIMIZATION OPPORTUNITIES")
    print("-" * 80)
    ebs_opps = get_ebs_optimization_opportunities()
    if ebs_opps:
        print(tabulate(ebs_opps, headers="keys", tablefmt="grid"))
        print(f"\nTotal opportunities: {len(ebs_opps)}")
    else:
        print("No EBS optimization opportunities found")
    print()
    
    # Recommendations
    print("RECOMMENDATIONS")
    print("-" * 80)
    print("1. Review and terminate underutilized instances")
    print("2. Delete unattached EBS volumes")
    print("3. Migrate GP2 volumes to GP3 for cost savings")
    print("4. Implement auto-scaling policies")
    print("5. Use Spot instances for non-critical workloads")
    print()

if __name__ == "__main__":
    generate_report()