# Releases

## Unreleased

  - Limit the length of integers when decoding. A longer integer raises `Protocol::HPACK::CompressionError`. Previously there was no limit, so a small number of requests could use a large amount of CPU time.
  - Require Ruby 3.3 or later.
  - Fix the `linear_huffman`, `static_huffman` and `shorter_huffman` entries of `Protocol::HPACK::MODES`, which all used the options for `naive_huffman`.
  - Decode header field names and values as binary strings (`Encoding::BINARY`) rather than UTF-8, as HTTP/1 does.
