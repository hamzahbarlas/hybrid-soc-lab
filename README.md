# Enterprise Homelab

A self-built hybrid enterprise lab environment demonstrating identity, endpoint management, SIEM/IR, infrastructure-as-code, and security automation. Built on VMware Workstation Pro with 6 VMs and integrated with Microsoft Azure.

---

## What I Built

| Area | Technology | Status |
|---|---|---|
| Hybrid Identity | AD DS + Microsoft Entra Connect (Password Hash Sync) | ✅ |
| SIEM | Wazuh 4.11 (manager + indexer + dashboard) | ✅ |
| Incident Response | TheHive 5.5.3 + Cassandra + Elasticsearch | ✅ |
| Alert Pipeline | Wazuh → TheHive (custom Python integration, 613+ alerts) | ✅ |
| Threat Detection | MITRE ATT&CK mapping, CVE scanning, compliance checks | ✅ |
| IaC — Cloud | Terraform (Azure resource group, VNet, subnet) | ✅ |
| IaC — On-Prem | Ansible (Windows baseline + Linux service check roles) | ✅ |
| Endpoint | Windows 11 Enterprise, domain-joined, Wazuh agent active | ✅ |
| Nested Hypervisor | VMware ESXi 8.0.2 (nested in Workstation) | ✅ |
| Offensive/Testing | Kali Linux 2026.1, Ansible control node | ✅ |

---

## Architecture

```
Host: i9-9900K, 32GB RAM, Windows 10, VMware Workstation Pro 25H2
NAT subnet: 192.168.168.0/24 — DHCP handled by DC01

├── DC01          192.168.168.10   Windows Server 2022 — AD DS, DNS, DHCP, Entra Connect
├── WIN11-01      192.168.168.50   Windows 11 Enterprise — endpoint, Wazuh agent
├── Wazuh VM      192.168.168.20   Ubuntu 22.04 — Wazuh 4.11 all-in-one SIEM
├── TheHive VM    192.168.168.40   Ubuntu 22.04 — TheHive 5.5.3 IR platform
├── Kali-01       192.168.168.30   Kali Linux 2026.1 — Ansible control node
└── ESXi-01       192.168.168.60   VMware ESXi 8.0.2 — nested hypervisor

Cloud
└── Azure (Entra ID Free + Azure for Students)
    ├── Hybrid identity — users synced via Entra Connect
    └── Terraform — resource group, VNet (10.0.0.0/16), subnet (10.0.1.0/24)
```

---

## Screenshots

### Wazuh — Both Agents Active
![Wazuh Agents](screenshots/wazuh-agents-summary.png)
DC01 and WIN11-01 both reporting active to the Wazuh manager on v4.11.2.

### Wazuh — Vulnerability Dashboard
![Vulnerability Dashboard](screenshots/wazuh-vulnerability-dashboard.png)
24 Critical, 1,166 High, 465 Medium CVEs detected on DC01. Real CVEs including CVE-2021-26414, CVE-2022-22017.

### Wazuh — Threat Hunting Events
![Threat Hunting](screenshots/wazuh-threat-hunting-events.png)
568 security events captured from DC01 in the last 24 hours including logon/logoff, authentication events.

### Wazuh — MITRE ATT&CK Detection on WIN11
![MITRE ATT&CK](screenshots/wazuh-mitre-attack-win11.png)
147 MITRE ATT&CK mapped events on WIN11 including T1078 (Defense Evasion, Persistence, Privilege Escalation), T1110 (Credential Access), T1531 (Impact).

### TheHive — 613 Alerts from Wazuh
![TheHive Alerts](screenshots/thehive-alerts-613.png)
613 alerts forwarded from Wazuh into TheHive in real time via custom Python integration.

### TheHive — Alert Detail
![TheHive Alert Detail](screenshots/thehive-alert-detail.png)
Full Wazuh alert JSON inside TheHive showing CIS benchmark compliance mappings across GDPR, PCI DSS, NIST 800-53, and TSC. Severity: HIGH, TLP:AMBER.

### Azure Entra ID — Hybrid Identity
![Entra Users](screenshots/entra-users-hybrid-sync.png)
John Smith synced from on-prem AD (mylab.local) to Azure Entra ID via Entra Connect with Password Hash Sync.

### Ansible — Playbook Run
![Ansible Run](screenshots/ansible-playbook-run.png)
Master playbook running against DC01, TheHive, and Wazuh — checking services, pending updates, registry baseline, and WinDefend/WazuhSvc status.

---

## Key Integrations

### Wazuh → TheHive Alert Pipeline
Wazuh generates security alerts forwarded in real time to TheHive as cases via a custom Python integration script and bash wrapper. 613+ alerts demonstrated flowing end-to-end.

```
Wazuh agent (DC01 / WIN11-01)
    ↓ detects event
Wazuh manager generates alert JSON
    ↓ ossec.conf integration fires
Custom bash wrapper → Python script
    ↓ POST to TheHive API
TheHive creates case in SOC organisation
```

See [`docs/wazuh-thehive-integration.md`](docs/wazuh-thehive-integration.md)

### Hybrid Identity — On-Prem AD → Azure Entra ID
DC01 runs Entra Connect with Password Hash Sync. On-prem AD users visible in both environments simultaneously, enabling hybrid SSO scenarios and a foundation for Conditional Access.

See [`docs/hybrid-identity.md`](docs/hybrid-identity.md)

### Ansible Automation
Kali-01 acts as the Ansible control node targeting Windows (WinRM/NTLM) and Linux (SSH) machines. Vault-encrypted inventory. Two roles: `linux_service_check` and `windows_baseline`.

See [`ansible/`](ansible/)

### Terraform — Azure IaC
Terraform provisions Azure networking from code. Resource group, VNet, and subnet deployed via `terraform apply`. Resources were deprovisioned after the lab to manage Azure for Students credit — the code remains fully functional and can be redeployed at any time.

See [`terraform/`](terraform/)

---

## Repo Structure

```
homelab/
├── README.md
├── docs/
│   ├── architecture.md
│   ├── wazuh-thehive-integration.md
│   └── hybrid-identity.md
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/
│   │   └── hosts.ini          (template — no real credentials)
│   ├── playbooks/
│   │   └── site.yml
│   └── roles/
│       ├── linux_service_check/
│       └── windows_baseline/
├── terraform/
│   ├── main.tf
│   └── terraform.tfvars.template
├── powershell/
│   └── Check-Wazuh.ps1
└── screenshots/
```

---

## Certifications This Lab Maps To

| Cert | Relevant Lab Work |
|---|---|
| AZ-104 Azure Administrator | Terraform, Entra Connect, hybrid identity, Azure networking |
| SC-200 Security Operations | Wazuh SIEM, TheHive IR, MITRE ATT&CK, alert pipeline |
| MD-102 Endpoint Administrator | WIN11-01 management, Wazuh agent, domain join, WinRM |

---

## Notes

- All credentials in config files are placeholders — see each file for `YOUR_*` variables
- Ansible inventory is a sanitised template; live inventory was Ansible Vault encrypted
- Terraform state not committed (`.gitignore`)
- Azure Terraform resources deprovisioned after lab — redeployable with `terraform apply`
