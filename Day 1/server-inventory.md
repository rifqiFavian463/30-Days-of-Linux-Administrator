# Linux Server Inventory & Health Assessment

**Project:** Day 01 — Linux Server Health Check  
**Assessment date:** 28 December 2026  
**Report generated:** 28 December 2026, 04:52:03 UTC  
**Environment:** Ubuntu Server running in Oracle VirtualBox  
**Assessment type:** Initial system inventory and baseline health check

---

## 1. Executive Summary

The server is an Ubuntu 26.04.1 LTS virtual machine named `UBUNTUTest`, running on Oracle VirtualBox. The initial inspection found that the system is operational: the network interface is up, the root filesystem has substantial free capacity, inode utilization is low, and systemd reports no failed units.

The VM is allocated **2 virtual CPUs** and approximately **3.3 GiB of RAM**. At the time of inspection, approximately **2.4 GiB of memory was available**. The VM has no swap configured.

The root filesystem (`/dev/sda2`) has a capacity of 40 GB and is approximately 14% utilized. The server has active listeners for SSH (22), HTTP (80), and local MySQL endpoints (3306 and 33060). MySQL is bound to loopback (`127.0.0.1`), so those database listeners are not listening on the VM's external IPv4 interface in this snapshot.

**Overall assessment:** The server is operational for the current lab workload. No immediate disk-capacity or failed-service issue was identified. Before using it for a production workload, the administrator should review the absence of swap, confirm that exposed services are intentional, review CPU vulnerability information, and establish monitoring and backup policies.

## 2. Server Information

| Parameter | Observed value |
|---|---|
| Hostname | `UBUNTUTest` |
| Operating system | Ubuntu 26.04.1 LTS |
| OS codename | `resolute` |
| Kernel | `7.0.0-48-generic` |
| Architecture | `x86-64` |
| Virtualization | Oracle VirtualBox |
| Hardware model | VirtualBox |
| Network interface | `enp0s3` |
| Assessment uptime | 44 minutes |

The system is a virtual machine rather than a physical server. Resource values reported by Linux therefore represent the resources assigned to the VM, not the full hardware capacity of the host laptop.

## 3. CPU Assessment

| Parameter | Observed value |
|---|---|
| CPU model reported to guest | Intel(R) Core(TM) i7-10750H CPU @ 2.60GHz |
| Logical CPUs available to VM | 2 |
| Cores per socket reported to guest | 2 |
| Threads per core reported to guest | 1 |
| CPU architecture | x86_64 |

The VM has two logical CPUs available. This is sufficient for the current learning environment and light services, but it is a deliberately limited allocation compared with the host processor.

### CPU security observations

The `lscpu` report includes CPU vulnerability status. Most listed entries were reported as not affected or mitigated. However:

- **Speculative Store Bypass** was reported as `Vulnerable`.
- **SRBDS** was reported as `Unknown: Dependent on hypervisor status`.

These entries should be treated as items for further verification, not as proof that the VM has been compromised. The administrator should check the applicable Ubuntu kernel and security advisories, confirm the host/hypervisor patch status, and follow the vendor-recommended mitigation guidance. Do not change kernel mitigation settings without understanding the performance and security implications.

## 4. Memory Assessment

| Parameter | Observed value |
|---|---:|
| Total RAM | 3.3 GiB |
| Used RAM | 938 MiB |
| Free RAM | 2.0 GiB |
| Buffers/cache | 593 MiB |
| Available RAM | 2.4 GiB |
| Swap | 0 B |

### Analysis

At the time of collection, the system reported approximately 2.4 GiB of available memory. This indicates that memory pressure was not apparent from this single snapshot.

No swap space was configured or available. This is not automatically a fault, particularly in a small lab VM, but it is an operational consideration. For a database or production server, the memory and swap policy should be selected according to the operating system and database vendor guidance, workload, and monitoring requirements.

A single `free -h` sample cannot establish long-term memory health. Memory and swap usage should be monitored over time, especially while running database workloads.

## 5. Storage Assessment

### 5.1 Filesystem utilization

| Filesystem | Type | Size | Used | Available | Usage | Mount point |
|---|---|---:|---:|---:|---:|---|
| `/dev/sda2` | ext4 | 40 GB | 5.2 GB | 32 GB | 14% | `/` |

The root filesystem has approximately 32 GB available. At the time of inspection, utilization was low and there was no immediate capacity concern.

The report also lists several `tmpfs` mounts. These are memory-backed temporary filesystems and should not be interpreted as additional persistent disk capacity.

### 5.2 Inode utilization

| Filesystem | Total inodes | Used | Free | Usage |
|---|---:|---:|---:|---:|
| `/dev/sda2` | 2.5M | 157K | 2.4M | 7% |

Inode utilization is approximately 7%, which is low. No immediate inode-exhaustion concern was identified.

### 5.3 Block devices

The main disk is reported as `sda`, with the root filesystem on partition `sda2`, formatted as ext4. The report also shows a `sda1` partition without a filesystem or mount point displayed in this output, plus a virtual optical device `sr0`.

The `loop` devices are associated with mounted Snap packages and are expected in this type of Ubuntu installation.

**Storage conclusion:** The root filesystem and inode capacity are healthy in this snapshot. Continue monitoring disk growth, logs, application files, and future database data files.

## 6. Network Assessment

### 6.1 Network interface

| Interface | State | IPv4 address |
|---|---|---|
| `lo` | UNKNOWN (loopback) | `127.0.0.1/8` |
| `enp0s3` | UP | `10.0.2.15/24` |

The primary interface `enp0s3` is up and has the IPv4 address `10.0.2.15/24`.

### 6.2 Routing

The default route is:

| Parameter | Value |
|---|---|
| Default gateway | `10.0.2.2` |
| Interface | `enp0s3` |
| Source address | `10.0.2.15` |

The address and gateway are consistent with a typical VirtualBox NAT network. The route table also contains a route for `192.168.1.1` via the NAT gateway; its purpose should be confirmed against the VM's actual network configuration if that route is unexpected.

**Network conclusion:** The primary interface is up and a default route is present. This inventory does not, by itself, prove end-to-end DNS or internet connectivity. Those should be tested separately when required.

## 7. Listening Ports & Service Exposure

The following listeners were present in the report:

| Protocol | Local address | Port | Initial interpretation |
|---|---|---:|---|
| TCP | `0.0.0.0` | 22 | SSH listening on all IPv4 interfaces |
| TCP | `0.0.0.0` | 80 | HTTP service listening on all IPv4 interfaces |
| TCP | `127.0.0.1` | 3306 | MySQL listener bound to loopback |
| TCP | `127.0.0.1` | 33060 | MySQL X Protocol listener bound to loopback |
| TCP | `127.0.0.53` | 53 | Local DNS stub resolver |
| TCP | `127.0.0.54` | 53 | Local DNS stub resolver |
| UDP | `127.0.0.53` / `127.0.0.54` | 53 | Local DNS stub resolver |
| UDP | `10.0.2.15` | 68 | DHCP client |
| UDP | `127.0.0.1` / `::1` | 323 | Local time service |

### Analysis and security notes

- SSH on port 22 and HTTP on port 80 are listening on all IPv4 interfaces. Confirm that both are required and protected by the intended firewall and VirtualBox network configuration.
- MySQL ports 3306 and 33060 are bound to `127.0.0.1`. This means the listeners accept local connections through loopback rather than listening on the VM's external IPv4 address. This is a useful exposure-reduction measure for a database intended to accept local application connections.
- A listening socket does not automatically mean that it is reachable from the internet. Actual reachability also depends on routing, firewall rules, NAT, and port-forwarding configuration.
- The inventory identifies ports, but does not conclusively identify every owning process. If a listener is unexpected, inspect it with a process-aware command such as `sudo ss -tulpn` and verify the associated service.

## 8. Service Assessment

The command `systemctl --failed --no-pager` returned:

```text
0 loaded units listed.
```

No failed systemd units were reported at the time of assessment.

This is a positive result, but it does not prove that every application is functioning correctly. A service can be inactive by design, or an application can experience errors while its systemd unit remains active. Critical services should be checked individually and their logs reviewed.

## 9. Uptime and Load Average

| Parameter | Observed value |
|---|---|
| Uptime | 44 minutes |
| Logged-in users | 2 |
| Load average (1 minute) | 0.08 |
| Load average (5 minutes) | 0.11 |
| Load average (15 minutes) | 0.04 |
| Logical CPUs | 2 |

The reported load averages are low relative to the two logical CPUs assigned to the VM. This suggests that the system was lightly loaded during the observation window.

Load average is not a CPU utilization percentage. It represents the average number of tasks running or waiting in relevant states. It should be interpreted alongside CPU count, process activity, I/O wait, and trends over time.

Because the VM had been running for only 44 minutes, this result is a short observation rather than a long-term performance baseline.

## 10. Findings and Risk Assessment

| Area | Finding | Assessment |
|---|---|---|
| OS and kernel | Ubuntu 26.04.1 LTS, kernel `7.0.0-48-generic` | Informational; verify support and compatibility for intended workloads |
| CPU allocation | 2 logical CPUs | Suitable for current light lab use |
| CPU vulnerability report | Speculative Store Bypass marked vulnerable; SRBDS status unknown | Review vendor and hypervisor advisories |
| Memory | 2.4 GiB available at collection time | No immediate pressure indicated |
| Swap | No swap configured | Review policy before database/production use |
| Root filesystem | 14% utilized, around 32 GB available | Healthy at collection time |
| Inodes | 7% utilized | Healthy at collection time |
| Network | Interface up; default route present | Basic configuration appears operational |
| SSH / HTTP | Listening on all IPv4 interfaces | Confirm intended exposure and firewall controls |
| MySQL | Ports 3306 and 33060 bound to loopback | Restricted to local interface in this snapshot |
| systemd | No failed units reported | Positive result; verify critical services individually |
| Load average | Low relative to 2 logical CPUs | Light load during this short observation |

## 11. Recommendations

1. **Establish a recurring health-check baseline.** Run the inventory periodically and compare CPU, memory, disk, inode, load, and service status over time.
2. **Review swap policy.** The VM currently has no swap. Decide whether swap is appropriate for the intended workload and follow the OS/database vendor's guidance.
3. **Review network exposure.** Confirm that SSH and HTTP are required on all interfaces. Apply firewall rules and VirtualBox NAT/port-forwarding rules according to the intended access model.
4. **Preserve MySQL's local binding unless remote access is explicitly required.** If remote database access is ever needed, plan authentication, network restrictions, firewall policy, and encrypted transport rather than simply exposing the port.
5. **Investigate CPU vulnerability notices.** Check current Ubuntu security information and the host/hypervisor patch level. Document any applicable mitigation.
6. **Monitor storage growth.** Pay particular attention to system logs, application files, MySQL data, and future Oracle database files.
7. **Verify critical services and logs.** A zero failed-unit count is useful, but individual service status and logs should also be checked.
8. **Create and test backups before production use.** A health check is not a backup strategy. Establish backup retention and perform restore tests.
9. **Validate application connectivity.** Test DNS, routing, firewall behavior, and application-to-database connectivity separately from this inventory.

## 12. Conclusion

The initial health check indicates that `UBUNTUTest` is operational and has adequate free disk space, low inode utilization, available memory, a working network interface, and no systemd units reported as failed.

The main items requiring consideration before a more demanding or production-like workload are the VM's limited allocation of two virtual CPUs, the absence of swap, service exposure on ports 22 and 80, and the CPU vulnerability status reported by the guest.

This assessment is a point-in-time baseline from a virtual lab. It should not be represented as a production certification or a long-term performance assessment. The next step is to retain this report as a baseline and compare it with subsequent health checks.

---

## Appendix — Evidence and Commands

The report was generated using the following checks:

| Purpose | Command |
|---|---|
| Host and OS details | `hostnamectl` |
| Distribution details | `cat /etc/os-release` |
| Kernel release | `uname -r` |
| CPU details | `lscpu` |
| Memory and swap | `free -h` |
| Uptime and load | `uptime` |
| Filesystem usage | `df -hT` |
| Inode usage | `df -ih` |
| Block devices | `lsblk -f` |
| Network addresses | `ip -br address` |
| Routing table | `ip route` |
| Listening sockets | `ss -tuln` |
| Failed systemd units | `systemctl --failed --no-pager` |

**Source evidence:** `server-health-report-20261228-045203.txt`  
**Assessment note:** All measured values in this document are taken from that report. Recommendations and interpretations are assessment guidance based on those observations.
