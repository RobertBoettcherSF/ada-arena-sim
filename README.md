# The Lantern Cull

A persistent arena survival simulator. Twelve invented districts of a future Europe send two tributes into the Glasswarren. The rules run in plain Ada, compiled to WebAssembly. The page only draws, stores the save, and plays short tones.

Play the committed page: `dist/index.html`.

GitHub Pages, once the pages workflow is enabled, serves that directory at <https://robertboettchersf.github.io/ada-arena-sim/>.

Commit-pinned test link: https://rawcdn.githack.com/RobertBoettcherSF/ada-arena-sim/28dae1ce23756d23fa861afcf0d9e4888103b090/dist/index.html

## Run the tests

```
./run-tests.sh
```

That builds the native smoke with `-gnata -gnatwa -gnatwe` and a static runtime. If AdaWebPack 24 is installed at `~/toolchains/adawebpack-24`, it also checks that the wasm sim hash matches the native one. `REQUIRE_WASM=1` makes a missing toolchain a failure.

## Build the page

```
./tools/get-toolchain.sh
./build.sh
```

`get-toolchain.sh` is the only download, and only when you agree to it. `build.sh` never downloads. The page lands in `dist/index.html` with the same stamp in `dist/version.txt`.

## How to play

The first visit deals a field from a random seed and gives you 1000 points. Before the cull you can bet, reroll the field for 50 points, or type a seed and deal that field. Open the Glasswarren, then step a phase, a day, or through to the winner. A sponsor costs 40 points and arms a supply drop for the next phase. When it ends, bets settle and the victor is written into the record. Next season keeps the career. The save stays in this browser.

## Setting

The Pale Seat of the Aurelian Compact sits at Halcyon Spire. The contest is the Lantern Cull. The arena is the Glasswarren. The districts are Brinevane, Korvath, Harrowen, Veldthain, Nimrel, Cindralor, Lumenfeld, Mariselle, Solenne, Pyrentha, Ashenholt and Calderune.

## Known gaps

Odds are a bookmaker's table, not a measured win probability. You cannot type a tribute's name. One sponsor fits in each phase. The record keeps 24 victors and 24 culls. There is no SPARK proof yet.
