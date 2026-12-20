# A minimal framework class that encapsulates the startup of a web server
# using an HTTPServer and a router for handling routes.
#
class MySinatra

  ##
  # Initializes the server with the specified port and router.
  #
  # @param port [Integer] the port on which the server will listen.
  # @param router [Router] the router instance that will handle routing for HTTP requests.
  # @return [void]
  def initialize(port, router)
    @server = HTTPServer.new(port, self, router)
  end

  ##
  # Starts the HTTP server.
  #
  # @return [void]
  def start
    @server.start
  end
end
