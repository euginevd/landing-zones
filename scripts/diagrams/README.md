# Diagrams

Every image in the repo lives in [`docs/images/`](../../docs/images/), and nothing else does. This folder holds what draws them.

To change a diagram that has a script, edit the script, run it, then make the SVG render on GitHub:

```sh
python3 scripts/diagrams/vending.py
scripts/diagrams/svg-for-github.py docs/images/vending.svg
```

GitHub serves SVGs opened on their own with a policy that blocks embedded images and fonts, so `svg-for-github.py` inlines each icon and adds system font fallbacks. It's safe to run more than once.

| Image | What it shows | Drawn by |
| --- | --- | --- |
| [overview.svg](../../docs/images/overview.svg) | End-to-end architecture | To be redrawn |
| [vending.svg](../../docs/images/vending.svg) | Multi-cloud account vending | [vending.py](vending.py) |
| [map.svg](../../docs/images/map.svg) | Repository architecture | [map.py](map.py) |
| [aws-layers.svg](../../docs/images/aws-layers.svg) | AWS platform layers | To be redrawn |
| [aws-network.svg](../../docs/images/aws-network.svg) | AWS network | To be redrawn |
| [aws-identity.svg](../../docs/images/aws-identity.svg) | AWS identity and deploy trust | To be redrawn |
| [azure-layers.svg](../../docs/images/azure-layers.svg) | Azure platform layers | To be redrawn |
| [azure-network.svg](../../docs/images/azure-network.svg) | Azure network | To be redrawn |
| [azure-identity.svg](../../docs/images/azure-identity.svg) | Azure identity and deploy trust | To be redrawn |
| [gcp-layers.svg](../../docs/images/gcp-layers.svg) | Google Cloud platform layers | To be redrawn |
| [gcp-network.svg](../../docs/images/gcp-network.svg) | Google Cloud network | To be redrawn |
| [gcp-identity.svg](../../docs/images/gcp-identity.svg) | Google Cloud identity and deploy trust | To be redrawn |
| [social.png](../../docs/images/social.png) | GitHub social preview | By hand |

Images marked "To be redrawn" were made in draw.io and have no editable source in the repo now. Each gets its own script here when it's redrawn. Their old `.drawio` files are in git history if ever needed.

The social preview is uploaded by hand under Settings, Social preview. Keep its content inside GitHub's 80px safe border.

## Style

The diagrams follow one design system: an off-white paper background (#F6F7F5), white cards with a light rule (#DDE3E0), ink text (#111716), a teal accent (#0B6B74) used sparingly, numbered teal circles for steps, Geist for all text and Geist Mono for small labels, and no background pattern. Keep text short and at 13px or more. The footer reads "Reference architecture". The SVGs embed those fonts from [fonts/](fonts/) (SIL Open Font Licence), and fall back to system sans fonts where GitHub blocks them.

Icons in [icons/](icons/) come from the official AWS Architecture Icons, Azure icons and Google Cloud icons, plus each tool's own logo. AWS, Microsoft Azure and Google Cloud names and logos are trademarks of Amazon.com, Inc., Microsoft Corporation and Google LLC, used only to identify each platform and its services.
