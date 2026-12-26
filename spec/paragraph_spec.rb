require_relative 'spec_helper'

describe RODF::Paragraph do
  it "should allow text content inside" do
    output = RODF::Paragraph.new('Hello').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('p')
    expect(doc.at('p').inner_html).to eq('Hello')
  end

  it "should accept an input sequence" do
    output = RODF::Paragraph.create { |p|
      p << "Hello, "
      p << "world!"
    }
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('p')
    expect(doc.at('p').inner_html).to eq('Hello, world!')
  end

  it "should accept styled spans" do
    output = RODF::Paragraph.create { |p|
      p << "Hello, "
      p.span :bold, "world! "
      p << "This is not bold. "
      p.bold "But this is."
    }
    spans = parse_xml(output).at('p').search('span')
    expect(spans.first.inner_html).to eq('world! ')
    expect(spans.first['style-name']).to eq('bold')
    expect(spans.last.inner_html).to eq('But this is.')
    expect(spans.last['style-name']).to eq('bold')
  end

  it "should be able to hold hyperlinks" do
    output = RODF::Paragraph.create {|p|
      p << "please visit "
      p.a "example.org", href: "http://www.example.org/"
      p << " for more details"
    }
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag("p > a", count: 1)
    expect(doc_xml).to have_tag("a")

    expect(doc.at('a').inner_html).to eq('example.org')
  end

  it "should support style attribute" do
    expect(parse_xml(RODF::Paragraph.create('styled paragraph', style: 'highlight')).at('p')['style-name']).to eq('highlight')
  end

  it "should accept attributes in the first parameter too" do
    para = parse_xml(RODF::Paragraph.create(style: 'testing')).at('p')
    expect(para.inner_html).to be_empty
    expect(para['style-name']).to eq('testing')
  end
end
