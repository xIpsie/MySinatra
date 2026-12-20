# A simple Router for handling HTTP requests by mapping them to corresponding blocks.
#
# This Router supports defining routes for GET and POST methods, setting a default route,
# handling redirection, and matching dynamic route parameters.
class Router
  # The current request being processed.
  # @return [Request] the current request object.
  attr_accessor :current_request

  # Initializes a new Router instance.
  #
  # @return [void]
  def initialize
    @routes = []
    @default_route = nil
  end

  # Adds a new route to the router.
  #
  # @param method [String] the HTTP method (e.g., "GET", "POST").
  # @param resource [String] the route path pattern (e.g., "/hello/:name").
  # @yield The block to execute when the route is matched.
  # @yieldreturn [String] the response content.
  # @return [void]
  def add_route(method, resource, &block)
    @routes << { method: method, resource: resource, block: block }
  end

  # Sets the default route for handling unmatched requests.
  #
  # @yield The block to execute when no defined route matches the request.
  # @yieldreturn [String] the default response content.
  # @return [void]
  def set_default_route(&block)
    @default_route = block
  end

  # Defines a route for GET requests.
  #
  # @param path [String] the route path pattern.
  # @yield The block to execute when the GET route is matched.
  # @yieldreturn [String] the response content.
  # @return [void]
  def get(path, &block)
    add_route("GET", path, &block)
  end

  # Defines a route for POST requests.
  #
  # @param path [String] the route path pattern.
  # @yield The block to execute when the POST route is matched.
  # @yieldreturn [String] the response content.
  # @return [void]
  def post(path, &block)
    add_route("POST", path, &block)
  end

  # Redirects the current request to a new location.
  #
  # @param location [String] the URL or path to redirect to.
  # @return [void]
  def redirect(location)
    @status = 302
    current_request.headers['Location'] = location
    @body = "<html><head><meta http-equiv=\"refresh\" content=\"0;url=#{location}\" /></head><body></body></html>"
  end

  # Matches an incoming request to a defined route.
  #
  # Iterates over all registered routes and returns the first match based on the HTTP method
  # and resource pattern. Supports dynamic segments in the route (e.g., ":name").
  #
  # @param request [Request] the incoming request object.
  # @return [Hash, nil] a hash with keys :block (the matching block) and :request if a route is found;
  #   otherwise, returns the default route block if defined or nil if no match is found.
  def match_route(request)
    @routes.each do |route|
      if route[:method] == request.method && match_resource(route[:resource], request.resource, request)
        return { block: route[:block], request: request }
      end
    end
    return { block: @default_route, request: request } if @default_route
    nil
  end

  private

  # Determines if a given route pattern matches the requested resource.
  #
  # This method splits both the route pattern and the request resource by '/' and checks
  # if they align. It also handles dynamic segments (denoted by a leading ':') by capturing
  # the corresponding part from the request and storing it in the request's parameters.
  #
  # @param route_resource [String] the route pattern (e.g., "/hello/:name").
  # @param request_resource [String] the actual request path (e.g., "/hello/Alice").
  # @param request [Request] the request object, where dynamic parameters are stored.
  # @return [Boolean] true if the resource matches the pattern; false otherwise.
  def match_resource(route_resource, request_resource, request)
    route_parts = route_resource.split('/')
    request_parts = request_resource.split('/')

    return false if route_parts.length != request_parts.length

    route_parts.each_with_index do |part, index|
      if part.start_with?(':')
        request.params[part[1..-1]] = request_parts[index]
      elsif part != request_parts[index]
        return false
      end
    end

    true
  end
end
