require_relative 'spec_helper'

describe RODF::StyleSection do
  it "should allow style attribute" do
    output = RODF::StyleSection.new(:year, style: 'long').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('year')
    expect(doc.at('year')['style']).to eq('long')
  end

  it "should allow decimal-places attribute" do
    output = RODF::StyleSection.new(:number, decimal_places: '2').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('number')
    expect(doc.at('number')['decimal-places']).to eq('2')
  end

  it "should allow min-integer-digits attribute" do
    output = RODF::StyleSection.new(:number, min_integer_digits: '1').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('number')
    expect(doc.at('number')['min-integer-digits']).to eq('1')
  end

  it "should allow grouping flag" do
    output = RODF::StyleSection.new(:number, grouping: true).xml
    expect(parse_xml(output).at('number')['grouping']).to eq('true')
  end

  it "should allow textual flag" do
    output = RODF::StyleSection.new(:month, textual: true).xml
    expect(parse_xml(output).at('month')['textual']).to eq('true')
  end

  it "should allow text to be inserted" do
    expect(parse_xml(RODF::StyleSection.new(:text, 'content').xml).at('text').inner_html).to eq('content')

    expect(parse_xml(RODF::StyleSection.new(:day).xml).at('day').inner_html).to eq('')
  end
end
