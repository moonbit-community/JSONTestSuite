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

## MoonBit

The default runner checks `moonbitlang/core/json` on the upstream JSON
corpus. It leaves the historical `results/` reports untouched.

```sh
moon run run_moonbit.mbtx                    # JS (Node.js)
moon run run_moonbit.mbtx native wasm wasm-gc
moon run run_moonbit.mbtx llvm               # experimental nightly backend
```

Each release build has a 120-second timeout. Each file runs in its own
process with a five-second timeout. Core must accept every `y_` case and
reject every `n_` case. The runner reports `i_` outcomes without scoring
them. The adapter maps acceptance to 0, rejection to 1 and usage or read
errors to 2. It preserves the original lossily decoded UTF-8 input policy,
including the BOM. This limits what the suite can say about raw byte validity.

### Optional JSON5 diagnostic

```sh
moon run run_moonbit.mbtx --json5 js
```

This runs `moonbitlang/x/json5` separately. JSON5 allows syntax such as
comments and trailing commas, so the runner reports acceptance of `n_`
inputs without scoring it. A rejected `y_` input, crash or timeout still
fails the run. An exit code of 1 with a diagnostic on stderr is counted
as a crash to distinguish runtime failures from parser rejections.

On the 318 files at upstream `1ef36fa`, all five targets produced these
results. Counts in the three input columns are accepted / rejected.
Crashes are counted separately.

| Parser | y | n | i | Crashes | Timeouts |
| --- | ---: | ---: | ---: | ---: | ---: |
| Core JSON | 95/0 | 0/188 | 21/14 | 0 | 0 |
| x/json5 0.5.10 | 95/0 | 38/148 | 27/8 | 2 | 0 |

The optional diagnostic currently exits with status 2. Both
`n_structure_100000_opening_arrays.json` and
`n_structure_open_array_object.json` terminated the JSON5 process on
each target. The default Core run passes.

Run adapter unit tests with `moon -C parsers/test_moonbit_core test --target all --deny-warn`
and repeat with `--target llvm` for LLVM. The general Python runner below
uses only Core with `--filter=moonbit.json` and **overwrites** reports.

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
