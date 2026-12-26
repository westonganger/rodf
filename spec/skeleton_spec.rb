require_relative 'spec_helper'

describe RODF::Skeleton do
  it "should have the expected structure" do
    output = RODF::Skeleton.new.styles
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('document-styles > *')
    expect(doc_xml).to have_tag('font-face-decls')
    expect(doc_xml).to have_tag('styles', count: 1)
    expect(doc_xml).to have_tag('style', count: 1)
    expect(doc_xml).to have_tag('number-style', count: 2)
    expect(doc_xml).to have_tag('date-style', count: 1)
  end
end
