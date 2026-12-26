require 'rodf'
require 'nokogiri'
require 'rspec-html-matchers'

def parse_xml(xml)
  wrapped = xml.lstrip.start_with?('<?xml') ? xml : "<root>#{xml}</root>"
  doc = Nokogiri::XML(wrapped).tap(&:remove_namespaces!)
  doc.traverse do |node|
    next unless node.element?

    node.name = node.name.sub(/\A[^:]+:/, '') if node.name.include?(':')
    node.attribute_nodes.each do |attr|
      attr.name = attr.name.sub(/\A[^:]+:/, '') if attr.name.include?(':')
    end
  end
  doc
end

RSpec.configure do |config|
  config.include RSpecHtmlMatchers
end
