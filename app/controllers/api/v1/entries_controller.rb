class Api::V1::EntriesController < ApplicationController

  # GET /api/v1/entries
  # GET /api/v1/entries?query=text
  # GET /api/v1/entries?start_date=2025-01-01&end_date=2025-01-31
  def index
    # Start with a base scope, including :user to prevent N+1 queries
    @entries = Entry.includes(:user)

    # 1. Filter by text query (case-insensitive)
    if params[:query].present?
      # Using ILIKE for case-insensitive search (PostgreSQL specific)
      @entries = @entries.where("journal_entry ILIKE ?", "%#{params[:query]}%")
    end

    # 2. Filter by start_date (inclusive)
    if params[:start_date].present?
      begin
        # Parse the date and find entries from the beginning of that day
        start_date = Date.parse(params[:start_date]).beginning_of_day
        @entries = @entries.where("created_at >= ?", start_date)
      rescue Date::Error
        # Silently ignore invalid date formats
      end
    end

    # 3. Filter by end_date (inclusive)
    if params[:end_date].present?
      begin
        # Parse the date and find entries until the end of that day
        end_date = Date.parse(params[:end_date]).end_of_day
        @entries = @entries.where("created_at <= ?", end_date)
      rescue Date::Error
        # Silently ignore invalid date formats
      end
    end

    # Apply ordering to the filtered results
    @entries = @entries.order(created_at: :desc)

    # Render the same JSON structure as before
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