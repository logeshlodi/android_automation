# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe AndroidAutomation::PageSummary do
  let(:xml) do
    <<~XML
      <hierarchy>
        <android.widget.FrameLayout text="" resource-id="" content-desc="" bounds="[0,0][1080,2400]">
          <android.widget.TextView text="Length" resource-id="com.ba.universalconverter:id/title" content-desc="" bounds="[0,0][300,100]"/>
          <android.widget.ImageButton text="" resource-id="" content-desc="Open navigation drawer" bounds="[0,0][100,100]"/>
        </android.widget.FrameLayout>
      </hierarchy>
    XML
  end

  it 'lists only elements with a text, description or id, without the package prefix' do
    expect(described_class.lines(xml)).to eq([
                                               'TextView id=title text="Length" [0,0][300,100]',
                                               'ImageButton desc="Open navigation drawer" [0,0][100,100]'
                                             ])
  end

  it 'stops at the limit' do
    expect(described_class.lines(xml, limit: 1).size).to eq(1)
  end
end
