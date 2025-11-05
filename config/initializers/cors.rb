# config/initializers/cors.rb

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    if Rails.env.development?
      origins 'http://localhost:5173', 'http://127.0.0.1:5173'
    else
      origins 'https://journal-fe-blue.vercel.app'
    end

    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true # Set to true if you send cookies or Authorization headers
  end
end