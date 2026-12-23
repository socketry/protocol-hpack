# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2019-2026, by Samuel Williams.

module Protocol
	module HPACK
		# The base class for all HPACK errors.
		class Error < StandardError
		end
		
		# Raised when a header block is malformed, or refers to an invalid table entry or size.
		class CompressionError < Error
		end
		
		# Raised when the size of the decoded header list exceeds the limit.
		class ListSizeError < Error
		end
		
		# An error which occurs during decompression. Malformed input currently raises {CompressionError} instead.
		class DecompressionError < Error
		end
	end
end
