class Rack::Attack
  unless Rails.env.test?
    cache.store = ActiveSupport::Cache::RedisCacheStore.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))

    throttle("messages/ip", limit: 60, period: 1.minute) do |req|
      req.ip if req.path.match?(%r{/api/v1/conversations/\d+/messages}) && req.post?
    end

    throttle("messages/user", limit: 30, period: 1.minute) do |req|
      if req.path.match?(%r{/api/v1/conversations/\d+/messages}) && req.post?
        req.cookies["access_token"] || req.env["HTTP_AUTHORIZATION"]
      end
    end

    throttle("tool_calls/service", limit: 100, period: 1.minute) do |req|
      if req.path == "/api/v1/internal/ai/tool_calls" && req.post?
        req.env["HTTP_AUTHORIZATION"]
      end
    end
  end
end
