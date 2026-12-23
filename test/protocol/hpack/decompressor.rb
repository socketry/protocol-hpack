# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2018-2026, by Samuel Williams.

require "protocol/hpack/decompressor"
require "protocol/hpack/compressor"

describe Protocol::HPACK::Decompressor do
	let(:buffer) {String.new.b}
	let(:compressor) {Protocol::HPACK::Compressor.new(buffer)}
	
	with "limited table size" do
		let(:decompressor) {subject.new(buffer, table_size_limit: 256)}
		
		it "should reject table size update if exceed limit" do
			expect(decompressor.table_size_limit).to be == 256
			
			compressor.write_header({type: :change_table_size, value: 512})
			
			expect do
				decompressor.read_header
			end.to raise_exception(Protocol::HPACK::CompressionError,  message: be =~ /limit/)
		end
	end
	
	with "limited list size" do
		let(:headers) {[["name", "value"]] * 3}
		# The size of each field is the length of the name and value, plus 32:
		let(:list_size) {3 * (4 + 5 + 32)}
		
		it "accepts a list which is exactly the limit" do
			compressor.encode(headers)
			decompressor = subject.new(buffer, list_size_limit: list_size)
			
			expect(decompressor.list_size_limit).to be == list_size
			expect(decompressor.decode).to be == headers
		end
		
		it "rejects a list which is larger than the limit" do
			compressor.encode(headers)
			decompressor = subject.new(buffer, list_size_limit: list_size - 1)
			
			expect{decompressor.decode}.to raise_exception(Protocol::HPACK::ListSizeError, message: be =~ /exceeds limit 122/)
		end
		
		it "stops decoding a small buffer which refers to a large field many times" do
			compressor.encode([["name", "x" * 4000]] * 10_000)
			expect(buffer.bytesize).to be < 20_000
			
			list = []
			decompressor = subject.new(buffer, list_size_limit: 32 * 1024)
			
			expect{decompressor.decode(list)}.to raise_exception(Protocol::HPACK::ListSizeError)
			expect(list.size).to be == 8
			expect(decompressor).not.to be(:end?)
		end
		
		it "limits the number of empty fields" do
			compressor.encode([["", ""]] * 1025)
			decompressor = subject.new(buffer, list_size_limit: 32 * 1024)
			
			expect{decompressor.decode}.to raise_exception(Protocol::HPACK::ListSizeError)
		end
	end
	
	with "#decode" do
		it "decodes names and values as binary strings" do
			context = Protocol::HPACK::Context.new
			buffer = String.new.b
			fields = [
				# A literal field with a non-ASCII value:
				["x-test", "café"],
				# A field from the static table:
				[":method", "GET"],
				["accept-encoding", "gzip, deflate"],
			]
			
			Protocol::HPACK::Compressor.new(buffer, Protocol::HPACK::Context.new).encode(fields)
			decoded = Protocol::HPACK::Decompressor.new(buffer, context).decode
			
			expect(decoded).to be == fields.map{|name, value| [name.b, value.b]}
			decoded.each do |name, value|
				expect(name.encoding).to be == Encoding::BINARY
				expect(value.encoding).to be == Encoding::BINARY
			end
		end
		
		it "decodes entries from the dynamic table as binary strings" do
			encoder = Protocol::HPACK::Context.new
			decoder = Protocol::HPACK::Context.new
			fields = [["x-test", "café"]]
			
			2.times do
				buffer = String.new.b
				Protocol::HPACK::Compressor.new(buffer, encoder).encode(fields)
				name, value = Protocol::HPACK::Decompressor.new(buffer, decoder).decode.first
				
				expect([name, value]).to be == ["x-test".b, "café".b]
				expect(value.encoding).to be == Encoding::BINARY
			end
		end
	end
	
	with "#read_integer" do
		let(:decompressor) {subject.new(buffer)}
		
		with "0-bit prefix" do
			it "can decode the value 10" do
				buffer << [10].pack("C")
				expect(decompressor.read_integer(0)).to be == 10
			end
			
			it "can decode the value 1337" do
				buffer << [128 + 57, 10].pack("C*")
				expect(decompressor.read_integer(0)).to be == 1337
			end
		end
		
		with "5-bit prefix" do
			it "can decode the value 10" do
				buffer << [10].pack("C")
				expect(decompressor.read_integer(5)).to be == 10
			end
			
			it "can decode the value 1337" do
				buffer << [31, 128 + 26, 10].pack("C*")
				expect(decompressor.read_integer(5)).to be == 1337
			end
		end
		
		it "can decode the largest 32-bit value" do
			buffer << [31, 0xe0, 0xff, 0xff, 0xff, 0x0f].pack("C*")
			expect(decompressor.read_integer(5)).to be == 0xffffffff
		end
		
		it "fails if the integer is too long" do
			buffer << [31, 0x80, 0x80, 0x80, 0x80, 0x80, 0x00].pack("C*")
			expect{decompressor.read_integer(5)}.to raise_exception(Protocol::HPACK::CompressionError, message: be =~ /Integer is too long/)
		end
		
		it "stops reading an integer which is too long" do
			buffer << ("\xff".b * 100_000)
			expect{decompressor.decode}.to raise_exception(Protocol::HPACK::CompressionError, message: be =~ /Integer is too long/)
			expect(decompressor.offset).to be < 10
		end
	end
	
	with "with trailing table size command" do
		let(:decompressor) {subject.new(buffer, table_size_limit: 256)}
		
		it "should raise error" do
			compressor.write_header({type: :change_table_size, value: 256})
			
			expect do
				decompressor.decode
			end.to raise_exception(Protocol::HPACK::CompressionError, message: be =~ /Trailing table size update/)
		end
	end
end
