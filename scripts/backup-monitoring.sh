#!/bin/bash

# Backup Monitoring and Alerting Script
# Author: Uthrapathy M

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Configuration
SLACK_WEBHOOK=${SLACK_WEBHOOK_URL:-""}
EMAIL=${NOTIFICATION_EMAIL:-""}

check_backup_status() {
    print_info "Checking Velero backup status..."
    
    # Get recent backups
    RECENT_BACKUPS=$(velero backup get --output json)
    
    # Parse JSON and check for failures
    FAILED_BACKUPS=$(echo "$RECENT_BACKUPS" | jq -r '.items[] | select(.status.phase == "Failed") | .metadata.name')
    
    if [ -n "$FAILED_BACKUPS" ]; then
        print_error "Failed backups detected:"
        echo "$FAILED_BACKUPS"
        send_alert "Velero Backup Failure" "The following backups failed:\n$FAILED_BACKUPS"
        return 1
    else
        print_success "All recent backups successful"
    fi
    
    # Check backup age
    LAST_BACKUP=$(velero backup get --output json | jq -r '.items | sort_by(.status.completionTimestamp) | last | .metadata.name')
    LAST_BACKUP_TIME=$(velero backup get --output json | jq -r '.items | sort_by(.status.completionTimestamp) | last | .status.completionTimestamp')
    
    CURRENT_TIME=$(date -u +%s)
    BACKUP_TIME=$(date -u -d "$LAST_BACKUP_TIME" +%s)
    TIME_DIFF=$((CURRENT_TIME - BACKUP_TIME))
    
    # Alert if last backup is older than 24 hours
    if [ $TIME_DIFF -gt 86400 ]; then
        print_error "Last backup is older than 24 hours"
        send_alert "Backup Age Alert" "Last successful backup: $LAST_BACKUP at $LAST_BACKUP_TIME"
        return 1
    else
        print_success "Backup age is within acceptable range"
    fi
}

check_backup_size() {
    print_info "Checking backup sizes..."
    
    # Get backup sizes
    BACKUPS=$(velero backup get --output json)
    
    echo "$BACKUPS" | jq -r '.items[] | "\(.metadata.name): \(.status.totalBytes // 0) bytes"'
    
    # Check for unusually small backups
    SMALL_BACKUPS=$(echo "$BACKUPS" | jq -r '.items[] | select(.status.totalBytes < 1000000) | .metadata.name')
    
    if [ -n "$SMALL_BACKUPS" ]; then
        print_error "Unusually small backups detected:"
        echo "$SMALL_BACKUPS"
    fi
}

send_alert() {
    local title=$1
    local message=$2
    
    # Send to Slack if webhook is configured
    if [ -n "$SLACK_WEBHOOK" ]; then
        curl -X POST "$SLACK_WEBHOOK" \
            -H 'Content-Type: application/json' \
            -d "{\"text\": \"*$title*\n$message\"}"
    fi
    
    # Send email if configured
    if [ -n "$EMAIL" ]; then
        echo -e "$message" | mail -s "$title" "$EMAIL"
    fi
}

# Main execution
echo "=== Velero Backup Monitoring ==="
echo "Timestamp: $(date)"
echo ""

check_backup_status
check_backup_size

echo ""
echo "=== Monitoring Complete ==="