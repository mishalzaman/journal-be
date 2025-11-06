# app/controllers/api/v1/auth/current_users_controller.rb
module Api
  module V1
    module Auth
      class CurrentUsersController < ApplicationController
        # skip_before_action :ensure_current_user, only: [:show]

        # GET /api/v1/auth/current_user
        def show
          if @current_user
            render json: {
              user: {
                id: @current_user.id,
                username: @current_user.username,
                guest: @current_user.guest,
                uuid: @current_user.uuid
              }
            }, status: :ok
          else
            render json: { error: 'Not authenticated' }, status: :unauthorized
          end
        end
      end
    end
  end
end