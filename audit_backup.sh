#!/bin/bash
# Description: Audits a directory for large or sensitive files, logs findings, and creates a timestamped archive.
# Usage: ./audit_backup.sh <target_directory>

target_dir="$1"

# Ensure logs and archive directories exist
mkdir -p logs archive

echo -e "\e[34m[INFO]\e[0m Scanning folder: $target_dir"

# Top 5 largest files
echo -e "\e[34m[INFO]\e[0m Logging top 5 largest files..."
find "$target_dir" -type f -exec du -h {} + | sort -rh | head -5 > logs/largest_files.txt
echo -e "\e[32m[SUCCESS]\e[0m Top 5 largest files saved to logs/largest_files.txt"

# Sensitive/large/log/key files
echo -e "\e[34m[INFO]\e[0m Searching for large, log, or key files (excluding DEBUG)..."
find "$target_dir" \( -size +1M -o -name "*.log" -o -name "*.key" \) | grep -vi 'debug' > logs/findings.txt
echo -e "\e[32m[SUCCESS]\e[0m Filtered file results saved to logs/findings.txt"

# Archive
timestamp=$(date +%F-%H%M)
echo -e "\e[34m[INFO]\e[0m Creating archive (excluding .bin)..."
# This version preserves the full path in the archive:
tar --exclude='*.bin' -czf "archive/$(basename "$target_dir")-$timestamp.tar.gz" "$target_dir"
# Alternative: archive only the folder name and its contents (no full path)
#tar --exclude='*.bin' -czf "archive/$(basename "$target_dir")-$timestamp.tar.gz" -C "$(dirname "$target_dir")" "$(basename "$target_dir")"


echo -e "\e[32m[DONE]\e[0m Archive created: archive/$(basename "$target_dir")-$timestamp.tar.gz"

# Disk space summary
{
    echo "Disk usage of target folder:"
    du -sh "$target_dir"
    echo
    echo "Available disk space on system:"
    df -h /
} > logs/summary.txt
echo -e "\e[32m[SUCCESS]\e[0m Summary saved to logs/summary.txt"

# Final success message
echo -e "\e[32m All tasks completed successfully.\e[0m"

#Bonus / Alternate tested snippets (keep for reference) 

#du -ah "$target_dir" | sort -rh | head -5 > logs/largest_files.txt  this code includes the entire directory as 1 of 5 options

#tar -czf "archive/$(basename "$target_dir")-$timestamp.tar.gz" "$target_dir"  this version has .bin

