# frozen_string_literal: true

class LogFormat
  def initialize(env, response)
    @env = env
    @status, @headers = response
  end

  def formatter
    [
      "Request: #{@env['REQUEST_METHOD']} #{@env['PATH_INFO']}",
      "Handler: #{handler}",
      "Parameters: #{@env['resource.ids']}",
      "Response: #{@status} #{@headers['content-type']} #{template_path}\n"
    ].join("\n")
  end

  private

  # Nil when no route matched the request
  def controller
    @env['simpler.controller']
  end

  def handler
    "#{controller.class}##{@env['simpler.action']}" if controller
  end

  def template_path
    "#{@env['simpler.template'] || [controller.name, @env['simpler.action']].join('/')}.html.erb" if controller
  end
end
