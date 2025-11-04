class ApplicationController < ActionController::API
  include ActionController::Cookies

  # Run this method before any other controller action
  before_action :set_current_user

  private

  def set_current_user
    # 1. Check for a guest user UUID in the signed, httpOnly cookie
    if cookies.signed[:guest_user_uuid]
      @current_user = User.find_by(uuid: cookies.signed[:guest_user_uuid])
    end

    # 2. If no cookie or user isn't found, create a new guest user
    unless @current_user
      # Create a new guest user with a unique UUID
      @current_user = User.create!(
        uuid: SecureRandom.uuid,
        guest: true
      )
      
      # 3. Store their new UUID in the cookie
      cookies.signed[:guest_user_uuid] = {
        value: @current_user.uuid,
        httponly: true, # This is the key requirement [cite: 16]
        expires: 1.year.from_now # Give it a long life
      }
    end
  end
end
