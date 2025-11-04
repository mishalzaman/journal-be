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

  describe "GET /api/v1/entries" do
    let!(:user1) { User.create!(uuid: SecureRandom.uuid, guest: true) }
    let!(:user2) { User.create!(uuid: SecureRandom.uuid, guest: true) }

    let!(:entry1) { user1.entries.create!(journal_entry: "First post", created_at: 1.day.ago) }
    let!(:entry2) { user2.entries.create!(journal_entry: "Second post", created_at: 1.hour.ago) }
    let!(:entry3) { user1.entries.create!(journal_entry: "Third post", created_at: 1.minute.ago) }

    before do
      get "/api/v1/entries"
    end

    it "returns a successful response" do
      expect(response).to have_http_status(:ok)
    end

    it "returns all entries, sorted by creation time (descending)" do
      json_response = JSON.parse(response.body)
      
      expect(json_response.length).to eq(3)
      
      # Check the content of the first and last entry
      expect(json_response[0]['journal_entry']).to eq(entry3.journal_entry)
      expect(json_response[2]['journal_entry']).to eq(entry1.journal_entry)
    end

    it "only includes the journal_entry and created_at fields" do
      json_response = JSON.parse(response.body)
      
      # Check the first entry's keys
      expect(json_response[0].keys).to contain_exactly("journal_entry", "created_at")
      
      # Double-check that user data is NOT present
      expect(json_response[0]['user']).to be_nil
      expect(json_response[0]['id']).to be_nil
    end
  end
end