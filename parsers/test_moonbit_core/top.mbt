///|
fn parse(input : StringView) -> Int32 {
  try @json.parse(input) catch {
    _ => 1
  } noraise {
    _ => 0
  }
}

///|
fn parse_json5(input : String) -> Int32 {
  try @json5.parse(input) catch {
    _ => 1
  } noraise {
    _ => 0
  }
}

///|
#cfg(target="js")
let first_arg = 2

///|
#cfg(not(target="js"))
let first_arg = 1

///|
fn main {
  let (path, json5) = match @env.args()[first_arg:] {
    ["--json5", path] => (path, true)
    [path] => (path, false)
    _ => @env.exit(2)
  }
  let bytes = @fs.read_file_to_bytes(path) catch { _ => @env.exit(2) }
  let text = @utf8.decode_lossy(bytes)
  @env.exit(if json5 { parse_json5(text) } else { parse(text) })
}
