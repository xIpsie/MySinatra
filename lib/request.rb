# Represents an HTTP request parsed from a raw input string.
#
# This class is responsible for extracting the HTTP method, requested resource,
# version, headers, and parameters from a raw request string.
class Request
  # The HTTP method (e.g., "GET", "POST").
  # @return [String]
  attr_reader :method

  # The requested resource or URL path.
  # @return [String]
  attr_reader :resource

  # The HTTP version from the request.
  # @return [String]
  attr_reader :version

  # A hash of HTTP headers.
  # @return [Hash]
  attr_reader :headers

  # A hash of request parameters extracted from the query string and/or body.
  # @return [Hash]
  attr_reader :params

  ##
  # Initializes a new Request instance by parsing the raw input string.
  #
  # This method splits the input into header and body parts, extracts the request
  # line and headers, and parses any parameters present in the URL or body.
  #
  # @param input_str [String] the raw HTTP request string.
  # @param session [#read, #close] the session (e.g., a socket) from which additional data may be read.
  # @return [void]
  def initialize(input_str, session)
    @params = {}
    request_data, body_params = input_str.split("\r\n\r\n", 2)
    @method, @resource, @version = parse_request_line(request_data)
    @headers = parse_headers(request_data)
  
    if @headers['Content-Length'] && body_params.nil? && session
      content_length = @headers['Content-Length'].to_i
      body_params = session.read(content_length) 
    end
  
    @params.merge!(parse_params(body_params))
  end

  private

  ##
  # Parses the request line from the raw request data.
  #
  # The request line typically contains the HTTP method, resource (including any query string),
  # and the HTTP version.
  #
  # @param request_data [String] the raw request data containing the request line.
  # @return [Array<String>] an array containing the method, full resource, and version.
  def parse_request_line(request_data)
    request_line, = request_data.split("\n", 2)
    method, full_resource, version = request_line.split(' ')
    [method, full_resource, version]
  end

  ##
  # Parses the HTTP headers from the raw request data.
  #
  # @param request_data [String] the raw request data containing headers.
  # @return [Hash] a hash where each key is a header name and each value is the corresponding header value.
  def parse_headers(request_data)
    _, *header_lines = request_data.split("\n")
    header_lines.each_with_object({}) do |line, headers|
      key, value = line.split(': ', 2)
      headers[key] = value
    end
  end

  ##
  # Parses request parameters from the URL query string and body parameters.
  #
  # If the resource includes a query string, it is parsed into parameters.
  # For POST requests, if body parameters are present, they are also parsed and merged.
  #
  # @param body_params [String, nil] the raw body parameters as a string.
  # @return [Hash] a hash of all parsed parameters.
  def parse_params(body_params)
    query_string = @resource.include?('?') ? @resource.split('?', 2)[1] : nil
    params = query_string ? parse_query_string(query_string) : {}
    if @method == 'POST' && body_params
      params.merge!(parse_query_string(body_params.strip))
    end
    params
  end

  ##
  # Parses a query string into a hash of parameters.
  #
  # The query string should be in the format "key1=value1&key2=value2".
  #
  # @param query_string [String] the query string to parse.
  # @return [Hash] a hash mapping parameter names to values.
  def parse_query_string(query_string)
    query_string.split('&').each_with_object({}) do |pair, params|
      key, value = pair.split('=', 2)
      params[key] = value
    end
  end
end
