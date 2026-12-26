require_relative 'spec_helper'

describe RODF::PageLayout do
  it "should have a name" do
    output = RODF::PageLayout.new('main-layout').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('page-layout')
    expect(doc.at('page-layout')['name']).to eq('main-layout')
  end

  it "should have properties" do
    output = RODF::PageLayout.create 'main-layout' do |l|
      l.property 'page-layout'
    end
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('page-layout > *', count: 1)
    expect(doc_xml).to have_tag('page-layout-properties')
  end

  it "should accept parameterless blocks" do
    output = RODF::PageLayout.create 'main-layout' do
      property 'page-layout'
    end
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('page-layout > *', count: 1)
    expect(doc_xml).to have_tag('page-layout-properties')
  end
end
