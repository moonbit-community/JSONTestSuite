# JSON Parsing Test Suite
A comprehensive test suite for RFC 8259 compliant JSON parsers

This repository was created as an appendix to the article [Parsing JSON is a Minefield 💣](http://seriot.ch/parsing_json.php).

**/parsers/**

This directory contains several parsers and tiny wrappers to turn the parsers into JSON validators, by returning a specific value.

- `0` the parser did accept the content
- `1` the parser did reject the content
- `>1` the process did crash
- `timeout` happens after 5 seconds

**/test\_parsing/**

The name of these files tell if their contents should be accepted or rejected.

- `y_` content must be accepted by parsers
- `n_` content must be rejected by parsers
- `i_` parsers are free to accept or reject content

**/test\_transform/**

These files contain weird structures and characters that parsers may understand differently, eg:

- huge numbers
- dictionaries with similar keys
- NULL characters
- escaped invalid strings

These files were used to produce `results/transform.html`.

## MoonBit comparison

From the repository root, run just the two MoonBit adapters, without
running unrelated parsers or rewriting the historical `results/` reports:

```sh
moon run run_moonbit.mbtx js
moon run run_moonbit.mbtx native wasm wasm-gc
moon run run_moonbit.mbtx llvm  # optional: experimental nightly backend
```

The runner defaults to JS (Node.js). Wasm targets use `moonrun`. Each
release build has a 120-second limit; each file runs in a separate process
with a five-second limit. A crash, timeout or unexpected `y_`/`n_` outcome
fails the run. `i_` outcomes are reported but not scored. Both adapters take
one path, return 2 on usage or read errors, and use lossy UTF-8 decoding
without stripping a BOM, matching the original Node input policy. This is
not a test of strict UTF-8 validation.

### Parsers and corpus

`MoonBit Core` uses the standard JSON parser with its default options.
`MoonBit` uses an independent [recognizer](parsers/test_moonbit_JSON/grammar.mbt)
based on the grammar of `peter-jerry-ye/json@0.4.0` and
`peter-jerry-ye/parser-combinator@0.9.1` (Apache-2.0). Those packages
use legacy manifests and parser syntax. These results measure the port,
which skips value construction and numeric conversion.

The recognizer requires full consumption, handles four-hex-digit escapes
without surrogate pairing, and preserves the distinction between `[]` and
`[ ]` (likewise `{}` and `{ }`). An explicit stack replaces the 128-level
recursion limit. The only changed outcome relative to `8f6228f` is that
`i_structure_500_nested_arrays.json` is now accepted by the recognizer.

All five targets gave the following counts on the 318 `test_parsing/`
files from upstream `1ef36fa` on 2026-12-28.

| Adapter | y accept/reject | n accept/reject | i accept/reject | Crashes | Timeouts |
| --- | ---: | ---: | ---: | ---: | ---: |
| MoonBit (grammar port) | 95/0 | 0/188 | 31/4 | 0 | 0 |
| MoonBit Core | 95/0 | 0/188 | 21/14 | 0 | 0 |

For adapter unit tests, run `moon test --target all --deny-warn` inside
each of `parsers/test_moonbit_JSON` and `parsers/test_moonbit_core`.
Run `moon test --target llvm --deny-warn` separately for LLVM.
The existing `moonbit.json` filter selects the JS builds in the general
runner below, which **does** overwrite results.

**/run_tests.py**

Run all parsers with all files:

    $ python3 run_tests.py

Run all parsers with a specific file:

    $ python3 run_tests.py file.json

Run specific parsers with all files:

    $ echo '["Python 2.7.10", "Python 3.5.2"]' > python_only.json
    $ python3 run_tests.py --filter=python_only.json

The script writes logs in `results/logs.txt`.

The script then reads `logs.txt` and generates `results/parsing.html`.

**/results/**

<img src="results/pruned_results.png" alt="JSON Parsing Tests" />
