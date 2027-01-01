# Credits and notices

Protichhobi is maintained by Musavvir Ahmed ([@musavvirahmed](https://github.com/musavvirahmed)). The original plugin software is distributed under the GNU Affero General Public License, version 3 only. See LICENSE.

## Distributed files

- The four public GTS Root R1–R4 certificates in `protichhobi/network/gts.pem` are from [Google Trust Services](https://pki.goog/roots.pem). The certificates are included unchanged for server authentication. They are separate from the plugin software.
- The gallery guide uses Kindle screenshots featuring public-domain photographs of a boatman and a lotus field in Bangladesh, identified as public domain by the maintainer. The software license does not change the status of the underlying photographs. The screenshots and GIF are documentation only.

## Runtime and references

[KOReader](https://github.com/koreader/koreader) supplies the runtime, including LuaJIT, LuaSocket, LuaSec, LuaFileSystem, rapidjson, BlitBuffer and image decoders. These libraries are not bundled in the plugin ZIP.

- [Simon Middleton's download-google-photos](https://github.com/simonmiddleton/download-google-photos) documents the unofficial album pagination protocol used by the independent Lua provider.
- [eink-image](https://docs.rs/crate/eink-image/latest/source/README.md) and [Phillip Burgess's Adafruit guide](https://learn.adafruit.com/preparing-graphics-for-e-ink-displays) informed the rendering experiments.

Protichhobi is independent of Google, Amazon and the KOReader project. Product names belong to their respective owners.
