#!/bin/bash

# Config
START_TIME="2026-06-19T20:10:00Z"
END_TIME="2026-06-19T20:40:00Z"
STEP="30s" # Time resolution for query, data is scraped every 30s

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_DIR="/opt/okd-lab/metrics/run-${TIMESTAMP}/"

mkdir -p "$OUTPUT_DIR"
echo "Created output directory: $OUTPUT_DIR"

# Find Prometheus Route and Bearer Token
PROM_URL="https://$(oc get route prometheus-k8s -n openshift-monitoring -o jsonpath='{.spec.host}')"
TOKEN="<Service_Account_Token>"

# Queries
declare -A QUERIES
QUERIES["node_cpu"]="sum(rate(node_cpu_seconds_total{mode!=\"idle\"}[2m])) by (instance)"
QUERIES["node_memory"]="node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes"

# Loop through and gather data
for METRIC_NAME in "${!QUERIES[@]}"; do
    echo "Gathering: $METRIC_NAME..."

    # Encode query string with jq
    QUERY_ENCODED=$(jq -nr --arg v "${QUERIES[$METRIC_NAME]}" '$v|@uri')

    curl -k -s -H "Authorization: Bearer $TOKEN" \
         "$PROM_URL/api/v1/query_range?query=${QUERY_ENCODED}&start=${START_TIME}&end=${END_TIME}&step=${STEP}" \
         > "${OUTPUT_DIR}/${METRIC_NAME}.json"

    # Check if the extracted file contains a valid "success" status
    if grep -q '"status":"success"' "${OUTPUT_DIR}/${METRIC_NAME}.json"; then
        echo "Saved successfully to ${OUTPUT_DIR}/${METRIC_NAME}.json"
    else
        echo "WARNING: Failed to extract $METRIC_NAME. Check query syntax or Prometheus availability."
    fi
done

echo "Metric extraction complete."
