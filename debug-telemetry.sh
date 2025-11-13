#!/bin/bash

echo "=== Solace Telemetry Debugging Script ==="
echo

# 1. Check if services are running
echo "1. Service Status:"
docker-compose ps
echo

# 2. Check collector logs for connection details
echo "2. OpenTelemetry Collector Logs (last 30 lines):"
docker-compose logs --tail=30 otel-collector
echo

# 3. Check Solace logs for telemetry-related messages
echo "3. Solace Logs (telemetry related):"
docker-compose logs solace | grep -i "telemetry\|queue\|bind\|connect" | tail -20
echo

# 4. Check if telemetry queue exists
echo "4. Checking Solace queues:"
docker-compose exec solace solacectl queue list | grep -i telemetry
echo

# 5. Check queue details if it exists
echo "5. Telemetry queue details (if exists):"
docker-compose exec solace solacectl queue show "#telemetry-default" 2>/dev/null || echo "Queue not found or not accessible"
echo

# 6. Check network connectivity
echo "6. Network connectivity test:"
docker-compose exec otel-collector ping -c 3 solace
echo

# 7. Check if collector can reach Solace SMF port
echo "7. Testing SMF port connectivity:"
docker-compose exec otel-collector nc -zv solace 55555
echo

# 8. Check Solace admin interface for telemetry settings
echo "8. Solace admin interface accessible at: http://localhost:8088"
echo "   Login: admin/admin"
echo "   Check: System > Telemetry"
echo

# 9. Test with a simple message
echo "9. Testing with SDKPerf:"
echo "   Run: ./sdkperf_java.sh -cip tcp://localhost:55333 -cu default@default -ptl test/1 -mn 1"
echo

echo "=== Debug Complete ==="
echo
echo "Next steps:"
echo "1. Check Solace admin UI for telemetry configuration"
echo "2. Verify the telemetry queue exists and is accessible"
echo "3. Check if the collector has proper permissions to bind to the queue"
echo "4. Look for any authentication or connection errors in logs" 