#!/bin/bash

TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo "Deploying Network Stress (iperf3)..."
oc apply -f /opt/okd-lab/tools/iperf3-network-load.yaml

echo "Deploying Compute (stress-ng)..."
oc apply -f /opt/okd-lab/tools/stressng-compute-load.yaml

echo "------------------------------------------------------"
echo "Tests started at: ${TIMESTAMP}"
