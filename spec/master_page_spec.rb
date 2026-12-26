require_relative 'spec_helper'

describe RODF::MasterPage do
  it "should have a name" do
    output = RODF::MasterPage.new('my-master-page').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('master-page')

    expect(doc.at('master-page')['name']).to eq('my-master-page')
  end

  it "should accept a layout reference" do
    expect(parse_xml(RODF::MasterPage.new('my-master-page', layout: 'A4').xml).at('master-page')['page-layout-name']).to eq('A4')
  end
end
