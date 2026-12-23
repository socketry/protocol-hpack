# Protocol::HPACK

Provides a compressor and decompressor for HTTP 2.0 headers, HPACK, as defined by [RFC7541](https://tools.ietf.org/html/rfc7541).

[![Development Status](https://github.com/socketry/protocol-hpack/workflows/Test/badge.svg)](https://github.com/socketry/protocol-hpack/actions?workflow=Test)

## Usage

Please see the [project documentation](https://socketry.github.io/protocol-hpack/) for more details.

  - [Getting Started](https://socketry.github.io/protocol-hpack/guides/getting-started/index) - This guide explains how to use the `protocol-hpack` gem to compress and decompress HTTP/2 headers using HPACK.

## Releases

Please see the [project releases](https://socketry.github.io/protocol-hpack/releases/index) for all releases.

### v1.7.0

  - Add the `list_size_limit:` option to `Protocol::HPACK::Decompressor`, which limits the size of the decoded header list. Exceeding it raises `Protocol::HPACK::ListSizeError`. A small header block can otherwise be decoded to a very large list, by referring to the same large field many times.

### v1.6.0

  - Limit the length of integers when decoding. A longer integer raises `Protocol::HPACK::CompressionError`. Previously there was no limit, so a small number of requests could use a large amount of CPU time.
  - Require Ruby 3.3 or later.
  - Fix the `linear_huffman`, `static_huffman` and `shorter_huffman` entries of `Protocol::HPACK::MODES`, which all used the options for `naive_huffman`.
  - Decode header field names and values as binary strings (`Encoding::BINARY`) rather than UTF-8, as HTTP/1 does.

## See Also

  - [protocol-http2](https://github.com/socketry/protocol-http2) - Provides an HTTP/2 client and server implementation.
  - [async-http](https://github.com/socketry/async-http) - Provides a complete HTTP client and server implementation on top of Async.

## Contributing

We welcome contributions to this project.

1.  Fork the repository.
2.  Create your feature branch (`git checkout -b my-new-feature`).
3.  Commit your changes (`git commit -am 'Add some feature.'`).
4.  Push to the branch (`git push origin my-new-feature`).
5.  Create a new pull request.

### Running Tests

To run the test suite:

``` bash
$ bundle exec sus
```

### Making Releases

To make a new release:

``` bash
$ bundle exec bake gem:github:release:patch # or minor or major
```

See [bake-gem-github](https://github.com/socketry/bake-gem-github) for setup and release instructions.

### Developer Certificate of Origin

In order to protect users of this project, we require all contributors to comply with the [Developer Certificate of Origin](https://developercertificate.org/). This ensures that all contributions are properly licensed and attributed.

### Community Guidelines

This project is best served by a collaborative and respectful environment. Treat each other professionally, respect differing viewpoints, and engage constructively. Harassment, discrimination, or harmful behavior is not tolerated. Communicate clearly, listen actively, and support one another. If any issues arise, please inform the project maintainers.
