# Development

Use LuaJIT, LuaFileSystem, LuaSocket and KOReader's rapidjson binding. The [CI workflow](../.github/workflows/tests.yml) pins the KOReader and base sources. From the repository root, run

```sh
luajit tests/run.lua
luajit tests/gallery.lua /path/to/koreader /path/to/koreader-base
sh tools/package.sh
luajit tools/compare-presets.lua > dist/presets.html
```

The interaction suite loads KOReader's menu sorter, input container and BlitBuffer. It replaces the screen, networking, subprocess and dialogs with test doubles. CI uses synthetic album data. The comparison sheet is a synthetic tonal target processed by the same Lua functions used on the reader.

The processing experiments draw on [eink-image](https://docs.rs/crate/eink-image/latest/source/README.md) and [Adafruit's e-ink guide](https://learn.adafruit.com/preparing-graphics-for-e-ink-displays).
