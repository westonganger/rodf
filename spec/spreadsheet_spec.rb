require_relative 'spec_helper'

describe RODF::SpreadSheet do
  it "should have the expected structure" do
    output = RODF::SpreadSheet.create {|s| }
    parsed_doc = parse_xml(output)
    doc_xml = parsed_doc.to_xml
    expect(doc_xml).to have_tag('document-content > *')
    expect(doc_xml).to have_tag('body > *')
    expect(doc_xml).to have_tag('spreadsheet')
  end

  it "should be empty if no tables were added" do
    output = RODF::SpreadSheet.create {|s| }
    expect(parse_xml(output).to_xml).not_to have_tag('spreadsheet > *')
  end

  it "should include tables when asked to" do
    output = RODF::SpreadSheet.create { |s|
      s.table 'Example'
    }
    expect(parse_xml(output).to_xml).to have_tag('spreadsheet > *', count: 1)
    expect(parse_xml(output).to_xml).to have_tag('table', count: 1)
    expect(parse_xml(output).at('//table')['name']).to eq('Example')

    output = RODF::SpreadSheet.create { |s|
      s.table 'First table'
      s.table 'Second table'
    }
    expect(parse_xml(output).to_xml).to have_tag('spreadsheet > *', count: 2)
  end

  it "should allow tables without name" do
    output = RODF::SpreadSheet.create { |s|
      s.table
    }
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('spreadsheet > *', count: 1)
    expect(doc_xml).to have_tag('table', count: 1)
    expect(doc.at('//table')['name']).to be_empty
  end

  it "should allow rows to be added inside tables" do
    output = RODF::SpreadSheet.create do |s|
      s.table('My table') do |t|
        t.row
      end
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('table > *')
    expect(doc_xml).to have_tag('table-row')
  end

  it "should allow styles to be added" do
    expect(parse_xml(RODF::SpreadSheet.create).to_xml).not_to have_tag('automatic-styles')
    output = RODF::SpreadSheet.create do |s|
      s.style 'even-row-cell', family: :cell
    end

    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('automatic-styles > *', count: 1)
    expect(doc_xml).to have_tag('style')
    expect(doc.at('//style')['name']).to eq('even-row-cell')
    expect(doc.at('//style')['family']).to eq('table-cell')
  end

  it "should have data styles" do
    output = RODF::SpreadSheet.create do |ss|
      ss.data_style 'year-to-day-long', :date
    end
    doc = parse_xml(output)
    doc_xml = doc.to_xml
    expect(doc_xml).to have_tag('automatic-styles > *', count: 1)
    expect(doc_xml).to have_tag('date-style')
  end

  it "should allow conditional styles to be added" do
    output = RODF::SpreadSheet.create do |s|
      s.style 'cond-cell', family: :cell do
        property :conditional,
        'condition' => 'cell-content()!=0',
        'apply-style-name' => 'red-cell'
      end
    end

    doc = parse_xml(output)
    expect(doc.at('map')).not_to be_nil
    expect(doc.at('//map')['apply-style-name']).to eq('red-cell')
  end

  it "should allow office styles to be added" do
    spread = RODF::SpreadSheet.new
    spread.office_style 'red-cell', family: :cell

    output = spread.office_styles_xml

    doc = parse_xml(output)
    expect(doc.to_xml).to have_tag('style')
    expect(doc.at('//style')['name']).to eq('red-cell')
    expect(parse_xml(spread.xml).to_xml).not_to have_tag('style')
  end

  it "should support mixed office and conditional styles to be added" do
    spread = RODF::SpreadSheet.new
    spread.office_style 'red-cell', family: :cell
    spread.style 'cond-cell', family: :cell do
      property :conditional,
      'condition' => 'cell-content()!=0',
      'apply-style-name' => 'red-cell'
    end

    output = spread.styles_xml
    expect(parse_xml(output).at('map')).not_to be_nil
    expect(parse_xml(output).at('//map')['apply-style-name']).to eq('red-cell')

    output = spread.office_styles_xml
    expect(parse_xml(output).to_xml).to have_tag('style')
    expect(parse_xml(output).at('//style')['name']).to eq('red-cell')
  end

  it "should allow setting columns and widths in batch using `set_column_widths`" do
    RODF::Spreadsheet.new do |sheet|
      ### WITH SPLAT ARGUMENT
      table = sheet.table do |t|
        sheet.set_column_widths(
          table: t,
          column_widths: [
            '1in',
            '2cm',
            '2.54cm',
          ]
        )
      end

      doc = parse_xml(table.xml)
      expect(doc.to_xml).to have_tag('table-column')

      column = doc.search('table-column')[0]
      expect(column['style-name']).to eq(('col-width-0'))

      column = doc.search('table-column')[1]
      expect(column['style-name']).to eq(('col-width-1'))

      column = doc.search('table-column')[2]
      expect(column['style-name']).to eq(('col-width-2'))
    end
  end

end
