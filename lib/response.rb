# Represents an HTTP response to be sent for a given request.
#
# This class encapsulates the HTTP response details such as the status code, headers,
# and body content. It also provides functionality to send the response through a session.
class Response
  # The HTTP status code for the response.
  # @return [Integer]
  attr_accessor :status

  # The headers of the response.
  # @return [Hash]
  attr_accessor :headers

  # The body content of the response.
  # @return [String]
  attr_accessor :body

  # The HTTP request that triggered this response.
  # @return [Request]
  attr_accessor :request

  ##
  # Initializes a new Response object.
  #
  # Sets default headers and status, and processes the provided route block to generate the response body.
  #
  # @param route_block [Proc, nil] the block to execute for generating the response body, if provided.
  # @param request [Request] the HTTP request associated with this response.
  # @param app [MySinatra] the application instance handling the request.
  # @return [void]
  def initialize(route_block, request, app)
    @headers = { "Content-Type" => "text/html" }
    @request = request
    @app = app

    @status = 200
    @body = route_block.call(request.params) if route_block
  end

  ##
  # Sends the response over the given session.
  #
  # This method writes the HTTP status line, headers, and body to the session and then closes it.
  #
  # @param session [#print, #close] an object that responds to `print` and `close`, typically a socket.
  # @return [void]
  def send(session)
    @headers["Content-Length"] = @body.bytesize.to_s
    session.print "#{@request.version} #{@status} #{status_message}\r\n"

    @headers.each do |key, value|
      session.print "#{key}: #{value}\r\n"
    end

    session.print "\r\n"
    session.print @body
    session.close
  end

  private

  ##
  # Provides a textual status message corresponding to the HTTP status code.
  #
  # @return [String] the status message, e.g., "OK" for 200 or "Found" for 302.
  def status_message
    case @status
    when 200 then "OK"
    when 302 then "Found"
    else "Unknown Status"
    end
  end
end
