// Recognition-only port of the peter-jerry-ye/json 0.4.0 grammar.
// Keep the grammar independent of the Core parser used by the other adapter.

///|
fn whitespace(input : StringView) -> StringView {
  input.trim_start(chars=" \t\n\r")
}

///|
fn quoted(input : StringView) -> StringView? {
  lexmatch input with longest {
    (
      re"^\"([^\u{0}-\u{1f}\"\\]|\\[\"\\/bfnrt]|\\u[0-9a-fA-F]{4})*\"",
      after=rest,
    ) => Some(rest)
    _ => None
  }
}

///|
priv enum Expect {
  Value
  Field
  Separator(Char)
}

///|
// Each open container leaves a separator on the stack. A comma requires
// another value or field, so only the opening delimiter can accept an
// empty container. This keeps deep inputs off the Wasm call stack.
fn accepts(input : StringView) -> Bool {
  let pending = [Value]
  for remaining = input {
    let body = whitespace(remaining)
    guard pending.pop() is Some(step) else { break body.is_empty() }
    match step {
      Field => {
        guard quoted(body) is Some(rest) else { break false }
        guard whitespace(rest) is [':', .. tail] else { break false }
        pending.push(Value)
        continue tail
      }
      Separator(close) =>
        match body {
          [c, .. tail] if c == close => continue tail
          [',', .. tail] => {
            pending.push(step)
            pending.push(if close == ']' { Value } else { Field })
            continue tail
          }
          _ => break false
        }
      Value =>
        match body {
          // repeat_with_sep backtracks on an absent first element. Preserve
          // the original distinction between [] and [ ] (also {} and { }).
          ['[', ']', .. tail] | ['{', '}', .. tail] => continue tail
          ['[', .. tail] => {
            pending.push(Separator(']'))
            pending.push(Value)
            continue tail
          }
          ['{', .. tail] => {
            pending.push(Separator('}'))
            pending.push(Field)
            continue tail
          }
          [.. "null", .. tail] | [.. "true", .. tail] | [.. "false", .. tail] =>
            continue tail
          ['"', ..] => {
            guard quoted(body) is Some(rest) else { break false }
            continue rest
          }
          _ =>
            lexmatch body with longest {
              (re"^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+\-]?[0-9]+)?", after=rest) =>
                continue rest
              _ => break false
            }
        }
    }
  }
}
