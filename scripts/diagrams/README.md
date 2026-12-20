# Diagrams

Every image in the repo lives in [`docs/images/`](../../docs/images/), and nothing else does. This folder holds what draws them.

To change a diagram that has a script, edit the script, run it, then make the SVG render on GitHub:

```sh
python3 scripts/diagrams/overview.py
scripts/diagrams/svg-for-github.py docs/images/overview.svg
```

GitHub serves SVGs opened on their own with a policy that blocks embedded images and fonts, so `svg-for-github.py` inlines each icon and adds system font fallbacks. It's safe to run more than once.

| Image | What it shows | Drawn by |
| --- | --- | --- |
| [overview.svg](../../docs/images/overview.svg) | Platform overview | [overview.py](overview.py) |
| [vending.svg](../../docs/images/vending.svg) | Multi-cloud account vending | [vending.py](vending.py) |
| [map.svg](../../docs/images/map.svg) | Repository architecture | [map.py](map.py) |
| [logging.svg](../../docs/images/logging.svg) | Logging and detection | [logging.py](logging.py) |
| [identity.svg](../../docs/images/identity.svg) | Identity and access: people, pipelines, AI agents and break-glass | [identity.py](identity.py) |
| [network.svg](../../docs/images/network.svg) | Network, private by default: edge, inspection, hubs and failover in all three clouds | [network.py](network.py) |
| [resilience.svg](../../docs/images/resilience.svg) | Resilience: recovery tiers, backups and CPS 230 in all three clouds | [resilience.py](resilience.py) |
| [social.png](../../docs/images/social.png) | GitHub social preview | By hand |

The social preview is uploaded by hand under Settings, Social preview. Keep its content inside GitHub's 80px safe border.

## Style

Every image follows one spec, so the set reads as one piece of work. Check a new or changed image against it before it goes in.

**As built.** Draw everything as if it's already built. No "target state", "planned", "proposed" or built-versus-not markers on any image. Gaps between the images and the code go to GitHub issues, not onto the images.

**Content rules.** From the overview reviews; they apply to every image.

1. Lead with the category and show the tool as the example ("SIEM: Sentinel").
2. Put a small tool name beside or under any logo a reader may not know.
3. Show shared things once, not in every cloud.
4. Keep rows even: the same number of items per cloud, one-line labels.
5. Use plain text lines, not rows of small chips.
6. Check every box against the repo before it goes in.
7. Point to the image that covers a topic ("→ network image") instead of repeating it.
8. Use official icons, and teal outline icons where none exist.

**Wording rules.** Only fact fixes, terminology and real readability gains, never a layout redesign for wording alone.

1. Use current product names: "Microsoft Foundry", not "Azure AI Foundry".
2. AWS and Google Cloud sign-in is "Entra ID federation", not "Entra SSO".
3. Say "primary and recovery regions". Don't imply native region pairing or automatic failover.
4. Make the production approval explicit, for example "Plan, approve and apply".
5. Say "no long-lived deployment credentials", not "no keys".
6. Say "protected against unauthorised changes", not absolutes like "can't be turned off".
7. Post-quantum is "readiness" and "where supported", never full coverage.
8. Control mappings say "Mapped to ..." and "Not certified".
9. Service labels under icons use weight 600.
10. Privileged access is "through PIM, with independent emergency access".
11. Name emergency accounts as emergency accounts ("Emergency Global Administrators"), held with hardware security keys and "independent of federation and the primary vault". Azure's still live in Entra ID, so never say "outside Entra".
12. Deny controls "restrict", they don't "block": "SCP restricts access key creation", "IAM deny restricts unauthorised changes".
13. Standing access is "No standing admin, except emergency accounts".
14. Use full product names, such as "Workload Identity Federation pool", and name both halves of federation: "SAML federation, SCIM provisioning".
15. If a pill's wording won't fit on one line, wrap it onto two. Don't cut the agreed wording or shrink the type.
16. Data residency says "Australian customer data": "Singapore holds no Australian customer data", never just "no customer data".
17. Evidence integrity is a "Signed evidence manifest": SHA-256 hashes recorded in a manifest that is digitally signed. Don't say "signed hash".
18. Name how a tool authenticates, not who trusts whom: "Federated IAM role for Sentinel ingestion", "Pulls using workload identity federation".
19. Microsoft security products take the full name ("Microsoft Defender for AI Services"), and Azure and Entra ID log settings are plural ("diagnostic settings").

**Layout lessons.** From the vending and repository map reviews.

1. When all three clouds share a structure, draw it once as capability rows and put the cloud logos in the header. Keep per-cloud columns only for what really differs.
2. Say a shared fact once, under the cloud cards, not on each card ("Each deploy identity: OIDC trust scoped to the approved repo and deployment context").
3. Keep new vending and brownfield onboarding apart. Existing estates are never drawn as new tenants.
4. Name what flows between layers in one plain line ("tenants consume platform outputs without modifying the platform").
5. Folder tags: numbered deployment layers are solid teal, other folders outlined, so capability rows never read as a deployment order.
6. Show every approval at the step where it happens ("Prod approval, after change authorisation").
7. Prefer "applicable" to "every" unless the check really runs on everything.
8. If a title doesn't fit at 18px, widen its column or cut words. Never shrink the type.
9. Use each vendor's own product names in its column. No shorthand borrowed from another cloud ("Application Load Balancer" in Google Cloud, not "ALB").
10. Draw traffic only through the controls it really passes. Public edge traffic goes to private origins, not through the central firewall, unless the design routes it there.
11. Draw management and policy services (Network Manager, IPAM) apart from the traffic path, or leave them out.
12. Arrows never cross. Feed several columns from one shared bar with short straight arrows, not long buses. Where a crossing can't be avoided, the line hops over.
13. Keep conditions in the wording: "where supported", "supported dedicated links", "approved WAF endpoints".
14. No decoration that needs explaining: no legend keys for a single box style, no offset shadow layers.
15. RTO, RPO and retention are bank-defined targets. Label them so, never as CPS 230 thresholds.
16. A recovery point under a day comes from replication, not from backups alone. Say which.
17. Failover routes traffic to healthy recovery capacity. Nothing is "moved".
18. CPS 230 wording is "operational tolerance levels" for critical operations.

**Canvas and colour.** 1800px wide, height as the content needs. Off-white paper (#F6F7F5), white cards with a light rule (#DDE3E0), ink text (#111716), teal (#0B6B74) as the only accent, amber only for failure paths and alerts. No gradients, no navy, no background pattern.

**Title.** "Multi-cloud landing zones: <topic>" at 38px bold, top left, with a one-line subtitle under it. The legend sits top right, on the title line.

**Type scale.** Geist for text, Geist Mono for paths and small labels. Nothing under 14px.

| Use | Size |
| --- | --- |
| Title | 38 |
| Section or lane name | 24 |
| Card heading | 18 |
| Body | 16 |
| Subtitle | 18 |
| Sub-lines, chips, pills, arrow labels | 14 |

Keep text short. If a card overflows at these sizes, cut words, don't shrink the type. Write "and", never "&".

**Words.** Say "workload network" (or "workload networks"), never "team network". A team owns a workload; the network belongs to the workload.

**Clouds.** When an image compares clouds, each cloud is a tinted column with its logo and name as the header: AWS #FFF6E8 / #EDC27E, Azure #EDF4FC / #A4C6EA, Google Cloud #EEF7F0 / #A9D6B6. Clouds always run AWS, Azure, Google Cloud, left to right.

**Lanes.** Each row of a lane-based image starts with a lane card on the left: a tinted card (#EEF5F5, rule #B9D6D8) with the lane's icon or number, its name at 24px and a two or three line sub-line.

**Steps and sections.** Numbered teal circles (white number) mark steps or sections, in reading order.

**Arrows.** One system for every image: 2.4px strokes, round caps and joins, bends rounded at radius 10, and a 12px filled arrowhead in the line's colour. Use `seg()` and `rp()` from [network.py](network.py).

| Line | Style | Means |
| --- | --- | --- |
| Solid teal (#0B6B74) | One head | Main flow, ingress, logs, authentication |
| Dashed teal, "7 5" | One head, or both for hybrid links | Alternate or emergency route, findings, hybrid links |
| Dotted teal, "1 5" at 3px | One head | Applies to, or policy checks |
| Solid slate (#3F4A47) | One head | Egress to the internet |
| Dotted slate, "1 5" at 3px | Both heads | Between clouds |

Arrow labels are Geist Mono 14px teal, beside the line, never on it.

**Pills.** Teal pill with a shield for a control or approval gate; amber pill with a warning or bell for a failure path or alert.

**Icons.** Official vendor icons, 26 to 28px in cards and 36 to 48px in headers. Outline icons are teal at the same sizes.

**Footer.** No footer label. Only the repo link, `github.com/euginevd/landing-zones`, in Geist Mono 14px teal, bottom right.

Icons in [icons/](icons/) come from the official AWS Architecture Icons, Azure icons and Google Cloud icons, plus each tool's own logo. AWS, Microsoft Azure and Google Cloud names and logos are trademarks of Amazon.com, Inc., Microsoft Corporation and Google LLC, used only to identify each platform and its services.
