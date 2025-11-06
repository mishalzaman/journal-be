class Api::V1::EntriesController < ApplicationController

  # GET /api/v1/entries
  def index
    @entries = Entry.includes(:user)

    if params[:query].present?
      @entries = @entries.where("journal_entry ILIKE ?", "%#{params[:query]}%")
    end

    if params[:start_date].present?
      begin
        start_date = Date.parse(params[:start_date]).beginning_of_day
        @entries = @entries.where("created_at >= ?", start_date)
      rescue Date::Error

      end
    end

    # 3. Filter by end_date (inclusive)
    if params[:end_date].present?
      begin
        end_date = Date.parse(params[:end_date]).end_of_day
        @entries = @entries.where("created_at <= ?", end_date)
      rescue Date::Error
      end
    end

    @entries = @entries.order(created_at: :desc)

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
    @entry = @current_user.entries.build(entry_params)

    if @entry.save
      render json: @entry, status: :created
    else
      render json: { errors: @entry.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def entry_params
    params.require(:entry).permit(:journal_entry)
  end
end