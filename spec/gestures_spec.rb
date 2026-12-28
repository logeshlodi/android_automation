# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe AppiumAndroid::Gestures do
  let(:size) { Struct.new(:width, :height).new(1080, 2400) }

  describe '.to_point' do
    it 'turns screen fractions into pixels' do
      expect(described_class.to_point(size, [0.5, 0.25])).to eq([540, 600])
    end

    it 'keeps the right and bottom edges on the screen' do
      expect(described_class.to_point(size, [1.0, 1.0])).to eq([1079, 2399])
    end

    it 'rejects values outside 0.0..1.0' do
      expect { described_class.to_point(size, [1.2, 0.5]) }.to raise_error(ArgumentError, /between 0.0 and 1.0/)
    end
  end

  # A stand-in for Selenium's ActionBuilder that records each call, so the gesture can be checked
  # without a phone. The driver double is verified against the real Appium core driver class.
  let(:builder) do
    Class.new do
      attr_reader :calls

      def initialize = @calls = []

      %i[move_to_location pointer_down pause pointer_up perform].each do |name|
        define_method(name) do |*args, **kwargs|
          @calls << [name, args, kwargs]
          self
        end
      end
    end.new
  end
  let(:driver) { instance_double(Appium::Core::Base::Driver, window_size: size, action: builder) }

  describe '.swipe' do
    it 'holds the finger down for the given time before moving' do
      described_class.swipe(driver, from: [0.99, 0.5], to: [0.2, 0.5], hold: 0.3)

      expect(builder.calls[2]).to eq([:pause, [], { duration: 0.3 }])
    end

    it 'presses at the start point, moves to the end point and lifts the finger' do
      described_class.swipe(driver, from: [0.01, 0.5], to: [0.8, 0.5], duration: 0.6)

      expect(builder.calls).to eq([
                                    [:move_to_location, [11, 1200], { duration: 0 }],
                                    [:pointer_down, [:left], {}],
                                    [:pause, [], { duration: 0.1 }],
                                    [:move_to_location, [864, 1200], { duration: 0.6 }],
                                    [:pointer_up, [:left], {}],
                                    [:perform, [], {}]
                                  ])
    end
  end

  describe '.long_press' do
    it 'presses one point, holds it and lifts the finger without moving' do
      described_class.long_press(driver, at: [0.5, 0.5], hold: 1.2)

      expect(builder.calls).to eq([
                                    [:move_to_location, [540, 1200], { duration: 0 }],
                                    [:pointer_down, [:left], {}],
                                    [:pause, [], { duration: 1.2 }],
                                    [:pointer_up, [:left], {}],
                                    [:perform, [], {}]
                                  ])
    end

    it 'refuses a hold too short for Android to see a long press' do
      expect { described_class.long_press(driver, at: [0.5, 0.5], hold: 0.2) }
        .to raise_error(ArgumentError, /at least 0.5 seconds/)
    end
  end
end
