# Troubleshooting

| Symptom | What to check |
| --- | --- |
| Missing Tools entry | Check the extracted folder ends in .koplugin, with main.lua directly inside. Restart KOReader and check plugin management and external plugin settings. |
| Secure download failed | Check Wi-Fi, device date and time, and internet access. This version requires direct HTTPS and does not support a configured HTTP proxy. |
| Album cannot be read | Open the share link in a signed-out browser. Make sure it shows an entire album, then try the full URL including the key. Google consent screens, sign-in requirements and changes in album data can prevent sync. |
| Old gallery after sync | An incomplete listing, video-only album, interrupted download or low storage can prevent replacement. Check free space and retry with a small photo-only album. |
| Photo is cropped | Center cropping is intentional. Choose a matching screen orientation before syncing to preserve more of the photo. |
| Cache missing | KOReader cache cleanup removes offline photos. Run Sync now. |
| Settings error | With KOReader closed, check the JSON spelling and quotes or move the file aside and enter the link again on-device. |

If reporting a crash, include your Kindle model, KOReader build, the action you took and the relevant error lines from `koreader/crash.log`. Redact URLs, album keys, device identifiers, names and other personal data. Never attach the settings file or photo cache.
