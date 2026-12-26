require_relative 'spec_helper'

describe RODF::DataStyle do
  it "should have sections" do
    output = RODF::DataStyle.create 'year-to-day', :date do |s|
      s.section :year, style: 'long'
      s.section :month, style: 'long'
      s.section :day
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('date-style')
    expect(doc_xml).to have_tag('year')
    expect(doc_xml).to have_tag('month')
    expect(doc_xml).to have_tag('day')

    expect(doc.at('date-style')['name']).to eq('year-to-day')
  end

  it "should allow short section names" do
    output = RODF::DataStyle.create 'year-to-day', :date do |number|
      number.year style: 'long'
      number.month style: 'long'
      number.day
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('year')
    expect(doc_xml).to have_tag('month')
    expect(doc_xml).to have_tag('day')
  end

  it "should accept parameterless blocks" do
    output = RODF::DataStyle.create 'year-to-day', :date do
      section :year, style: 'long'
      section :month, style: 'long'
      section :day
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('date-style')
    expect(doc_xml).to have_tag('year')
  end
end
