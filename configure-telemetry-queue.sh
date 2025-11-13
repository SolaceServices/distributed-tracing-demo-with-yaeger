#!/bin/bash

# Script to configure Solace telemetry queue for OTEL collector access

echo "Configuring #telemetry-trace queue..."

docker exec solace-tracing bash -c 'cat << "EOF" | /usr/sw/loads/currentload/bin/cli -A
enable
configure
message-vpn default
queue #telemetry-trace
permission all consume
ingress
no shutdown
exit
exit
exit
exit
end
show queue #telemetry-trace
exit
EOF' 2>&1

echo ""
echo "Configuration complete!"
echo ""
echo "Verifying queue configuration via SEMP API..."
docker exec solace-tracing bash -c "curl -s -u admin:admin 'http://localhost:8080/SEMP/v2/monitor/msgVpns/default/queues/%23telemetry-trace' | grep -oE '\"(queueName|ingressEnabled|egressEnabled|permission)\":\"[^\"]*\"|\"(queueName|ingressEnabled|egressEnabled|permission)\":(true|false)'" 2>/dev/null

echo ""
echo "Done!"

