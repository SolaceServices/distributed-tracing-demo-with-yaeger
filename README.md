# Distributed Tracing with Solace, OpenTelemetry Collector, and Jaeger

This project provides a complete distributed tracing solution using Solace PubSub+ broker, OpenTelemetry Collector, and Jaeger for trace visualization and analysis.

## Architecture Overview

```
┌─────────────────┐    ┌──────────────────────┐    ┌─────────────────┐
│   Applications  │───▶│ OpenTelemetry        │───▶│     Jaeger      │
│                 │    │ Collector            │    │   (Backend)     │
└─────────────────┘    └──────────────────────┘    └─────────────────┘
                              │
                              ▼
                       ┌─────────────────┐
                       │   Solace        │
                       │   PubSub+       │
                       │   Broker        │
                       └─────────────────┘
```

## Components

### 1. Solace PubSub+ Broker
- **Image**: `solace/solace-pubsub-standard:latest`
- **Purpose**: Message broker for distributed messaging
- **Features**: 
  - WebSocket messaging
  - MQTT support
  - REST messaging
  - AMQP support
  - Built-in telemetry capabilities

### 2. OpenTelemetry Collector
- **Image**: `otel/opentelemetry-collector-contrib:latest`
- **Purpose**: Collect, process, and export telemetry data
- **Features**:
  - Receives traces from applications via OTLP
  - Receives traces from Solace broker
  - Processes and batches traces
  - Exports to Jaeger backend

### 3. Jaeger Backend
- **Image**: `jaegertracing/all-in-one:latest`
- **Purpose**: Distributed tracing system for monitoring and troubleshooting
- **Features**:
  - Trace collection and storage
  - Web UI for trace visualization
  - Query and search capabilities

## Quick Start

### Prerequisites
- Docker and Docker Compose installed
- At least 8GB of available memory (Solace requires 6-7GB)

### 1. Clone and Navigate
```bash
cd distributed-tracing-yaeger
```

### 2. Start the Services
```bash
docker-compose up -d
```

### 3. Verify Services
```bash
docker-compose ps
```

### 4. Access the Services

| Service | URL | Description |
|---------|-----|-------------|
| Solace Admin | http://localhost:8088 | Web-based administration console |
| Jaeger UI | http://localhost:16686 | Trace visualization and analysis |
| Solace WebSocket | ws://localhost:8008 | WebSocket messaging endpoint |
| OTLP gRPC | localhost:4317 | OpenTelemetry Protocol gRPC receiver |
| OTLP HTTP | localhost:4318 | OpenTelemetry Protocol HTTP receiver |

## Configuration

### Solace Broker Configuration
- **Admin Username**: `admin`
- **Admin Password**: `admin`
- **Max Connections**: 1000
- **Memory Limit**: 7GB
- **Shared Memory**: 2GB

### OpenTelemetry Collector Configuration
The collector is configured via `otel-collector-config.yaml` with:
- **Receivers**: Solace broker and OTLP (gRPC/HTTP)
- **Processors**: Memory limiter, resource attribution, and batching
- **Exporters**: OTLP to Jaeger and debug logging

### Jaeger Configuration
- **OTLP Enabled**: Yes
- **Storage**: In-memory (all-in-one mode)
- **UI Port**: 16686

## Port Mappings

| Host Port | Container Port | Service | Purpose |
|-----------|----------------|---------|---------|
| 8088 | 8080 | Solace | Web administration |
| 55333 | 55555 | Solace | SMF messaging |
| 8008 | 8008 | Solace | WebSocket messaging |
| 1883 | 1883 | Solace | MQTT |
| 8000 | 8000 | Solace | REST messaging |
| 5672 | 5672 | Solace | AMQP |
| 9000 | 9000 | Solace | Health check |
| 16686 | 16686 | Jaeger | Web UI |
| 14250 | 4317 | Jaeger | OTLP gRPC |
| 14268 | 4318 | Jaeger | OTLP HTTP |
| 4317 | 4317 | OTel Collector | OTLP gRPC receiver |
| 4318 | 4318 | OTel Collector | OTLP HTTP receiver |
| 8888 | 8888 | OTel Collector | Prometheus metrics |

## Usage Examples

### 1. Send Traces via OTLP gRPC
```bash
# Using curl to send OTLP HTTP traces
curl -X POST http://localhost:4318/v1/traces \
  -H "Content-Type: application/json" \
  -d '{
    "resourceSpans": [{
      "resource": {
        "attributes": [{"key": "service.name", "value": {"stringValue": "test-service"}}]
      },
      "scopeSpans": [{
        "spans": [{
          "traceId": "00000000000000000000000000000001",
          "spanId": "0000000000000001",
          "name": "test-span",
          "kind": 1,
          "startTimeUnixNano": "1640995200000000000",
          "endTimeUnixNano": "1640995201000000000"
        }]
      }]
    }]
  }'
```

### 2. Connect to Solace WebSocket
```javascript
// JavaScript example
const WebSocket = require('ws');
const ws = new WebSocket('ws://localhost:8008');

ws.on('open', function open() {
  console.log('Connected to Solace WebSocket');
});

ws.on('message', function message(data) {
  console.log('Received:', data);
});
```

### 3. View Traces in Jaeger
1. Open http://localhost:16686
2. Select a service from the dropdown
3. Set time range and click "Find Traces"
4. Click on any trace to view details

## Monitoring and Troubleshooting

### Check Service Status
```bash
# Check all services
docker-compose ps

# Check specific service logs
docker-compose logs solace
docker-compose logs otel-collector
docker-compose logs jaeger
```

### Health Checks
- **Solace**: http://localhost:9000/health-check/guaranteed-messaging
- **Jaeger**: http://localhost:16686
- **OTel Collector**: http://localhost:8888/metrics

### Common Issues

#### 1. Memory Issues
If Solace fails to start due to memory constraints:
```bash
# Increase Docker memory limit or reduce Solace memory in docker-compose.yml
```

#### 2. Port Conflicts
If ports are already in use:
```bash
# Check what's using the ports
lsof -i :8088
lsof -i :16686

# Modify ports in docker-compose.yml if needed
```

#### 3. Network Issues
If services can't communicate:
```bash
# Check network connectivity
docker network ls
docker network inspect distributed-tracing-yaeger_solace-tracing
```

## Stopping the Services
```bash
# Stop all services
docker-compose down

# Stop and remove volumes (WARNING: This will delete all data)
docker-compose down -v
```

## Development

### Modifying Configuration
- **Solace**: Modify environment variables in `docker-compose.yml`
- **OTel Collector**: Edit `otel-collector-config.yaml`
- **Jaeger**: Modify environment variables in `docker-compose.yml`

### Adding Custom Applications
1. Add your application service to `docker-compose.yml`
2. Connect it to the `solace-tracing` network
3. Configure your application to send traces to `otel-collector:4317` (gRPC) or `otel-collector:4318` (HTTP)

## Security Considerations

⚠️ **Important**: This setup is for development/demo purposes only. For production:

1. **Change default passwords** for Solace admin
2. **Enable TLS** for all communications
3. **Use secure networks** and firewalls
4. **Implement proper authentication** for Jaeger UI
5. **Use persistent storage** for Jaeger data
6. **Configure resource limits** appropriately

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is provided as-is for educational and development purposes.

## Support

For issues and questions:
- Check the troubleshooting section above
- Review Docker and service logs
- Consult the official documentation for each component:
  - [Solace PubSub+](https://docs.solace.com/)
  - [OpenTelemetry](https://opentelemetry.io/docs/)
  - [Jaeger](https://www.jaegertracing.io/docs/) 