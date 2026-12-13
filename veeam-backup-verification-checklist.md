# Backup verification checklist (Veeam Backup & Replication)

A weekly and quarterly routine. Tick each item and note the date. Never store credentials or repository paths with secrets in this document.

## Daily or weekly
- [ ] All jobs from the last run show Success (not Warning or Failed)
- [ ] Failed or warning jobs have a ticket and an owner
- [ ] Repository free space is above your threshold (for example 20%)
- [ ] Offsite or copy jobs finished
- [ ] Backup server and proxies are healthy and patched

## Monthly
- [ ] Restore one file from a recent backup and open it
- [ ] Restore one VM to an isolated network and confirm it boots
- [ ] Review retention settings against the backup policy
- [ ] Check that new servers are included in a job

## Quarterly
- [ ] Run a full recovery test of a critical system and record the time taken against your RTO
- [ ] Verify that the configuration backup of the backup server itself exists and can be restored
- [ ] Review who has access to the backup console and repositories
- [ ] Confirm at least one copy is offline, immutable or otherwise protected from ransomware

## Record
| Date | Test | System | Result | Time to restore | Tester |
| :-- | :-- | :-- | :-- | :-- | :-- |
