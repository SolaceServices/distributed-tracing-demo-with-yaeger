#!/bin/bash

echo "=== Solace Distributed Tracing Troubleshooting Script ==="
echo

# Check if services are running
echo "1. Checking service status..."
docker-compose ps
echo

# Check collector logs
echo "2. Checking OpenTelemetry Collector logs..."
docker-compose logs --tail=50 otel-collector
echo

# Check Solace logs for telemetry
echo "3. Checking Solace logs for telemetry messages..."
docker-compose logs --tail=50 solace | grep -i telemetry
echo

# Check if Solace is sending telemetry
echo "4. Checking if Solace is sending telemetry to collector..."
docker-compose logs solace | grep -i "otlp\|telemetry\|trace"
echo

# Test OTLP endpoint
echo "5. Testing OTLP HTTP endpoint..."
curl -s http://localhost:4318/ || echo "OTLP HTTP endpoint not accessible"
echo

# Check network connectivity
echo "6. Checking network connectivity..."
docker network ls | grep solace-tracing
echo

# Check if Jaeger is receiving traces
echo "7. Checking Jaeger logs..."
docker-compose logs --tail=20 jaeger
echo

echo "=== Troubleshooting Complete ==="
echo
echo "Next steps:"
echo "1. Restart services: docker-compose down && docker-compose up -d"
echo "2. Check Solace admin UI: http://localhost:8088"
echo "3. Check Jaeger UI: http://localhost:16686"
echo "4. Use SDKPerf to publish messages and check for traces" 