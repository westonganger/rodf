require_relative 'spec_helper'

describe RODF::Tab do
  it "should be placed inside paragraphs" do
    output = RODF::Paragraph.create {|p|
      p << "Tab"
      p.tab
      p << "test"
    }
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag("p > tab", count: 1)
    expect(doc_xml).to have_tag("tab")
  end
end
