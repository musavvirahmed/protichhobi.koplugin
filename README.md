# Protichhobi · প্রতিচ্ছবি

Turn your Kindle into a photo frame with a shared Google Photos album. Sync over Wi-Fi, then browse offline in KOReader. Choose a limit of 5 or 10 photos.

**[Download v0.1.1](https://github.com/musavvirahmed/protichhobi.koplugin/releases/tag/v0.1.1)** · [Installation](docs/installation.md) · [Troubleshooting](docs/troubleshooting.md) · [Changelog](CHANGELOG.md)

<table>
  <tr>
    <td width="33%" valign="top"><a href="docs/images/gallery.gif"><img src="docs/images/gallery.gif" alt="Browsing from a lotus field to a boatman, then switching from Photographic to Ordered and Natural"></a><br><sub>Tap either edge to browse.</sub></td>
    <td width="33%" valign="top"><a href="docs/images/controls.png"><img src="docs/images/controls.png" alt="Four previews of the boatman with Photographic selected"></a><br><sub>Tap the center to compare styles.</sub></td>
    <td width="33%" valign="top"><a href="docs/images/settings.png"><img src="docs/images/settings.png" alt="Album settings with album order, a ten-photo limit and manual sync"></a><br><sub>Choose what to sync and when.</sub></td>
  </tr>
</table>

## One photo, four e-ink styles

Look at the ripples behind the boatman in this photo from Bangladesh. Select a crop to open the full Kindle screenshot.

| Ordered | Newsprint | Photographic | Natural |
| :---: | :---: | :---: | :---: |
| [![Regular dot pattern](docs/images/ordered-detail.png)](docs/images/ordered.png) | [![Black and white stippling](docs/images/newsprint-detail.png)](docs/images/newsprint.png) | [![Portrait in 16 shades of gray](docs/images/photographic-detail.png)](docs/images/photographic.png) | [![Smooth grayscale portrait](docs/images/natural-detail.png)](docs/images/natural.png) |

## Getting started

1. Exit KOReader. Extract the release ZIP into `koreader/plugins/` and restart KOReader.
2. Open **Tools → Protichhobi**. Enter the code after `photos.app.goo.gl/` or paste the full album link, then tap **Save**.
3. Connect to Wi-Fi and tap **Sync now**. The gallery opens when the photos are ready.
4. Hold a photo and tap a preview to apply that style to the whole gallery. Tap the center and choose **Exit gallery** to save your place.

## Good to know

Tested on a Kindle Paperwhite 4 with KOReader 2026.07.02.

Protichhobi reads the shared album without a Google login. Changes to Google's sharing page can interrupt sync. **Keep the link private.** Anyone with it may see the album, and your Kindle stores the link and photos unencrypted.

[USB setup](docs/installation.md#usb-configuration) · [Sync, privacy and storage](docs/gallery.md) · [Development](docs/development.md)
