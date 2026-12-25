# frozen_string_literal: true

require 'nokogiri'

module AndroidAutomation
  # Turns the page source (UiAutomator's XML tree, often 50 KB or more) into one short line per
  # element that has a text, a content-description or a resource id. Much easier to read in a CI
  # log than the raw XML when you need to know what was really on screen.
  module PageSummary
    INTERESTING = '//*[@text!="" or @content-desc!="" or @resource-id!=""]'

    module_function

    def lines(xml, limit: 80)
      Nokogiri::XML(xml).xpath(INTERESTING).first(limit).map { |node| describe(node) }
    end

    def describe(node)
      id = node['resource-id'].to_s.sub(%r{\A[\w.]+:id/}, '')
      fields = { 'id' => id, 'text' => node['text'].to_s.inspect, 'desc' => node['content-desc'].to_s.inspect }
      fields = fields.reject { |_, value| ['', '""'].include?(value) }.map { |key, value| "#{key}=#{value}" }
      [(node['class'] || node.name).split('.').last, *fields, node['bounds']].join(' ')
    end
  end
end
