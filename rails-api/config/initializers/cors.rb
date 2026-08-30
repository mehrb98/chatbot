Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    configured = ENV.fetch("FRONTEND_URL", "http://localhost:3001").split(",")
    allowed_origins = (configured + %w[http://localhost:3001 http://127.0.0.1:3001]).map(&:strip).uniq

    origins(*allowed_origins)

    resource "*",
      headers: :any,
      methods: %i[get post put patch delete options head],
      credentials: true,
      expose: %w[Authorization]
  end
end
