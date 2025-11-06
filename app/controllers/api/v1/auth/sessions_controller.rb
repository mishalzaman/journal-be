# app/controllers/api/v1/auth/sessions_controller.rb
module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        respond_to :json
        before_action :set_devise_mapping
        skip_before_action :ensure_current_user, only: [:create]

        def set_devise_mapping
          request.env['devise.mapping'] = Devise.mappings[:user]
        end

        # POST /api/v1/auth/login
        def create
          user = User.find_by(username: login_params[:username])
          
          if user&.valid_password?(login_params[:password])
            sign_in(user)
            render json: {
              message: 'Logged in successfully',
              user: {
                id: user.id,
                username: user.username,
                guest: user.guest
              }
            }, status: :ok
          else
            render json: {
              error: 'Invalid username or password'
            }, status: :unauthorized
          end
        end

        # DELETE /api/v1/auth/logout
        def destroy
          if current_user
            sign_out(current_user)
            render json: { message: 'Logged out successfully' }, status: :ok
          else
            render json: { error: 'No active session' }, status: :unauthorized
          end
        end

        private

        def set_devise_mapping
          request.env['devise.mapping'] = Devise.mappings[:user]
        end

        def login_params
          params.require(:user).permit(:username, :password)
        end
      end
    end
  end
end