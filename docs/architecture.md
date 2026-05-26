# Architecture

## Host Machine

| Component | Detail |
|---|---|
| CPU | Intel i9-9900K |
| RAM | 32GB |
| OS | Windows 10 |
| Hypervisor | VMware Workstation Pro 25H2 |
| Network | VMnet8 NAT — 192.168.168.0/24, gateway 192.168.168.1 |
| DHCP | Disabled on VMware — handled by DC01 |

---

## Virtual Machines

### DC01 — Domain Controller
| Setting | Value |
|---|---|
| OS | Windows Server 2022 |
| IP | 192.168.168.10 (static) |
| Roles | AD DS, DNS, DHCP |
| Forest | mylab.local |
| UPN Suffix | (your tenant).onmicrosoft.com |
| Extras | Wazuh agent, WinRM enabled, Entra Connect |

### WIN11-01 — Endpoint
| Setting | Value |
|---|---|
| OS | Windows 11 Enterprise |
| IP | 192.168.168.50 (DHCP from DC01) |
| Domain | mylab.local |
| Extras | Wazuh agent, RDP + WinRM enabled |

### Wazuh VM — SIEM
| Setting | Value |
|---|---|
| OS | Ubuntu 22.04 |
| IP | 192.168.168.20 (static) |
| Stack | Wazuh 4.11 all-in-one (manager, indexer, dashboard) |
| Dashboard | https://192.168.168.20 |
| Integration | Custom Python script → TheHive |

### TheHive VM — Incident Response
| Setting | Value |
|---|---|
| OS | Ubuntu 22.04 |
| IP | 192.168.168.40 (static) |
| Stack | TheHive 5.5.3, Cassandra 4.1.11, Elasticsearch 7.17.29 |
| Dashboard | http://192.168.168.40:9000 |

### Kali-01 — Offensive / Automation
| Setting | Value |
|---|---|
| OS | Kali Linux 2026.1 |
| IP | 192.168.168.30 (static) |
| Role | Ansible control node, offensive testing |
| Tools | Ansible, Terraform, Azure CLI |

### ESXi-01 — Nested Hypervisor
| Setting | Value |
|---|---|
| OS | VMware ESXi 8.0.2 |
| IP | 192.168.168.60 (static) |
| Purpose | Nested virtualisation practice |

---

## Azure

| Resource | Detail |
|---|---|
| Tenant | (your tenant).onmicrosoft.com |
| Subscription | Azure for Students |
| Entra ID | Free tier |
| Terraform RG | terraform-lab-rg (East US) |
| Terraform VNet | terraform-lab-vnet (10.0.0.0/16) |
| Terraform Subnet | terraform-lab-subnet (10.0.1.0/24) |
| Hybrid Identity | jsmith synced from mylab.local via Entra Connect |

---

## Network Diagram

```
Internet
    │
VMnet8 NAT (192.168.168.0/24)
    │
    ├── 192.168.168.10   DC01        (AD DS / DNS / DHCP / Entra Connect)
    ├── 192.168.168.20   Wazuh VM    (SIEM)
    ├── 192.168.168.30   Kali-01     (Ansible / offensive)
    ├── 192.168.168.40   TheHive VM  (IR)
    ├── 192.168.168.50   WIN11-01    (endpoint)
    └── 192.168.168.60   ESXi-01     (nested hypervisor)
```
