# Wazuh → TheHive Integration

## Overview

Wazuh generates security alerts which are forwarded in real time to TheHive as cases. This was implemented using a custom Python integration script following Wazuh's native integration format.

**Result: 57+ alerts demonstrated flowing end-to-end.**

---

## Components

| Component | Location | Purpose |
|---|---|---|
| Python script | `/var/ossec/integrations/custom-thehive.py` | Parses Wazuh alert JSON, creates TheHive case via API |
| Bash wrapper | `/var/ossec/integrations/custom-thehive` | Entry point called by Wazuh — passes alert data to Python script |
| ossec.conf block | `/var/ossec/etc/ossec.conf` | Tells Wazuh to call the integration on alert |

---

## ossec.conf Integration Block

```xml
<integration>
  <name>custom-thehive</name>
  <hook_url>http://192.168.168.40:9000</hook_url>
  <api_key>YOUR_THEHIVE_API_KEY</api_key>
  <alert_format>json</alert_format>
</integration>
```

---

## How It Works

```
Wazuh detects event on agent (DC01 or WIN11-01)
        ↓
Wazuh manager generates alert JSON
        ↓
ossec.conf integration block fires custom-thehive bash wrapper
        ↓
Bash wrapper calls custom-thehive.py with alert data
        ↓
Python script POSTs to TheHive API at port 9000
        ↓
TheHive creates a new case in the SOC organisation
```

---

## TheHive Setup

- Organisation: `SOC`
- Integration user created with API key (not admin account)
- Cases appear automatically — no manual triage needed to receive

---

## Key Decisions

**Why a custom script rather than a built-in integration?**
Wazuh ships with some integrations but not a native TheHive 5.x one. The custom script gives full control over which fields map to which TheHive case fields and allows future customisation (e.g. severity mapping, tag injection).

**Why a bash wrapper?**
Wazuh's integration system calls a script by filename. The bash wrapper is the named entry point — it handles the call from Wazuh and delegates to the Python script. This matches Wazuh's expected integration pattern.

---

## Troubleshooting Notes

- TheHive's Elasticsearch service shows as stopped — this is expected. Cassandra handles TheHive's database; Elasticsearch is not used in this configuration.
- Cassandra must be started via `cassandra-manual.service`, not standard systemd
- Java on the TheHive VM must remain on Java 11 — upgrading breaks Cassandra
