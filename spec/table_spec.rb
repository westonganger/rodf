require_relative 'spec_helper'

describe RODF::Table do
  it "should allow rows to be added" do
    output = RODF::Table.create('Example') {|t| }
    expect(parse_xml(output).to_xml).to have_tag('table')
    expect(parse_xml(output).to_xml).not_to have_tag('table > *')

    output = RODF::Table.create('MyTable') {|t| t.row }
    expect(parse_xml(output).to_xml).to have_tag('table > *', count: 1)
    expect(parse_xml(output).to_xml).to have_tag('table-row')

    output = RODF::Table.create('MyTable') {|t|
      t.row
      t.row
    }
    expect(parse_xml(output).to_xml).to have_tag('table > *', count: 2)
    expect(parse_xml(output).to_xml).to have_tag('table-row')
  end

  it "should provide row numbers" do
    output = RODF::Table.create('Row letter table') {|t|
      t.row {|row| row.cell(row.number)}
    }
    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('table-cell')
    expect(doc.at('table-cell')['value-type']).to eq('float')
    expect(doc.at('table-cell')['value']).to eq('1')
  end

  it "should allow column style specifications" do
    xml = RODF::Table.create('Styles columns table') do |t|
      t.column style: 'wide'
    end

    doc = parse_xml(xml)
    expect(doc.to_xml).to have_tag('table-column')
    column = doc.at('table-column')
    expect(column['style-name']).to eq('wide')
  end

  it "should accept parameterless block" do
    inner = nil
    output = RODF::Table.create('MyTable') {
      row
      row

      inner = self
    }
    expect(inner).to be_an_instance_of RODF::Table
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('table > *', count: 2)
    expect(doc_xml).to have_tag('table-row')
  end

  it "should has `add_rows` method" do
    output = RODF::Table.create('MyTable') {
      add_rows [{ value: 1, type: :string }, 2, 3], [4, 5, 6]
      add_rows [[{ value: 7, type: :string }, 8, 9], [10, 11, 12]]
      add_rows [[13, { value: 14, type: :string }, 15], [16, 17, 18]]
    }
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('table > *', count: 6)
    expect(doc_xml).to have_tag('table-row')

    rows = doc.search('table-row')

    cells0 = rows[0].search('table-cell')

    expect(cells0[0]['value-type']).to eq 'string'
    expect(cells0[0].at('p').inner_html).to eq '1'

    expect(cells0[1]['value-type']).to eq 'float'
    expect(cells0[1]['value']).to eq '2'

    cells1 = rows[1].search('table-cell')

    expect(cells1[0]['value-type']).to eq 'float'
    expect(cells1[0]['value']).to eq '4'

    cells2 = rows[2].search('table-cell')

    expect(cells2[0]['value-type']).to eq 'string'
    expect(cells2[0].at('p').inner_html).to eq '7'

    expect(cells2[1]['value-type']).to eq 'float'
    expect(cells2[1]['value']).to eq '8'

    cells3 = rows[3].search('table-cell')

    expect(cells3[0]['value-type']).to eq 'float'
    expect(cells3[0]['value']).to eq '10'

    cells4 = rows[4].search('table-cell')

    expect(cells4[0]['value-type']).to eq 'float'
    expect(cells4[0]['value']).to eq '13'

    expect(cells4[1]['value-type']).to eq 'string'
    expect(cells4[1].at('p').inner_html).to eq '14'

    cells5 = rows[5].search('table-cell')

    expect(cells5[0]['value-type']).to eq 'float'
    expect(cells5[0]['value']).to eq '16'
  end

  it "should not instance exec inside block with parameter" do
    inner = nil
    RODF::Table.create('MyTable') do |t|
      inner = self
    end
    expect(inner).to be self
  end

  it "should have children that accept parameterless blocks too" do
    output = RODF::Table.create('MyTable') {
      row {cell}
      row
    }
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('table > *', count: 2)
    expect(doc_xml).to have_tag('table-row')
    expect(doc_xml).to have_tag('table-cell')
  end

  it "should have allow row styles" do
    output = RODF::Table.create('MyTable') do
      row style: :bold do
        cell
      end
      row style: :underline do
        cell
      end
    end
    expect(output).to include('table:table-row table:style-name="bold"')
    expect(output).to include('table:table-row table:style-name="underline"')
  end

  it "should allow arbitrary XML attributes" do
    table = RODF::Table.new('MyTable', attributes: {foobar: true})
    expect(table.xml).to include('<table:table table:name="MyTable" foobar="true">')
  end
end
