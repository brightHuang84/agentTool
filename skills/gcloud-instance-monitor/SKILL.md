---
name: gcloud-instance-monitor
description: 'Monitor and auto-manage GCloud instances. Use for: continuously monitoring GCloud instances by name prefix, automatically starting stopped instances, and managing instance lifecycle. Useful for automated CI/CD deployments and long-running task monitoring.'
argument-hint: 'Optional: provide custom PREFIX (default: texttovideo-task) and WAIT_TIME in seconds (default: 300)'
---

# GCloud Instance Monitor Skill

Automated monitoring and lifecycle management for GCloud compute instances with prefix-based filtering.

## When to Use

- **Continuous monitoring**: Keep tabs on GCloud instances during long-running processes
- **Auto-recovery**: Automatically restart stopped instances without manual intervention
- **CI/CD integration**: Trigger from deployment pipelines to ensure compute infrastructure stays alive
- **Cost optimization**: Detect and restart instances while maintaining spot pricing benefits
- **Production support**: Monitor critical workloads identified by naming conventions

## Capabilities

- **Prefix-based filtering**: Monitors instances matching a specific name prefix (e.g., `texttovideo-task`)
- **State-driven actions**: Different behaviors for RUNNING, STOPPED, and TERMINATED states
- **Auto-restart**: Automatically starts stopped instances with error handling
- **Continuous polling**: Configurable wait intervals between checks
- **Exit on absence**: Gracefully terminates monitoring if no matching instances exist

## Quick Start

### Basic Usage

```bash
chmod +x monitor_gcloud_instance.sh
./monitor_gcloud_instance.sh
```

### Background Operation

```bash
nohup ./monitor_gcloud_instance.sh > monitor.log 2>&1 &
```

### With Custom Parameters

Edit the script and modify these variables:
- `PREFIX`: Instance name prefix to match (default: `texttovideo-task`)
- `WAIT_TIME`: Seconds to wait between checks (default: `300`)

## How It Works

### Monitoring Loop

1. **Query GCloud**: Fetch all instances matching the prefix
2. **Check Existence**: If none found, exit gracefully
3. **Evaluate State**:
   - **RUNNING**: Sleep for WAIT_TIME, then loop
   - **STOPPED/TERMINATED**: Start the instance, sleep, then loop
   - **Unknown**: Sleep for WAIT_TIME, then loop
4. **Repeat**: Continuous monitoring until interrupted

### Instance Startup

- Uses `gcloud compute instances start` with zone-awareness
- Handles startup failures gracefully (logs but continues monitoring)
- Retries on next cycle (configurable via WAIT_TIME)

## Script Location

[monitor_gcloud_instance.sh](./scripts/monitor_gcloud_instance.sh)

## Configuration

Edit these variables in the script:

```bash
PREFIX="texttovideo-task"    # Instance name prefix
WAIT_TIME=300                # Wait time in seconds (5 minutes)
```

## Output Format

All messages include status indicators:
- 🔍 Information gathering
- ✅ Successful operations
- ❌ Errors and failures
- 🛑 Stop/warning states
- ⏱️ Timing operations
- 📊 Status updates

## Integration Examples

### Cron Job (Periodic Monitoring)

```bash
# Check every hour
0 * * * * /path/to/monitor_gcloud_instance.sh >> /var/log/gcloud-monitor.log 2>&1
```

### Systemd Service

Create `/etc/systemd/system/gcloud-monitor.service`:

```ini
[Unit]
Description=GCloud Instance Monitor
After=network.target

[Service]
Type=simple
ExecStart=/path/to/monitor_gcloud_instance.sh
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable gcloud-monitor
sudo systemctl start gcloud-monitor
```

### Docker/Kubernetes

Mount the script and run as a sidecar container with GCloud credentials configured.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `gcloud: command not found` | Install GCloud SDK and add to PATH |
| Permission denied | Run `chmod +x monitor_gcloud_instance.sh` |
| No instances detected initially | Verify instance prefix matches (default: `texttovideo-task`) |
| Startup failures | Check GCloud permissions and quotas via `gcloud compute instances list` |
| Script hanging | Press Ctrl+C to stop; adjust WAIT_TIME if needed |

## Prerequisites

- GCloud SDK installed and configured
- Authenticated GCloud account with compute instance permissions
- Linux/macOS environment (bash shell)

## Related Resources

- [GCloud Compute Documentation](https://cloud.google.com/compute/docs)
- [GCloud Instances Management](https://cloud.google.com/compute/docs/instances)
- [GCloud CLI Reference](https://cloud.google.com/sdk/gcloud/reference)
