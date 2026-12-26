require_relative 'spec_helper'

require 'date'

CELL_TYPES = [:float, :date, :time, :percentage, :currency].freeze

describe RODF::Cell do
  ### GENERAL & STRING
  it "should hold text content in a paragraph tag" do
    output = RODF::Cell.new('Test').xml
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('table-cell > *')
    expect(doc_xml).to have_tag('p')
    expect(doc.at('p').inner_html).to eq('Test')
  end

  it "should contain paragraph" do
    c = RODF::Cell.new
    c.paragraph "testing"
    output = c.xml

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag("table-cell > *", count: 1)
    expect(doc_xml).to have_tag("p")

    expect(doc.at('p').inner_html).to eq('testing')
  end

  it "should be able to hold multiple paragraphs" do
    output = RODF::Cell.create do |c|
      c.paragraph "first"
      c.paragraph "second"
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag("table-cell > *", count: 2)
    expect(doc_xml).to have_tag("p")

    ps = doc.search('p')
    expect(ps[0].inner_html).to eq('first')
    expect(ps[1].inner_html).to eq('second')
  end

  it "should not render value type for non-string nil values" do
    expect(parse_xml(RODF::Cell.new(nil, type: :string).xml).at('table-cell').inner_html).to eq('')

    CELL_TYPES.each do |t|
      cell = parse_xml(RODF::Cell.new(nil, type: t).xml).at('table-cell')
      expect(cell.inner_html).to eq('')
      expect(cell['value']).to be_nil
      expect(cell['date-value']).to be_nil
      expect(cell['value-type']).to be_nil
    end
  end

  it "should accept parameterless blocks" do
    output = RODF::Cell.create do
      paragraph "first"
      paragraph "second"
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag("table-cell > *", count: 2)
    expect(doc_xml).to have_tag("p")

    ps = doc.search('p')
    expect(ps[0].inner_html).to eq('first')
    expect(ps[1].inner_html).to eq('second')
  end

  it "should not have an empty paragraph" do
    [RODF::Cell.new, RODF::Cell.new(''), RODF::Cell.new('  ')].each do |cell|
      expect(parse_xml(cell.xml).to_xml).not_to have_tag('p')
    end
  end

  it "should span multiple cells when asked to" do
    cell = RODF::Cell.new 'Spreadsheet title', span: 4
    doc = parse_xml(cell.xml)
    expect(doc.at('table-cell')['number-columns-spanned']).to eq('4')
    expect(doc.search('table-cell').size).to eq(4)
  end

  it "should have the URL set correctly when requested on a string" do
    cell = RODF::Cell.new 'Example Link', url: 'http://www.example.org'
    doc = parse_xml(cell.xml)
    expect(doc.at('a')['href']).to eq('http://www.example.org')
  end

  it "should ignore the URL requested on anything other than a string" do
    cell = RODF::Cell.new(47.1, type: :float, url: 'http://www.example.org')
    expect(parse_xml(cell.xml).to_xml).not_to have_tag('a')

    cell = RODF::Cell.new(Date.parse('15 Apr 2010'), type: :date, url: 'http://www.example.org')
    expect(parse_xml(cell.xml).to_xml).not_to have_tag('p')
    expect(parse_xml(cell.xml).to_xml).not_to have_tag('a')
  end

  it "should respect newlines and split across multiple text:p cells" do
    c = RODF::Cell.new("testing1\ntesting2")
    output = c.xml

    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag("p", count: 2)

    ps = doc.search('p')
    expect(ps[0].inner_html).to eq('testing1')
    expect(ps[1].inner_html).to eq('testing2')
  end

  ### FLOAT
  it "should allow value types to be specified" do
    output = RODF::Cell.new(34.2, type: :float).xml
    expect(parse_xml(output).at('table-cell')['value-type']).to eq('float')
  end

  it "should place floats values in value attribute and paragraph tag" do
    output = RODF::Cell.new(34.2, type: :float).xml

    doc = parse_xml(output)
    expect(doc.at('table-cell')['value']).to eq('34.2')

    #output.should_not have_tag('table-cell > *')
    expect(doc.to_xml).to have_tag('p')
    expect(doc.at('p').inner_html).to eq('34.2')
  end

  it "shoud allow float values in string cells" do
    output = RODF::Cell.new(34.2, type: :string).xml
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('p')
    expect(doc.at('p').inner_html).to eq('34.2')
  end

  it "should accept formulas" do
    output = RODF::Cell.new(type: :float, formula: "oooc:=SUM([.A1:.A4])").xml

    elem = parse_xml(output).at('table-cell')
    expect(elem['value-type']).to eq('float')
    expect(elem['formula']).to eq('oooc:=SUM([.A1:.A4])')
  end

  it "should accept matrix formulas" do
    output = RODF::Cell.new(type: :float, matrix_formula: true, formula: "oooc:=SUM([.A1:.A4])").xml

    elem = parse_xml(output).at('table-cell')
    expect(elem['number-matrix-columns-spanned']).to eq('1')
    expect(elem['number-matrix-rows-spanned']).to eq('1')
  end

  it "should not make a matrix formula when asked not too" do
    output = RODF::Cell.new(type: :float, matrix_formula: false, formula: "oooc:=SUM([.A1:.A4])").xml

    elem = parse_xml(output).at('table-cell')
    expect(elem['number-matrix-columns-spanned']).to be_nil
    expect(elem['number-matrix-rows-spanned']).to be_nil
  end

  it "should allow an style to be specified in the constructor" do
    cell = RODF::Cell.new 45.8, type: :float, style: 'left-column-cell'
    expect(parse_xml(cell.xml).at('table-cell')['style-name']).to eq('left-column-cell')
  end

  it "should allow and style to be specified through a method call" do
    cell = RODF::Cell.new 45.8, type: :float
    cell.style = 'left-column-cell'
    expect(parse_xml(cell.xml).at('table-cell')['style-name']).to eq('left-column-cell')
  end

  it "should allow arbitrary XML attributes" do
    element = RODF::Cell.new(attributes: {foobar: true})
    expect(element.xml).to include('<table:table-cell foobar="true">')
  end

  ### DATE
  it "should have the date set correctly" do
    date = Date.parse('2010-04-15')
    cell = parse_xml(RODF::Cell.new(date, type: :date).xml).at('table-cell')
    expect(cell['value-type']).to eq('date')
    expect(cell['date-value']).to eq(date.to_s)
    expect(cell['value']).to be_nil
    expect(cell['time-value']).to be_nil
  end

  ### TIME
  it "should have the time set correctly" do
    time = Time.now
    cell = parse_xml(RODF::Cell.new(time, type: :time).xml).at('table-cell')
    expect(cell['value-type']).to eq('time')
    expect(cell['time-value']).to eq(time.to_s)
    expect(cell['value']).to be_nil
    expect(cell['date-value']).to be_nil
  end

  ### PERCENTAGE
  it "should have the percentage set correctly" do
    number = 0.45
    rodf_cell = RODF::Cell.new(number, type: :percentage)
    output = parse_xml(rodf_cell.xml)
    cell = output.at('table-cell')
    expect(cell['value-type']).to eq('percentage')
    expect(cell['value']).to eq(number.to_s)
  end

  ### CURRENCY
  it "should have the currency set correctly" do
    number = 1234.5678
    output = parse_xml(RODF::Cell.new(number, type: :currency).xml)
    cell = output.at('table-cell')
    expect(cell['value-type']).to eq('currency')
    expect(cell['value']).to eq(number.to_s)
  end

end
