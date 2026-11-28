# SPDX-License-Identifier: Apache-2.0
# Ruby 4 ERB removed the positional trim mode used by OpenHarmony's gen.rb.
require 'erb'

if ERB.instance_method(:initialize).parameters.none? { |kind, _| kind == :opt }
  module AbcUpstreamERBCompatibility
    def initialize(source, *legacy, **options)
      if legacy == [nil, '%-'] && options.empty?
        super(source, trim_mode: '%-')
      else
        super
      end
    end
  end
  ERB.prepend(AbcUpstreamERBCompatibility)
end
