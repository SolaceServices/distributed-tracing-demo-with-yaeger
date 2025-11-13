#!/bin/bash

echo "=== Testing OpenTelemetry Collector Configuration ==="
echo

# Check if Solace receiver is available
echo "1. Checking available receivers in OTel Collector..."
docker-compose exec otel-collector otelcol-contrib components | grep -i solace
echo

# Test configuration
echo "2. Testing configuration..."
docker-compose exec otel-collector otelcol-contrib --config=/etc/otel-collector-config.yaml --dry-run
echo

# Check collector logs
echo "3. Checking collector logs..."
docker-compose logs --tail=20 otel-collector
echo

# Check if Solace is accessible
echo "4. Testing connectivity to Solace..."
docker-compose exec otel-collector ping -c 3 solace
echo

# Check Solace queues
echo "5. Checking Solace telemetry queues..."
docker-compose exec solace solacectl queue list | grep telemetry
echo 