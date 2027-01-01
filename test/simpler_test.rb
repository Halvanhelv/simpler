# frozen_string_literal: true

require 'minitest/autorun'
require 'rack/test'
require 'stringio'
require_relative '../config/environment'

class ProbeController < Simpler::Controller
  class << self
    attr_accessor :calls
  end
  self.calls = 0

  def json
    self.class.calls += 1
    render json: { ok: true }
  end

  def template
    render 'tests/list'
  end

  def broken
    undefined_helper
  end
end

Simpler.application.routes do
  get '/json', 'probe#json'
  get '/template', 'probe#template'
  get '/broken', 'probe#broken'
end

class SimplerTest < Minitest::Test
  include Rack::Test::Methods

  def setup
    @log = StringIO.new
  end

  def app
    Rack::Lint.new(AppLogger.new(Simpler.application, logdev: @log))
  end

  def test_renders_the_action_template_with_records
    get '/tests'
    assert_equal 201, last_response.status
    assert_equal 'text/html', last_response.content_type
    assert_includes last_response.body, 'Simpler framework at work!'
    assert_includes last_response.body, 'Ruby Beginner'
  end

  def test_plain_render_is_not_followed_by_the_template
    get '/tests/1'
    assert_equal 'text/plain', last_response.content_type
    assert_equal 'TEXT', last_response.body
    assert_includes @log.string, 'Parameters: {id: 1}'
  end

  def test_json_render
    get '/json'
    assert_equal 'application/json', last_response.content_type
    assert_equal '{"ok":true}', last_response.body
  end

  def test_named_template
    get '/template'
    assert_includes last_response.body, '<title>List | Simpler application</title>'
    assert_includes @log.string, '200 text/html tests/list.html.erb'
  end

  def test_unknown_path_and_missing_action_are_not_found
    get '/nope'
    assert_equal 404, last_response.status
    assert_includes @log.string, 'Response: 404'

    post '/tests'
    assert_equal 404, last_response.status
  end

  def test_logger_runs_the_action_once
    ProbeController.calls = 0
    get '/json'
    assert_equal 1, ProbeController.calls
  end

  def test_errors_in_an_action_are_not_hidden_as_not_found
    assert_raises(NameError) { get '/broken' }
  end
end
