# Protichhobi · প্রতিচ্ছবি

[![Tests](https://github.com/musavvirahmed/protichhobi.koplugin/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/musavvirahmed/protichhobi.koplugin/actions/workflows/tests.yml)
[![Release](https://img.shields.io/badge/release-v0.2.0-222222)](https://github.com/musavvirahmed/protichhobi.koplugin/releases/tag/v0.2.0)
[![License](https://img.shields.io/badge/license-AGPL--3.0--only-555555)](LICENSE)

Sync 5 or 10 photos from a shared Google Photos album. Browse offline in KOReader. No Google sign-in or extra server needed.

**[Download the v0.2.0 ZIP](https://github.com/musavvirahmed/protichhobi.koplugin/releases/download/v0.2.0/protichhobi-v0.2.0.zip)** · [Install or upgrade](docs/installation.md) · [Troubleshooting](docs/troubleshooting.md) · [Changelog](CHANGELOG.md)

<table>
  <tr>
    <td width="33%" valign="top"><a href="docs/images/gallery.gif"><img src="docs/images/gallery.gif" alt="Gallery and style demo"></a><br><sub>Tap either edge to browse.</sub></td>
    <td width="33%" valign="top"><a href="docs/images/controls.png"><img src="docs/images/controls.png" alt="Four style previews"></a><br><sub>Tap the center to compare styles.</sub></td>
    <td width="33%" valign="top"><a href="docs/images/settings.png"><img src="docs/images/settings.png" alt="Album settings"></a><br><sub>Choose what to sync and when.</sub></td>
  </tr>
</table>

## One photo, four e-ink styles

Tap a crop for the full screenshot.

| Ordered | Newsprint | Photographic | Natural |
| :---: | :---: | :---: | :---: |
| [![Regular dot pattern](docs/images/ordered-detail.png)](docs/images/ordered.png) | [![Black and white stippling](docs/images/newsprint-detail.png)](docs/images/newsprint.png) | [![Portrait in 16 shades of gray](docs/images/photographic-detail.png)](docs/images/photographic.png) | [![Smooth grayscale portrait](docs/images/natural-detail.png)](docs/images/natural.png) |

## Quick start

1. Exit KOReader, unzip into `koreader/plugins/` and restart.
2. Open **Tools → Protichhobi**. Enter the code after `photos.app.goo.gl/` or paste the link. Tap **Save**.
3. Turn on Wi-Fi and tap **Sync now**.

## Try it on your reader

[Run a quick test](CONTRIBUTING.md) and [tell us how it went](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=device.yml). All models welcome.

| Reader | Status |
| --- | --- |
| Kindle Paperwhite 4 (10th gen) | Sync, offline browsing and previews verified on v0.1.x with KOReader 2026.07.02 |
| Kindle Paperwhite 5 (11th gen) | Needs testing |
| Kobo Clara BW | Needs testing |
| Kobo Libra Colour | Needs testing |

**Keep your album link private.** Anyone with it can view the album. Your reader stores the link and photos unencrypted. Google page changes can break sync.

[Gallery and sync](docs/gallery.md) · [USB setup](docs/installation.md#usb-configuration) · [Security](SECURITY.md) · [Credits](THIRD_PARTY_NOTICES.md)

*Protichhobi* means “reflection” in Bengali. By **Musavvir Ahmed ([@musavvirahmed](https://github.com/musavvirahmed))**.
