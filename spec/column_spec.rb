require_relative 'spec_helper'

describe RODF::Column do
  it "should accept parameterless blocks" do
    col = RODF::Column.new
    expect(col.xml).to include('<table:table-column/>')
  end

  context "style" do
    it "should be stylable in the initialization" do
      col = RODF::Column.new(style: 'dark')
      expect(parse_xml(col.xml).at('table-column')['style-name']).to eq('dark')
    end

    it "should be a writable attribute" do
      column = RODF::Column.new
      column.style = 'dark'
      expect(parse_xml(column.xml).at('table-column')['style-name']).to eq('dark')
    end
  end

  it "should allow arbitrary XML attributes" do
    element = RODF::Column.new(attributes: {foobar: true})
    expect(element.xml).to include('<table:table-column foobar="true"/>')
  end

end
