# Development

Use LuaJIT, LuaFileSystem, LuaSocket and KOReader’s rapidjson binding. See [CI](../.github/workflows/tests.yml) for pinned sources. Run from the repo root.

```sh
luajit tests/run.lua
luajit tests/gallery.lua /path/to/koreader /path/to/koreader-base
sh tools/package.sh
luajit tools/compare-presets.lua > dist/presets.html
```

Tests use KOReader widgets and buffers with simulated devices and albums. Keep fixtures synthetic. Include a regression test for bug fixes when possible.

The ZIP and style comparison sheet land in `dist/`. Code contributions use [AGPL-3.0-only](../LICENSE).
