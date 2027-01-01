# Try it on your reader

Every reader model helps. If you only have time for one check, try syncing a few photos and [share your result](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=device.yml). No coding or screenshots needed.

## Quick test

Already have a gallery? Keep your album and start at step 2. A successful sync can replace downloaded photos.

For a fresh install, follow the [installation guide](docs/installation.md). Make a shared Google Photos album with five non-sensitive photos. A bright sky and a dark scene make it easier to compare styles. Anyone with the link can see the album, and the reader stores the link and photos unencrypted.

| Step | What to do | What to look for |
| --- | --- | --- |
| 1. Sync | Open **Tools → Protichhobi**, save your album link, turn on Wi-Fi and tap **Sync now**. | Tap the center of a photo. The counter should show five photos for the five-photo album. |
| 2. Browse | If the controls are open, tap **Back to photo**. Tap the right edge, then the left edge. | You should return to the same photo. Note any missed taps or traces of the previous image. |
| 3. Compare styles | Tap the center. Try **Ordered**, then **Natural** on the same photo. | Look for regular dots in Ordered and smoother grays in Natural. Check that the controls fit on screen. |
| 4. Browse offline | Tap the center → **Exit gallery**. Turn off Wi-Fi and reopen **Tools → Protichhobi**. | Check that your last photo opens and you can browse without a connection. |
| 5. Wake up | Put the reader to sleep with a photo open, then wake it and tap an edge. | Does the gallery still respond? Note any blank screen or unexpected exit. |

Stuck? [Check common problems](docs/troubleshooting.md) or report the last step you reached. You can skip any check. To restore your original style, tap the center and select it again. The style applies to the whole gallery.

## Share your results

[Open the device test form](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=device.yml) even if everything worked. Include your reader model and any versions you can find. KOReader shows its build under **About**. Tap the center of a photo → **Settings** to see the plugin version beside **Album settings**.

A short report is enough. For example, a partial test might read like this.

> **[Device test] Kobo Clara BW — offline browsing worked**
>
> Five photos synced. I reopened the gallery with Wi-Fi off and could browse both ways. I tried Ordered and Natural. I haven’t tested sleep yet.

For clipped buttons, a screenshot helps. For ghosting (a faint copy of the previous photo), take a phone photo of the screen. [See the gallery guide](docs/gallery.md) for screenshot gestures and style descriptions.

**Reports are public.** Keep album links, codes, private photos, settings files and full logs out of reports and attachments. For a security concern, follow the [private reporting guidance](SECURITY.md).

## Other ways to help

- **Found a bug?** [Report it](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=bug.yml) with the shortest steps that reproduce it, what you expected and what happened. If you already filed a device test, you can add details there.
- **Have an idea?** [Suggest a feature](https://github.com/musavvirahmed/protichhobi.koplugin/issues/new?template=feature.yml) and describe what you want to do on your reader.
- **Found a confusing instruction?** Tell us which step tripped you up and what worked on your model, or open a pull request with clearer wording.
- **Want to change the code?** Fork the repository, make a branch for one change and follow the [development guide](docs/development.md). In your pull request, explain the change, list the checks you ran and mention anything you couldn’t test.
