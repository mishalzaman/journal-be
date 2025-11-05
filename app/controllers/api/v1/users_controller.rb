class Api::V1::UsersController < ApplicationController
  
  # GET /api/v1/users/:uuid
  def show
    user = User.find_by!(uuid: params[:uuid])
    entries = user.entries.order(created_at: :desc)

    render json: {
      user: {
        uuid: user.uuid,
        username: user.username
      },
      entries: entries.map { |entry|
        {
          id: entry.id, # React needs a 'key', so send the id
          journal_entry: entry.journal_entry,
          created_at: entry.created_at
        }
      }
    }

  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

end