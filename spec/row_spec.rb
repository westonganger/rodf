require_relative 'spec_helper'

describe RODF::Row do
  it "should allow cells to be added" do
    output = RODF::Row.create
    expect(parse_xml(output).to_xml).to have_tag('table-row')
    expect(parse_xml(output).to_xml).not_to have_tag('table-row > *')

    output = RODF::Row.create {|r|
      r.cell
      r.cell
    }
    expect(parse_xml(output).to_xml).to have_tag('table-row > *', count: 2)
    expect(parse_xml(output).to_xml).to have_tag('table-cell')
  end

  it "should accept parameterless blocks" do
    output = RODF::Row.create do
      cell
      cell
    end
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('table-row > *', count: 2)
    expect(doc_xml).to have_tag('table-cell')
  end

  it "should has `add_cells` method" do
    output = RODF::Row.create do
      add_cells({ value: 1, type: :string }, 2, 3)
      add_cells [{ value: 4, type: :string }, 5, 6]
    end

    cells = parse_xml(output).search('table-cell')

    expect(cells[0]['value-type']).to eq 'string'
    expect(cells[0].at('p').inner_html).to eq '1'

    expect(cells[1]['value-type']).to eq 'float'
    expect(cells[1]['value']).to eq '2'

    expect(cells[3]['value-type']).to eq 'string'
    expect(cells[3].at('p').inner_html).to eq '4'

    expect(cells[4]['value-type']).to eq 'float'
    expect(cells[4]['value']).to eq '5'
  end

  context "style" do
    it "should be stylable in the initialization" do
      output = RODF::Row.create 0, style: 'dark' do
        cell
      end
      expect(parse_xml(output).at('table-row')['style-name']).
        to eq('dark')
    end

    it "should be a writable attribute" do
      row = RODF::Row.new
      row.style = 'dark'
      expect(parse_xml(row.xml).at('table-row')['style-name']).
        to eq('dark')
    end
  end

  it "should allow arbitrary XML attributes" do
    element = RODF::Row.new(0, attributes: {foobar: true})
    expect(element.xml).to include('<table:table-row foobar="true">')
  end

end
