# frozen_string_literal: true

require_relative "lib/protocol/hpack/version"

Gem::Specification.new do |spec|
	spec.name = "protocol-hpack"
	spec.version = Protocol::HPACK::VERSION
	
	spec.summary = "A compresssor and decompressor for HTTP/2's HPACK format."
	spec.authors = ["Samuel Williams", "Ilya Grigorik", "Tamir Duberstein", "Nathan Froyd", "Kaoru Maeda", "Tiago Cardoso", "Byron Formwalt", "Cyril Roelandt", "Daniel Morrison", "Felix Yan", "George Ulmer", "Jingyi Chen", "Justin Mazzocchi", "Kenichi Nakamura", "Kien Nguyen Trung", "Maruth Goyal", "Olle Jonsson"]
	spec.license = "MIT"
	
	spec.homepage = "https://github.com/socketry/protocol-hpack"
	
	spec.metadata = {
		"bug_tracker_uri" => "https://github.com/socketry/protocol-hpack/issues",
		"changelog_uri" => "https://github.com/socketry/protocol-hpack/blob/main/releases.md",
		"documentation_uri" => "https://socketry.github.io/protocol-hpack/",
		"source_code_uri" => "https://github.com/socketry/protocol-hpack.git",
	}
	
	spec.files = Dir.glob(["lib/**/*", "*.md"], File::FNM_DOTMATCH, base: __dir__)
	
	spec.required_ruby_version = ">= 3.3"
end
