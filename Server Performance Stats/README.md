# 📊 Server Performance Stats Analyzer

Author: Youssef Elnaggar

A lightweight, robust Bash script for analyzing real-time Linux server performance metrics. 

This project demonstrates a foundational understanding of operating system observability by interfacing directly with virtual kernel filesystems (`/proc`) and native process tables, entirely avoiding brittle stream-parsing of interactive tools like `top`.

---

## 🎯 Objective

The goal of this project is to build a dependency-free infrastructure monitoring tool that can be executed on any Linux machine. It serves as an educational bridge between raw kernel telemetry and high-level system administration, providing immediate visibility into:

* **CPU Utilization** (Calculated via raw tick deltas)
* **Memory & Disk Usage** (Percentage-based consumption)
* **Process Profiling** (Top consumers of CPU and RAM)
* **Security Auditing** (Failed SSH login attempts)
* **System Health** (Uptime, Load Averages, and OS specifics)

---

## 🛠️ Technical Solution & Usage

### Prerequisites
* A Linux-based operating system.
* Bash shell.
* *(Optional)* `sudo` privileges to view restricted security logs.

### Installation & Execution
```bash
# 1. Make the script executable
chmod +x server-stats.sh

# 2. Run the script
./server-stats.sh

# 3. Run with elevated privileges (required for security log parsing)
sudo ./server-stats.sh

```

### How It Works Under the Hood

This script adheres to strict shell-scripting best practices (`set -o pipefail`, POSIX-compliant shebangs) and ensures graceful degradation if certain binaries or permissions are missing.

1. **The CPU Delta Method:** Instead of relying on `top -bn1` (which formats output inconsistently across different `procps` versions), the script reads `/proc/stat` directly. It takes a snapshot of all CPU ticks (user, system, idle, iowait), sleeps for 0.5 seconds, and takes a second snapshot. By calculating the mathematical delta between these two states, it derives an exact, universal CPU usage percentage.
2. **Native Process Sorting:** The script utilizes the kernel's process table directly via `ps --sort=-%cpu` and `ps --sort=-%mem`, eliminating the need to pipe output into secondary sorting binaries, thereby reducing computational overhead.
3. **Floating-Point Arithmetic:** Bash lacks native floating-point math. The script leverages `awk` to process memory and disk percentages, ensuring compatibility on minimal cloud images that might lack the `bc` (Basic Calculator) package.

---

## 🌍 Real-World Reflection: From Scripts to Distributed Systems

While this script is highly effective for ad-hoc debugging on a single node, modern backend architectures and distributed systems require a more automated, scalable approach to observability. The concepts demonstrated in this script—reading kernel metrics and evaluating resource consumption—form the exact foundation of enterprise telemetry.

### The Modern Observability Stack

In production environments, operations teams do not SSH into servers to run Bash scripts. Instead, they deploy an automated observability stack:

#### 1. The Scraper (Prometheus & Node Exporter)

Instead of printing to a terminal, binaries like the **Prometheus Node Exporter** run continuously in the background. They read the exact same virtual files (`/proc/stat`, `/proc/meminfo`) as this script.

* **How it scales:** Rather than human-readable text, the Exporter formats the data as Time-Series metrics and exposes them over an HTTP `/metrics` endpoint. A central Prometheus server then periodically "pulls" (scrapes) this data from hundreds of nodes simultaneously.

#### 2. The Visualization Layer (Grafana)

Prometheus stores the raw time-series data, but **Grafana** makes it visible. It connects to the Prometheus database and translates the mathematical deltas into real-time heatmaps, line charts, and gauges, acting as the dynamic visual equivalent of this script's terminal output.

#### 3. Managed Cloud Alternatives (AWS CloudWatch)

For teams relying entirely on managed cloud infrastructure, providers offer built-in equivalents. **AWS CloudWatch** acts as both the scraper and the visualization layer. The underlying hypervisor monitors basic CPU and Network I/O, while an OS-level CloudWatch Agent can be installed to monitor internal kernel metrics like RAM and Disk usage, feeding them directly into cloud dashboards.

#### Telemetry vs. Auditing

It is important to distinguish performance telemetry (what this script and Prometheus do) from API auditing. Tools like **AWS CloudTrail** are designed to log control-plane actions (e.g., "Which user terminated this database instance?"), whereas our focus here is strictly on system performance and internal resource utilization.
