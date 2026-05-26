# Hybrid Identity — On-Prem AD + Azure Entra ID

## Overview

DC01 runs Microsoft Entra Connect with Password Hash Sync, creating a hybrid identity environment where on-prem AD users are visible and usable in Azure Entra ID.

---

## What Was Configured

### On DC01 (On-Premises)
- Active Directory forest: `mylab.local`
- UPN suffix added matching Azure tenant: `(your tenant).onmicrosoft.com`
- Entra Connect installed and configured
- Sync method: **Password Hash Sync**
- Test user **John Smith** (`jsmith@mylab.local`) created and synced

### In Azure
- Entra ID Free tier
- `jsmith` visible in Entra ID as `jsmith@(your tenant).onmicrosoft.com`
- Hybrid identity confirmed working

---

## How Entra Connect Works

```
On-Premises AD (mylab.local)
        │
        │  Entra Connect reads AD objects
        │  and syncs them to Azure
        ↓
Azure Entra ID
        │
        │  User exists in both places
        │  Password hash synced (not plaintext)
        ↓
User can sign into Azure services
with their on-prem AD password
```

---

## Sync Types Used

| Type | What It Does |
|---|---|
| Full sync | Syncs all objects on first run |
| Delta sync | Syncs only changes — runs on schedule |

To manually trigger a delta sync:
```powershell
# Run on DC01
Start-ADSyncSyncCycle -PolicyType Delta
```

---

## Key Decisions

**Why Password Hash Sync over Pass-Through Authentication?**
PHS is simpler, doesn't require additional infrastructure, and works even if the on-prem environment is offline. Appropriate for a lab environment.

**Why add a UPN suffix?**
Azure requires that UPNs match the verified domain. Adding the `.onmicrosoft.com` suffix to AD allows jsmith's UPN to match what Azure expects without needing a custom domain.

---

## What This Enables

- Single set of credentials for on-prem and cloud resources
- Foundation for Conditional Access policies in Entra
- Required prerequisite for Intune Hybrid Azure AD Join
- Maps directly to AZ-104 and SC-300 exam scenarios
