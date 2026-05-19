class JsonWebToken
  SECRET = Rails.application.secret_key_base
  EXPIRY  = 24.hours

  def self.encode(payload)
    payload[:exp] = EXPIRY.from_now.to_i
    JWT.encode(payload, SECRET)
  end

  def self.decode(token)
    body = JWT.decode(token, SECRET)[0]
    HashWithIndifferentAccess.new(body)
  rescue JWT::ExpiredSignature
    raise JWT::DecodeError, "Token has expired"
  end
end
