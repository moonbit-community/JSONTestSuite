///|
test "require a complete document" {
  assert_eq(parse(" \t{\"a\":[null,false,true,-1.5E+2,\"🀄\"]}\n"), 0)
  for
    input in [
      "", "01", "1.", "1e-", "false true", "[1,]", "{\"a\":}", "\"\\q\"", "\"\n\"",
    ] {
    assert_eq(parse(input), 1)
  }
}

///|
test "legacy grammar: empty containers and escaped code units" {
  assert_eq(parse("[[],{}]"), 0)
  assert_eq(parse("[ ]"), 1)
  assert_eq(parse("{ }"), 1)
  assert_eq(parse("\"\\uD800\""), 0)
  assert_eq(parse("\"\\uD80\""), 1)
}

///|
test "deep containers do not depend on the target's call stack" {
  assert_eq(parse("[".repeat(500) + "]".repeat(500)), 0)
  let open = "{\"x\":[".repeat(2048) + "0"
  assert_eq(parse(open + "]}".repeat(2048)), 0)
  assert_eq(parse(open + "]}".repeat(2047)), 1)
  assert_eq(parse(open + "}]".repeat(2048)), 1)
}

///|
test "field and element expectations survive nested containers" {
  let wrapped = "x[ { \"🎴\" : [true,{}] , \"y\":-0e+3 }, [] ]y"
  assert_eq(parse(wrapped[1:wrapped.length() - 1]), 0)
  for input in ["[1, ]", "{\"a\":0, }", "{1:0}", "[{} {}]", "{\"k\" 1}", "[{]}"] {
    assert_eq(parse(input), 1)
  }
}
