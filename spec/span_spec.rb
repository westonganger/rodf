require_relative 'spec_helper'

describe RODF::Span do
  it "should print non-styled spans in pure text" do
    expect(RODF::Span.new('no style').xml).to eq('no style')
  end

  it "should wrap styled output in span tags" do
    output = RODF::Span.new(:italics, 'styled text').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('span')
    span = doc.at('span')
    expect(span['style-name']).to eq('italics')
    expect(span.inner_html).to eq('styled text')
  end

  it "should allow nesting" do
    output = RODF::Span.create :bold do |s|
      s.italics 'highlighted text'
    end

    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('span > span', count: 1)
    expect(doc.search('//span')[1].inner_html).to eq('highlighted text')
  end

  it "should allow links" do
    output = RODF::Span.create :bold do |s|
      s.link 'there', 'http://www.example.org/'
      s << ' and '
      s.a 'back again', 'http://www.example.com/'
    end

    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('a', count: 2)
    elem = doc

    links = elem.search('//a')
    expect(links.first.inner_html).to eq('there')
    expect(links.last.inner_html).to eq('back again')

    expect(elem.at('//span').children[1].text).to eq(" and ")
  end

  it "should escape entities" do
    expect(RODF::Span.create('Fish & Chips')).to eq('Fish &amp; Chips')
  end

  it "should allow passing the :style argument" do
    str = 'foobar'
    style = 'italic'

    output = RODF::Span.new(str, style: style).xml

    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('span')

    span = doc.at('span')

    expect(span['style-name']).to eq(style)

    expect(span.inner_html).to eq(str)
  end
end
