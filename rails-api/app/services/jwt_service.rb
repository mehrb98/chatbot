class JwtService
  class Error < StandardError; end

  SECRET = ENV.fetch("JWT_SECRET", "dev-jwt-secret")
  SERVICE_SECRET = ENV.fetch("SERVICE_JWT_SECRET", "dev-service-jwt-secret")

  def self.encode(payload, purpose: :access, exp: 15.minutes.from_now)
    secret = purpose == :service ? SERVICE_SECRET : SECRET
    payload = payload.merge(exp: exp.to_i, purpose: purpose.to_s)
    JWT.encode(payload, secret, "HS256")
  end

  def self.decode(token, purpose: :access)
    raise Error, "Missing token" if token.blank?

    secret = purpose == :service ? SERVICE_SECRET : SECRET
    payload, = JWT.decode(token, secret, true, algorithm: "HS256")
    raise Error, "Invalid purpose" unless payload["purpose"] == purpose.to_s

    payload
  rescue JWT::DecodeError => e
    raise Error, e.message
  end
end
