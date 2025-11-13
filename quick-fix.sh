#!/bin/bash

echo "================================================"
echo "OTEL Collector → Solace Connection Fix Script"
echo "================================================"
echo ""

# Step 1: Fix the queue configuration
echo "Step 1: Configuring #telemetry-trace queue..."
echo "  - Setting consume permission..."
echo "  (Note: Ingress is disabled by design - telemetry queues are system-managed)"
echo ""

# Set permission
RESPONSE=$(docker exec solace-tracing curl -s -X PATCH -u admin:admin \
  -H "Content-Type: application/json" \
  "http://localhost:8080/SEMP/v2/config/msgVpns/default/queues/%23telemetry-trace" \
  -d '{"permission":"consume"}' 2>&1)

echo "API Response:"
echo "$RESPONSE" | grep -o '"responseCode":[0-9]*' || echo "$RESPONSE"
echo ""

# Step 2: Verify the configuration
echo "Step 2: Verifying queue configuration..."
docker exec solace-tracing curl -s -u admin:admin \
  "http://localhost:8080/SEMP/v2/monitor/msgVpns/default/queues/%23telemetry-trace" 2>/dev/null | \
  grep -oE '"(queueName|permission)":"[^"]*"'
echo ""

# Step 3: Restart OTEL collector
echo "Step 3: Restarting OTEL collector..."
docker-compose restart otel-collector
echo ""

# Step 4: Wait for services to stabilize
echo "Step 4: Waiting 5 seconds for services to stabilize..."
sleep 5
echo ""

# Step 5: Check connection status
echo "Step 5: Checking OTEL collector logs..."
docker-compose logs --tail=20 otel-collector | grep -i "solace\|error\|started\|receiver"
echo ""

echo "================================================"
echo "Fix Complete!"
echo "================================================"
echo ""
echo "Next steps:"
echo "1. Check OTEL collector logs: docker-compose logs -f otel-collector"
echo "2. Generate test traffic on Solace to create telemetry"
echo "3. Check Jaeger UI at http://localhost:16686 for traces"
echo ""
echo "If you still don't see a connection, check FIX-TELEMETRY-CONNECTION.md"
echo "for manual configuration steps via Solace Web Admin UI."

