require_relative 'spec_helper'

describe RODF::Style do
  it "should output properties when they're added" do
    expect(parse_xml(RODF::Style.create).to_xml).not_to have_tag('style > *')

    output = RODF::Style.create 'odd-row-cell', family: :cell do |s|
      s.property :cell, 'background-color' => '#b3b3b3',
                        'border' => '0.002cm solid #000000'
      s.property :text, 'color' => '#4c4c4c', 'font-weight' => 'bold'
    end

    doc = parse_xml(output)
    expect(doc.at('style').element_children.size).to eq(2)
    expect(doc.at('table-cell-properties')).not_to be_nil
    expect(doc.at('text-properties')).not_to be_nil

    cell_elem = doc.at('table-cell-properties')
    expect(cell_elem['background-color']).to eq('#b3b3b3')
    expect(cell_elem['border']).to eq('0.002cm solid #000000')

    text_elem = doc.at('text-properties')
    expect(text_elem['color']).to eq('#4c4c4c')
    expect(text_elem['font-weight']).to eq('bold')
  end

  it "should allow data styles" do
    xml = RODF::Style.create 'my-style', family: :cell,
                            data_style: 'currency-grouped'

    style = parse_xml(xml).at('//style')
    expect(style['data-style-name']).to eq('currency-grouped')
  end

  it "should allow parent styles" do
    xml = RODF::Style.create 'child-style', family: :cell,
                            parent: 'cell-default'

    style = parse_xml(xml).at('//style')
    expect(style['parent-style-name']).to eq('cell-default')

    cell_style = RODF::Style.new('cell-default', family: :cell)
    xml = RODF::Style.create 'child-style', family: :cell,
                            parent: cell_style

    style = parse_xml(xml).at('//style')
    expect(style['parent-style-name']).to eq('cell-default')
  end

  it "should allow master pages" do
    xml = RODF::Style.create 'standard',
      family: :paragraph,
      master_page: 'letter'

    expect(parse_xml(xml).at('//style')['master-page-name']).to eq('letter')
  end

  it "should be able to describe column styles" do
    xml = RODF::Style.create 'column-style', family: :column do |style|
      style.property :column, 'column-width' => '2cm'
    end

    doc = parse_xml(xml)
    expect(doc.at('//style')['family']).to eq('table-column')
    expect(doc.at('style').element_children.size).to eq(1)
    expect(doc.at('table-column-properties')).not_to be_nil
  end

  it "should be able to describe row styles" do
    xml = RODF::Style.create 'column-style', family: :row do |style|
    end

    expect(parse_xml(xml).at('//style')['family']).to eq('table-row')
  end

  it "should accept other families" do
    expect(parse_xml(RODF::Style.create('text-style', family: :text)).at('//style')['family']).to eq('text')

    expect(parse_xml(RODF::Style.create('text-style', family: :paragraph)).at('//style')['family']).to eq('paragraph')
  end

  it "should accept parameterless blocks" do
    output = RODF::Style.create 'odd-row-cell', family: :cell do
      property :text, 'color' => '#4c4c4c', 'font-weight' => 'bold'
    end

    expect(parse_xml(output).at('style').element_children).not_to be_empty
  end
end
