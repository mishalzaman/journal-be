class Api::V1::UsersController < ApplicationController
  
  # GET /api/v1/users/:uuid
  def show
    user = User.find_by!(uuid: params[:uuid])
    entries = user.entries.order(created_at: :desc)

    #
    # --- THIS IS THE FIX ---
    #
    # Render a single JSON object that contains BOTH
    # the user info and their nested entries.
    #
    render json: {
      user: {
        uuid: user.uuid,
        username: user.username
        # Add any other user fields you want
      },
      entries: entries.map { |entry|
        {
          id: entry.id, # React needs a 'key', so send the id
          journal_entry: entry.journal_entry,
          created_at: entry.created_at
        }
      }
    }

  # Handle case where UUID is not found
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

end