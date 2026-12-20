require_relative 'lib/env'

router = Router.new


router.get("/") do
  "
  <h1>Welcome to My Sinatra!</h1>
  <form action='/submit' method='POST'>
    <input type='text' name='name' placeholder='Your Name'>
    <button type='submit'>Submit</button>
  </form>
  "
end

router.get("/hello/:name") do |params|
  "
  <h1>Hello, #{params['name']}!</h1>
  "
end

router.post("/submit") do |params|
  router.redirect("/hello/#{params['name']}")
end


app = MySinatra.new(4567, router)
app.start