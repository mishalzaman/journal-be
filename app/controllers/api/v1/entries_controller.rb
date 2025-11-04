class Api::V1::EntriesController < ApplicationController

  # GET /api/v1/entries
  def index
    @entries = Entry.includes(:user).order(created_at: :desc) # Add .includes(:user)

    render json: @entries.map { |entry|
      {
        journal_entry: entry.journal_entry,
        created_at: entry.created_at,
        user: {
          username: entry.user.username,
          uuid: entry.user.uuid
        }
      }
    }
  end

  # POST /api/v1/entries
  def create
    # @current_user is provided by the ApplicationController
    @entry = @current_user.entries.build(entry_params)

    if @entry.save
      # Render the new entry as JSON with a 201 (created) status
      render json: @entry, status: :created
    else
      # Render errors as JSON with a 422 (unprocessable entity) status
      render json: { errors: @entry.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def entry_params
    # Permit the 'entry' parameter from the JSON payload
    params.require(:entry).permit(:journal_entry)
  end
end