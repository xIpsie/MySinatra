# MySinatra

A small Sinatra-inspired web framework in Ruby, built from scratch on raw TCP sockets. It uses no web libraries: no Rack, no WEBrick, no gems at runtime. Only Ruby's built-in `socket`.

I built it from January to May 2025, in my final year at NTI Johanneberg, to learn what really happens between a browser and a web framework. I uploaded it to GitHub in December 2026, so the commit history starts then.

## Run it

Requires Ruby. No gems are needed to run it.

```bash
ruby app.rb
```

Then open http://localhost:4567.

## Example

```ruby
require_relative 'lib/env'

router = Router.new

router.get("/hello/:name") do |params|
  "<h1>Hello, #{params['name']}!</h1>"
end

app = MySinatra.new(4567, router)
app.start
```

`app.rb` has a full demo: a form that POSTs a name and redirects to `/hello/<name>`.

## How it works

One request goes through five parts (see `sequencediagram.png`):

| Part | File | What it does |
|---|---|---|
| `MySinatra` | `lib/mysinatra.rb` | Starts the app on a port with a router |
| `HTTPServer` | `lib/http_server.rb` | Opens a `TCPServer`, accepts connections, and reads the raw request |
| `Request` | `lib/request.rb` | Parses the request line (method, path, version), headers, query string and POST body |
| `Router` | `lib/router.rb` | Stores `get`/`post` routes and matches them, including dynamic `:param` segments |
| `Response` | `lib/response.rb` | Writes the status line, headers (with `Content-Length`) and body back to the socket |

Code documentation is generated with YARD (`doc/`).

## Known limitations

I know about these and would fix them next:

- **404 is sent with status 200.** Unknown routes show "404 Not Found" but the status line says 200.
- **Redirects aren't real 302s.** `redirect` sets the status on the router instead of the response, so it works through an HTML meta refresh instead.
- **No URL decoding.** `%20` and `+` in parameters are not decoded.
- **No HTML escaping.** User input goes straight into the page, which allows XSS.
- **One request at a time.** The server handles connections one after another, with no threads.
- **No tests yet.** `minitest` is in the Gemfile, but there are no tests in the repo.
