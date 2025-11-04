require 'rails_helper'

RSpec.describe "Api::V1::Entries", type: :request do
  describe "POST /api/v1/entries" do
    context "when a new guest user posts" do
      let(:valid_params) do
        { entry: { journal_entry: "My first journal entry" } }
      end

      it "creates a new User (guest), a new Entry, and sets the cookie" do
        expect {
          post "/api/v1/entries", params: valid_params
        }.to change(User, :count).by(1)
         .and change(Entry, :count).by(1)

         puts response.cookies['guest_uuid']
         expect(response.cookies['guest_uuid']).to be_present
      end
    end

    context "with invalid parameters (entry is blank)" do
      let(:invalid_params) do
        { entry: { journal_entry: "" } }
      end

      it "does not create an Entry and returns an error" do
        expect {
          post "/api/v1/entries", params: invalid_params
        }.to_not change(Entry, :count)

        expect(response).to have_http_status(:unprocessable_content)
        json_response = JSON.parse(response.body)
        expect(json_response['errors']).to include("Journal entry can't be blank")
      end
    end

    context "when guest user creation fails" do
      let(:valid_params) do
        { entry: { journal_entry: "An entry that will fail" } }
      end
    
      before do
        allow(User).to receive(:create!).and_raise(StandardError.new("Database error"))
      end
    
      it "does not create a User or Entry and returns an internal server error" do
        initial_user_count = User.count
        initial_entry_count = Entry.count
        
        post "/api/v1/entries", params: valid_params
        
        expect(User.count).to eq(initial_user_count)
        expect(Entry.count).to eq(initial_entry_count)
        expect(response).to have_http_status(:internal_server_error)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq("Session error")
      end
    end

  end
end