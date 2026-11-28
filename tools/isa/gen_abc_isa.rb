#!/usr/bin/env ruby
# SPDX-License-Identifier: Apache-2.0
# Run the official OpenHarmony ERB driver with the XDA template.
require 'digest'
require 'fileutils'
require 'optparse'
require 'open3'
require 'rbconfig'
require_relative 'abc_xs_model'

directory = File.expand_path(__dir__)
output = File.expand_path('../../xs/xda/isa/ark/isa.xs', directory)
check = false
arguments = OptionParser.new do |options|
  options.banner = 'Usage: gen_abc_isa.rb <pinned arkcompiler_runtime_core source> [options]'
  options.on('--output PATH') { |path| output = File.expand_path(path) }
  options.on('--check') { check = true }
end
arguments.parse!
abort(arguments.to_s) unless ARGV.size == 1

upstream = File.expand_path(ARGV.first)
pinned = {
  'isa/isa.yaml' => AbcXS::YAML_SHA,
  'isa/gen.rb' => '43c2ab419deb1090a8a897a1b50ec48d42f0a7a5bcd6a5a6e5b210be1f7902fb',
  'isa/isapi.rb' => 'd45122d4ab8697812f21eac101ac10f04b314560ec0723bfb44f676206f729ce'
}
pinned.each do |file, sha|
  path = File.join(upstream, file)
  unless File.file?(path) && Digest::SHA256.file(path).hexdigest == sha
    abort("Expected #{file} from OpenHarmony revision #{AbcXS::REVISION} (SHA-256 #{sha})")
  end
end

model_paths = [File.join(upstream, 'isa/isapi.rb'), File.join(directory, 'abc_xs_model.rb')]
source, diagnostics, status = Open3.capture3(
  RbConfig.ruby, '-r', File.join(directory, 'abc_erb_compat.rb'),
  File.join(upstream, 'isa/gen.rb'), '-r', model_paths.join(','),
  '-d', File.join(upstream, 'isa/isa.yaml'), '-t', File.join(directory, 'abc_isa.xs.erb'),
  binmode: true
)
warn(diagnostics) unless diagnostics.empty?
abort('OpenHarmony ABC generation failed') unless status.success?

if check
  abort("Stale generated output #{output}") unless File.file?(output) && File.binread(output) == source
else
  FileUtils.mkdir_p(File.dirname(output))
  File.binwrite(output, source)
end
