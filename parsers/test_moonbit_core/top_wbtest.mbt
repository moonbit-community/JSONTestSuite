///|
test "complete documents and parser errors map to suite status" {
  assert_eq(parse(" \t{\"a\":[null,false,true,-1.5E+2,\"🀄\"]}\n"), 0)
  for input in ["", "01", "false true", "[1,]", "{\"a\":}", "\"\\q\""] {
    assert_eq(parse(input), 1)
  }
}

///|
test "core handles whitespace in empty containers and validates surrogates" {
  assert_eq(parse("[ { }, [ ] ]"), 0)
  assert_eq(parse("\"\\uD800\""), 1)
}

///|
test "parse only the supplied view, including non-BMP characters" {
  let wrapped = "x{\"🎴\":[-0e+3,true]}y"
  assert_eq(parse(wrapped[1:wrapped.length() - 1]), 0)
  assert_eq(parse(wrapped[1:]), 1)
}

///|
test "JSON5 extensions stay out of the Core JSON results" {
  for input in ["/*comment*/true", "{key:'value'}", "[1,]", "0x2a"] {
    assert_eq(parse(input), 1)
    assert_eq(parse_json5(input), 0)
  }
}

///|
test "both modes require one complete document" {
  for input in ["[ ]", "{ }", "{\"k\":[false,null,1.25]}"] {
    assert_eq(parse(input), 0)
    assert_eq(parse_json5(input), 0)
  }
  for input in ["", "{", "true false", "[1,,2]", "{\"x\":}"] {
    assert_eq(parse(input), 1)
    assert_eq(parse_json5(input), 1)
  }
}
