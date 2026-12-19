# Images

The README diagrams are draw.io files. Open the `.drawio` file in [draw.io](https://www.drawio.com/) (desktop, web or the VS Code extension), edit it, then export it over the `.svg` beside it: File, Export as, SVG, with "Include a copy of my diagram" off and a 40px border. Then run `scripts/docs/svg-for-github.py docs/images/*.svg`. GitHub serves SVGs opened on their own with a policy that blocks embedded images and fonts, so the script inlines each icon and adds system font fallbacks.

| Diagram | Source | Export |
| --- | --- | --- |
| End-to-end architecture | [architecture.drawio](architecture.drawio) | [architecture.svg](architecture.svg) |
| Workload vending | [vending.drawio](vending.drawio) | [vending.svg](vending.svg) |

The diagrams follow one design system: an off-white paper background (#F6F7F5), white cards with a light rule (#DDE3E0), ink text (#111716), a teal accent (#0B6B74) used sparingly, Newsreader for headings, Geist for text and Geist Mono for labels. The exported SVGs embed those fonts (both SIL Open Font Licence), so they render the same on GitHub.

The social preview is in [`../assets/`](../assets/) and is uploaded by hand under Settings, Social preview. Keep its content inside GitHub's 80px safe border.

Icons come from the official AWS Architecture Icons, the Azure icon set shipped with draw.io, and the Google Cloud icons shipped with draw.io. AWS, Microsoft Azure and Google Cloud names and logos are trademarks of Amazon.com, Inc., Microsoft Corporation and Google LLC, used only to identify each platform and its services.
