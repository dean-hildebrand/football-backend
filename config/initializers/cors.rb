# Be sure to restart your server when you modify this file.

# Allow the frontend app to call this API from a different origin.
# Origin is driven by FRONTEND_ORIGIN so dev and production differ cleanly.

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("FRONTEND_ORIGIN", "http://localhost:5173")

    resource "*",
      headers: :any,
      methods: [ :get, :options ]
  end
end
