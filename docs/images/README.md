# Images

The README diagrams are draw.io files, except the vending workflow and the repository map, which are drawn by [src/vending.py](src/vending.py) and [src/repo-map.py](src/repo-map.py) from the icons and fonts in [src/](src/): edit the script, run it with `python3`, then the same `svg-for-github.py` step. Open the `.drawio` file in [draw.io](https://www.drawio.com/) (desktop, web or the VS Code extension), edit it, then export it over the `.svg` beside it: File, Export as, SVG, with "Include a copy of my diagram" off and a 40px border. Then run `scripts/docs/svg-for-github.py docs/images/*.svg`. GitHub serves SVGs opened on their own with a policy that blocks embedded images and fonts, so the script inlines each icon and adds system font fallbacks.

| Diagram | Source | Export |
| --- | --- | --- |
| End-to-end architecture | [architecture.drawio](architecture.drawio) | [architecture.svg](architecture.svg) |
| Multi-cloud account vending | [src/vending.py](src/vending.py) | [vending.svg](vending.svg) |
| Repository architecture | [src/repo-map.py](src/repo-map.py) | [repo-map.svg](repo-map.svg) |
| AWS platform layers | [aws-layers.drawio](aws-layers.drawio) | [aws-layers.svg](aws-layers.svg) |
| Azure platform layers | [azure-layers.drawio](azure-layers.drawio) | [azure-layers.svg](azure-layers.svg) |
| Google Cloud platform layers | [gcp-layers.drawio](gcp-layers.drawio) | [gcp-layers.svg](gcp-layers.svg) |
| AWS network | [aws-network.drawio](aws-network.drawio) | [aws-network.svg](aws-network.svg) |
| AWS identity and deploy trust | [aws-identity.drawio](aws-identity.drawio) | [aws-identity.svg](aws-identity.svg) |
| Azure network | [azure-network.drawio](azure-network.drawio) | [azure-network.svg](azure-network.svg) |
| Azure identity and deploy trust | [azure-identity.drawio](azure-identity.drawio) | [azure-identity.svg](azure-identity.svg) |
| Google Cloud network | [gcp-network.drawio](gcp-network.drawio) | [gcp-network.svg](gcp-network.svg) |
| Google Cloud identity and deploy trust | [gcp-identity.drawio](gcp-identity.drawio) | [gcp-identity.svg](gcp-identity.svg) |

The diagrams follow one design system: an off-white paper background (#F6F7F5), white cards with a light rule (#DDE3E0), ink text (#111716), a teal accent (#0B6B74) used sparingly, Geist for all text and Geist Mono for small labels, and no background pattern. Keep text short and at 13px or more. The exported SVGs embed those fonts (SIL Open Font Licence), and fall back to system sans fonts where GitHub blocks them.

The social preview is in [`../assets/`](../assets/) and is uploaded by hand under Settings, Social preview. Keep its content inside GitHub's 80px safe border.

Icons come from the official AWS Architecture Icons, the Azure icon set shipped with draw.io, and the Google Cloud icons shipped with draw.io. AWS, Microsoft Azure and Google Cloud names and logos are trademarks of Amazon.com, Inc., Microsoft Corporation and Google LLC, used only to identify each platform and its services. ServiceNow, GitHub, HashiCorp Terraform, Python, Open Policy Agent, Microsoft Sentinel, Datadog, JFrog and Venafi names and logos belong to their owners and are used only to identify those tools.
