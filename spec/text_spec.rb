require_relative 'spec_helper'

describe RODF::Text do
  it "should have the expected structure" do
    output = RODF::Text.create
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('document-content > *')
    expect(doc_xml).to have_tag('body > *')
    expect(doc_xml).to have_tag('text')
  end

  it "should have paragraphs" do
    output = RODF::Text.create { |doc|
      doc.paragraph "Hello"
      doc.p "World!"
    }
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('text > *')
    expect(doc_xml).to have_tag('p')
    ps = parsed_doc.search('p')
    expect(ps.size).to eq(2)
    expect(ps.first.inner_html).to eq('Hello')
    expect(ps.last.inner_html).to eq('World!')
  end

  it "should allow styles" do
    expect(parse_xml(RODF::Text.create).to_xml).not_to have_tag('automatic-styles')
    output = RODF::Text.create { |doc|
      doc.style('bold', family: 'text') {|s|
        s.property(:text, 'font-weight' => 'bold') }
      doc.style('italic', family: 'text') {|s|
        s.property(:text, 'font-weight' => 'italic') }
    }
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('automatic-styles > *', count: 2)
    expect(doc_xml).to have_tag('style')
  end

  it "should support page layout as auto-style" do
    output = RODF::Text.create { |doc|
      doc.page_layout 'main-layout'
    }
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('automatic-styles > *', count: 1)
    expect(doc_xml).to have_tag('page-layout')
  end

  it "should support master pages" do
    output = RODF::Text.create do |doc|
      doc.master_page 'standard', layout: 'letter'
    end
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('master-styles > *', count: 1)
    expect(doc_xml).to have_tag('master-page')
  end

  it "should support default styles" do
    output = RODF::Text.create do |doc|
      doc.default_style family: 'paragraph'
    end
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('styles > *', count: 1)
    expect(doc_xml).to have_tag('default-style')
  end
end
