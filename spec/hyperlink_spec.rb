require_relative 'spec_helper'

describe RODF::Hyperlink do
  it "should receive content text in first argument" do
    output = RODF::Hyperlink.new('link somewhere', href: 'http://www.example.org/').xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('a')

    link = doc.at('a')
    expect(link.inner_html).to eq('link somewhere')
    expect(link['href']).to eq('http://www.example.org/')
  end

  it "should accept ref both in second argument as in argument hash" do
    expect(parse_xml(RODF::Hyperlink.new('link somewhere', href: 'http://www.example.org/').xml).at('a')['href']).to eq('http://www.example.org/')

    expect(parse_xml(RODF::Hyperlink.new('link somewhere', 'http://www.example.org/').xml).at('a')['href']).to eq('http://www.example.org/')
  end

  it "should allow nested span elements" do
    output = RODF::Hyperlink.create 'http://www.example.com/' do |link|
      link.strong 'important link'
    end

    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('a > *', count: 1)
    tree = doc
    expect(tree.at('//a')['href']).to eq('http://www.example.com/')
    span = tree.at('//span')
    expect(span['style-name']).to eq('strong')
    expect(span.inner_html).to eq('important link')
  end

  it "should accept parameterless blocks" do
    output = RODF::Hyperlink.create 'http://www.example.com/' do
      strong 'important link'
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('a > *')
    expect(doc_xml).to have_tag('span', text: 'important link')
  end
end
