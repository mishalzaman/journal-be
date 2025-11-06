# app/controllers/application_controller.rb
class ApplicationController < ActionController::API
  include ActionController::Cookies
  
  before_action :ensure_current_user

  private

  def ensure_current_user
    @current_user = authenticated_user || find_or_create_guest_user
  rescue StandardError => e
    Rails.logger.error("User session error: #{e.message}")
    render json: { error: "Session error" }, status: :internal_server_error
  end

  def authenticated_user
    return nil unless request.headers['Authorization'].present?
    
    jwt_payload = decode_jwt_token
    User.find_by(id: jwt_payload['sub'], guest: false) if jwt_payload
  rescue StandardError => e
    Rails.logger.error("JWT decode error: #{e.message}")
    nil
  end

  def decode_jwt_token
    token = request.headers['Authorization']&.split(' ')&.last
    return nil unless token

    JWT.decode(
      token,
      Rails.application.credentials.devise_jwt_secret_key,
      true,
      algorithm: 'HS256'
    ).first
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end

  def find_or_create_guest_user
    uuid = cookies.signed[:guest_uuid]
    user = User.find_by(uuid: uuid, guest: true) if uuid
    
    user || create_guest_user
  end

  def create_guest_user
    user = User.create!(
      uuid: SecureRandom.uuid,
      guest: true,
      username: "Guest-#{SecureRandom.hex(4)}",
      encrypted_password: ''
    )
    set_guest_cookie(user.uuid)
    user
  end

  def set_guest_cookie(uuid)
    cookies.signed[:guest_uuid] = {
      value: uuid,
      httponly: true,
      secure: Rails.env.production?,
      same_site: Rails.env.production? ? :none : :lax,
      expires: 1.year.from_now
    }
  end
end