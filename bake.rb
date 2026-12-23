# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2018-2026, by Samuel Williams.

# Generate the huffman state table.
def generate_huffman_table
	require_relative "lib/protocol/hpack/huffman/generator"
	
	Protocol::HPACK::Huffman::Generator::Node.generate_state_table
end

# Update copyrights and project documentation for the new version.
#
# @parameter version [String] The new version number.
def after_gem_release_version_increment(version)
	context["modernize:license"].call
	context["releases:update"].call(version)
	context["utopia:project:update"].call
end
