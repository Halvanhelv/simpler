# frozen_string_literal: true

require 'json'

class JsonRender
  attr_reader :header, :body

  def initialize(format)
    @body = JSON.generate(format[:json])
    @header = 'application/json'
  end
end
