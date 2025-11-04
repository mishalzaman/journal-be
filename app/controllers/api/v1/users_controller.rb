class Api::V1::UsersController < ApplicationController
  
  # GET /api/v1/users/:id (where :id is the user's UUID)
  def show
    # Find the user by their UUID
    user = User.find_by!(uuid: params[:id])
    
    # Get just their entries, sorted
    entries = user.entries.order(created_at: :desc)

    # Render the entries just like in the index
    render json: entries.map { |entry|
      {
        journal_entry: entry.journal_entry,
        created_at: entry.created_at
      }
    }

  # Handle case where UUID is not found
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

end