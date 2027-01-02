#!/bin/bash

THRESHOLD=80
MOUNT_POINT="/srv/storage"

USAGE=$(df -P "$MOUNT_POINT" | awk 'NR==2 {
    gsub("%", "", $5);
    print $5
}')

if [ -z "$USAGE" ]; then
    echo "ERROR: Unable to read disk usage."
    exit 1
fi

echo "Disk Monitoring Report"
echo "Mount Point : $MOUNT_POINT"
echo "Usage       : ${USAGE}%"
echo "Threshold   : ${THRESHOLD}%"

if [ "$USAGE" -ge "$THRESHOLD" ]; then
    echo "WARNING: Disk usage has reached the threshold!"
else
    echo "STATUS: Disk usage is normal."
fi
