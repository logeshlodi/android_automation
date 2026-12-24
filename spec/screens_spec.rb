# frozen_string_literal: true

require_relative 'spec_helper'

# A tiny in-memory stand-in for Appium::Driver: enough to check what the screen objects
# look up and tap, without a phone. This is how framework code can be unit tested.
class FakeElement
  attr_reader :text, :clicks, :children

  def initialize(text: '', children: {})
    @text = text
    @children = children
    @clicks = 0
  end

  def click = @clicks += 1
  def displayed? = true
  def enabled? = true
  def find_element(**locator) = children.fetch(locator)
end

class FakeDriver
  attr_reader :lookups

  def initialize(elements)
    @elements = elements
    @lookups = []
  end

  def find_element(**locator)
    @lookups << locator
    Array(@elements.fetch(locator)).first
  end

  def find_elements(**locator)
    @lookups << locator
    Array(@elements.fetch(locator, []))
  end
end

RSpec.describe AndroidAutomation::Screens::HomeScreen do
  let(:keys) { %w[1 2].to_h { |k| [{ xpath: ".//android.widget.Button[@text='#{k}']" }, FakeElement.new(text: k)] } }
  let(:keypad) { FakeElement.new(children: keys) }
  let(:switch) { FakeElement.new }
  let(:driver) do
    FakeDriver.new(
      { id: 'select_unit_spinner' } => [FakeElement.new(text: 'Foot'), FakeElement.new(text: 'Centimeter')],
      { id: 'keypad' } => keypad,
      { id: 'img_switch' } => switch,
      { id: 'target_value' } => FakeElement.new(text: '365.76')
    )
  end
  let(:home) { described_class.new(driver) }

  it 'reads both unit pickers' do
    expect([home.left_unit, home.right_unit]).to eq(%w[Foot Centimeter])
  end

  it 'presses each digit inside the keypad and supports chaining' do
    expect(home.enter('12').switch_units).to be(home)
    expect(keys.values.map(&:clicks)).to eq([1, 1])
    expect(switch.clicks).to eq(1)
  end

  it 'returns as soon as the expected result is shown' do
    expect(home.wait_for_result('365.76', timeout: 1).result).to eq('365.76')
  end

  it 'fails with a clear message when the result never appears' do
    expect { home.wait_for_result('1', timeout: 0.3) }
      .to raise_error(Selenium::WebDriver::Error::TimeoutError, /never became "1".*last: "365.76"/)
  end

  it 'opens the menu and hands back a MenuDrawer' do
    menu_icon = FakeElement.new
    driver = FakeDriver.new({ accessibility_id: 'Open navigation drawer' } => menu_icon)

    expect(described_class.new(driver).open_menu).to be_a(AndroidAutomation::Screens::MenuDrawer)
    expect(menu_icon.clicks).to eq(1)
  end
end

RSpec.describe AndroidAutomation::Screens::MenuDrawer do
  it 'scrolls to the item and returns the screen it leads to' do
    history_row = FakeElement.new
    scroll = { uiautomator: 'new UiScrollable(new UiSelector().scrollable(true))' \
                            '.scrollIntoView(new UiSelector().text("History"))' }
    driver = FakeDriver.new(scroll => history_row)

    expect(described_class.new(driver).open('History')).to be_a(AndroidAutomation::Screens::HistoryScreen)
    expect(history_row.clicks).to eq(1)
  end
end
