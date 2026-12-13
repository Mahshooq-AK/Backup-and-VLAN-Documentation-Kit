# Backup and VLAN Documentation Kit

> **New to this?** Read the [step-by-step PDF guide](Backup-and-VLAN-Documentation-Kit-Guide.pdf). It is written for beginners.

Two practical helpers for infrastructure documentation:

1. **`New-VlanDocumentation.ps1`** turns a VLAN plan CSV into a clean Markdown document and checks it for mistakes: duplicate IDs, invalid subnets, overlapping subnets and gateways outside their subnet.
2. **A Veeam backup verification checklist** for daily, monthly and quarterly restore testing.

## Safe by design
- The script only reads a CSV and writes Markdown. It never connects to a switch, firewall or backup server.
- The sample uses made-up private addresses. Keep your real plan out of the repository (the `output/` folder is git-ignored).

## Usage
```powershell
.\New-VlanDocumentation.ps1 -Path .\vlans-example.csv
```
Output: `output\vlan-documentation.md`

## License
MIT
