# app/controllers/api/v1/auth/registrations_controller.rb
module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        respond_to :json

        before_action :set_devise_mapping
        skip_before_action :ensure_current_user, only: [:create]

        def set_devise_mapping
          request.env['devise.mapping'] = Devise.mappings[:user]
        end

        # POST /api/v1/auth/signup
        def create
          guest_user = find_guest_user
          
          if guest_user
            upgrade_guest_user(guest_user)
          else
            create_new_user
          end
        end

        private

        def set_devise_mapping
          request.env['devise.mapping'] = Devise.mappings[:user]
        end

        def upgrade_guest_user(guest_user)
          if guest_user.update(
            password: sign_up_params[:password],
            password_confirmation: sign_up_params[:password_confirmation],
            username: sign_up_params[:username],
            guest: false,
            jti: SecureRandom.uuid
          )
            sign_in(guest_user)
            clear_guest_cookie
            render json: {
              message: 'Account upgraded successfully',
              user: user_json(guest_user)
            }, status: :ok
          else
            render json: {
              errors: guest_user.errors.full_messages
            }, status: :unprocessable_entity
          end
        end

        def create_new_user
          user = User.new(sign_up_params.merge(
            uuid: SecureRandom.uuid,
            guest: false,
            jti: SecureRandom.uuid
          ))

          if user.save
            sign_in(user)
            render json: {
              message: 'Signed up successfully',
              user: user_json(user)
            }, status: :created
          else
            render json: {
              errors: user.errors.full_messages
            }, status: :unprocessable_entity
          end
        end

        def find_guest_user
          uuid = cookies.signed[:guest_uuid]
          User.find_by(uuid: uuid, guest: true) if uuid
        end

        def clear_guest_cookie
          cookies.delete(:guest_uuid)
        end

        def user_json(user)
          {
            id: user.id,
            username: user.username,
            guest: user.guest
          }
        end

        def sign_up_params
          params.require(:user).permit(:username, :password, :password_confirmation)
        end
      end
    end
  end
end