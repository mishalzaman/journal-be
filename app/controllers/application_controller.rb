class ApplicationController < ActionController::API
  include ActionController::Cookies
  
  before_action :ensure_current_user

  private

  def ensure_current_user
    @current_user = find_or_create_guest_user
  rescue StandardError => e
    Rails.logger.error("Guest user error: #{e.message}")
    render json: { error: "Session error" }, status: :internal_server_error
  end

  def find_or_create_guest_user
    uuid = cookies.signed[:guest_uuid]
    puts "======================================"
    puts "guest_uuid: #{cookies.signed[:guest_uuid]}"
    puts "======================================"
    user = User.find_by(uuid: uuid) if uuid
    
    user || create_guest_user
  end

  def create_guest_user
    user = User.create!(
      uuid: SecureRandom.uuid,
      guest: true,
      username: "Guest-#{SecureRandom.hex(4)}"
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