require 'socket'

# A basic HTTP server implementation that uses TCPServer to listen for incoming connections.
#
# This class accepts incoming connections, reads HTTP requests, delegates routing,
# and sends the corresponding HTTP responses back to the client.
class HTTPServer
  # The last generated HTTP response.
  # @return [Response]
  attr_reader :current_response

  ##
  # Initializes a new HTTPServer instance.
  #
  # This method sets up the server to listen on the given port using the specified
  # server class (default is TCPServer) and configures the router with a default route.
  #
  # @param port [Integer] The port number on which the server will listen.
  # @param app [MySinatra] The application instance that will handle requests.
  # @param server [Class] The server class used for accepting connections (default: TCPServer).
  # @param router [Router] The router instance responsible for matching routes.
  # @return [void]
  def initialize(port, app, server = TCPServer, router)
    puts "Listening on port #{port}"
    @server = server.new(port)
    @router = router
    @app = app

    @router.set_default_route do |request|
      "<h1>404 Not Found</h1>"
    end
  end

  ##
  # Starts the server loop to handle incoming HTTP requests.
  #
  # This method enters an infinite loop, accepting connections, reading request data,
  # parsing the request, routing it via the router, generating the appropriate response,
  # and sending the response back to the client.
  #
  # @return [void]
  def start
    while session = @server.accept
      data = ""
      while (line = session.gets)
        break if line =~ /^\s*$/
        data += line
      end
      
      # Parse the incoming request and determine the correct route.
      request = Request.new(data, session)
      @router.current_request = request
      route_result = @router.match_route(request)
  
      if route_result
        route_block = route_result[:block]
        route_request = route_result[:request]
      else
        route_block = nil
        route_request = request
      end
      
      # Generate and send the response.
      @current_response = Response.new(route_block, route_request, @app)
      puts "Status: #{@current_response.status}"
      puts @current_response.body
      @current_response.send(session)
    end
  end  
end
  