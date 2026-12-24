# Incident response

| | |
| --- | --- |
| Use when | A high or critical finding from the cloud's security services or Sentinel, Model Armor blocking repeat attacks on an agent, or anyone suspecting a compromise |
| Who | SecOps leads, SRE on call assists, break-glass only if normal access is gone |

## Steps

1. Open an incident in ServiceNow and page SecOps. Severity follows the group's [incident levels](https://github.com/euginevd/reef-architecture/blob/main/risk/incidents.md#levels).
2. Triage, contain and preserve evidence with the cloud's tools:

   | Step | AWS | Azure | GCP |
   | --- | --- | --- | --- |
   | Triage | Security Hub and Detective in sec-security-tooling. Engage AWS Security Incident Response for high and critical | Sentinel (`law-lz-sentinel-syd`), with Defender XDR for identity and endpoints and Defender for AI services for agents | Sentinel, fed by SCC and the org log sink; SCC's attack path view and AI protection findings |
   | Contain (by pull request) | Quarantine security group, revoke sessions, disable keys | NSG deny, disable the identity, revoke sessions | Firewall deny, disable the service account, remove the project from its Agent Gateway |
   | Break-glass, only if the pipeline can't act in time | `lz-break-glass` role; every use alarms | Break-glass account; every sign-in alerts | Break-glass account; every sign-in alerts |
   | Evidence, in sec-forensics | EBS snapshots shared to sec-forensics; memory and logs to `lz-forensics-<account>` (Object Lock, seven years) | Disk snapshots to `rg-lz-forensics-syd`; memory and logs to `reeflzforensicssyd` (locked, seven years) | Disk snapshots to the forensics project; memory and logs to `reef-sec-forensics-evidence` (locked, seven years) |

3. Never analyse in the affected account, subscription or project.
4. Eradicate and recover through pull requests.
5. Notify: the affected company's risk team decides who has to be told, and sends each notice. The group's [deadlines](https://github.com/euginevd/reef-architecture/blob/main/compliance/deadlines.md) list every regulator and how long there is. The shortest is 12 hours from when the company becomes aware, so call the risk team as soon as an incident looks reportable.

## Preserve evidence

Object Lock stops deletion; the custody manifest ([decision 0076](../decisions/0076-evidence-custody.md)) proves who collected what, when, and that it hasn't changed since. [`scripts/custody.py`](../../scripts/custody.py) hashes each item at collection and signs a manifest with the forensics signing key in sec-forensics, so the cloud logs every signature and its signer. Only the forensics group can sign (SecOps through `lz-security` on AWS, the SOC group on Azure and Google Cloud), and any read of the evidence stores by someone outside it raises the Sentinel alert "Incident evidence read outside the forensics group".

| | AWS | Azure | GCP |
| --- | --- | --- | --- |
| `--signer` | `aws-kms` | `azure-kv` | `gcp-kms` |
| `--key` | `alias/lz-evidence-custody` | `kv-lz-forensics-syd/evidence-custody` | `projects/<forensics>/locations/australia-southeast1/keyRings/kr-evidence-custody-syd/cryptoKeys/evidence-custody/cryptoKeyVersions/1` |
| Signatures logged in | CloudTrail (`kms:Sign`) | Key Vault `AuditEvent`, in Sentinel | Cloud KMS Data Access logs, in Sentinel |
| Evidence reads logged in | The `lz-evidence-reads` trail, through Sentinel's AWS S3 connector | `StorageBlobLogs` | Cloud Storage Data Access logs |

1. **Collect.** Hash each item as it reaches the store, from a workstation signed in as the forensics group. A file (memory image, exported disk, log export) is hashed; a snapshot stays in the cloud, so record its ID with the checksum and metadata the cloud reports. Keep the manifest next to the evidence.

   ```sh
   scripts/custody.py collect --incident INC0012345 --by "<your name>" --cloud aws --account <source account> \
     --file memory.lime --signer aws-kms --key alias/lz-evidence-custody
   scripts/custody.py collect --incident INC0012345 --by "<your name>" --cloud aws --account <source account> \
     --snapshot snap-0abc --checksum "<as reported>" --meta volume=vol-0abc --signer aws-kms --key alias/lz-evidence-custody
   ```

   The script prints a line for the ServiceNow incident: paste it as a work note.
2. **Verify** before any analysis and before any hand-off. Verify checks every signature in the custody log against a public key you already trust, and re-hashes the file; one changed byte fails it.

   ```sh
   scripts/custody.py verify memory.lime.custody.json --file memory.lime --public-key custody-aws.pem
   ```

   Export each signing key's public key once (`scripts/custody.py public-key --signer aws-kms --key alias/lz-evidence-custody --out custody-aws.pem`), keep it in the forensics store and give it to legal separately. Never verify against a key taken from the manifest; `--fetch-key` reads it from the cloud instead.
3. **Hand off.** Every copy, analysis and return gets an entry, signed again with the same key. Each entry keeps the signature before it, so a rewritten or dropped entry fails `verify`. Paste the printed line into the incident too.

   ```sh
   scripts/custody.py handoff memory.lime.custody.json --action analyse --by "<your name>" --to "IR team" --public-key custody-aws.pem
   ```

4. **Export to legal.** Verify, record the `export-legal` hand-off, then send the evidence, its manifest and the public key. Legal, a regulator or an insurer can verify with the script and the public key alone, without cloud access.
5. **Logs as evidence.** A log export used in an incident carries its integrity check from [log delivery health](log-delivery-health.md#integrity-are-the-logs-intact): `aws cloudtrail validate-logs` over the incident window for CloudTrail, and the archive's immutability lock for Azure and Google Cloud. Save the output with the export and collect it like any other item.
6. **Second signature, by the end of 2028.** Each new record also gets an ML-DSA-87 signature from one key in AWS KMS, whichever cloud it came from, and `verify` checks both ([decision 0082](../decisions/0082-evidence-signing.md)). It isn't built yet, so until then there's one signature.

If the alert fires, find the matching hand-off in the custody log. With none, treat it as a breach of custody: record it in the incident and the manifest (`--action other`), and tell legal.

Set up once, with live accounts: point Sentinel's AWS S3 connector at the `lz-evidence-reads` queue (`evidence_custody` output of `platform/aws/40-security`), and turn on Sentinel UEBA with Entra ID, which the alert uses to tell who is in the forensics group. Without UEBA every read alerts.

## Verify

A clean Security Hub check (AWS), Defender for Cloud assessment (Azure) or SCC posture (GCP).

## After

A post-incident review within five working days. Fixes become issues, and lessons go in [docs/lessons.md](../lessons.md). For a misbehaving agent, see also the [AI kill switch](ai-kill-switch.md).
