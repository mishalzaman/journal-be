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

        expect(response).to have_http_status(:created)
        expect(response.cookies['guest_uuid']).to be_present

        # Check that the response body contains the created entry
        json_response = JSON.parse(response.body)
        expect(json_response['journal_entry']).to eq("My first journal entry")
        expect(json_response['id']).to be_present
      end
    end

    context "with invalid parameters (entry is blank)" do
      let(:invalid_params) do
        { entry: { journal_entry: "" } }
      end

      it "creates a new User but does not create an Entry, and returns an error" do

        expect {
          post "/api/v1/entries", params: invalid_params
        }.to change(User, :count).by(1)
         .and change(Entry, :count).by(0) # <-- FIX 1

        expect(response).to have_http_status(:unprocessable_content)
        json_response = JSON.parse(response.body)
        expect(json_response['errors']).to include("Journal entry can't be blank")
      end
    end

    context "when guest user creation fails (testing ApplicationController error handling)" do
      let(:valid_params) do
        { entry: { journal_entry: "An entry that will fail" } }
      end
    
      before do
        # Stub the User.create! method to simulate a database failure
        allow(User).to receive(:create!).and_raise(StandardError.new("Database error"))
      end
    
      it "does not create a User or Entry and returns an internal server error" do
        expect {
          post "/api/v1/entries", params: valid_params
        }.to change(User, :count).by(0)     # <-- FIX 2
         .and change(Entry, :count).by(0) # <-- FIX 2
        
        expect(response).to have_http_status(:internal_server_error)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq("Session error")
      end
    end
  end

  describe "GET /api/v1/entries" do
    # Add usernames, as the controller's JSON response depends on them
    let!(:user1) { User.create!(uuid: SecureRandom.uuid, guest: true, username: "User1") }
    let!(:user2) { User.create!(uuid: SecureRandom.uuid, guest: true, username: "User2") }

    let!(:entry1) { user1.entries.create!(journal_entry: "First post", created_at: 3.days.ago) }
    let!(:entry2) { user2.entries.create!(journal_entry: "Second post about testing", created_at: 1.day.ago) }
    let!(:entry3) { user1.entries.create!(journal_entry: "Third post", created_at: 1.hour.ago) }

    context "with no filters" do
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
        expect(json_response[0]['journal_entry']).to eq(entry3.journal_entry) # Newest
        expect(json_response[1]['journal_entry']).to eq(entry2.journal_entry)
        expect(json_response[2]['journal_entry']).to eq(entry1.journal_entry) # Oldest
      end

      it "returns the correct JSON structure for entries and nested users" do
        json_response = JSON.parse(response.body)
        first_entry = json_response[0] # entry3, belongs to user1
        
        # Check the top-level keys
        expect(first_entry.keys).to contain_exactly("journal_entry", "created_at", "user")

        # Check the nested user keys
        expect(first_entry['user'].keys).to contain_exactly("username", "uuid")
        
        # Check the nested user values
        expect(first_entry['user']['username']).to eq(user1.username)
        expect(first_entry['user']['uuid']).to eq(user1.uuid)
      end
    end

    context "when filtering" do
      it "filters by query" do
        get "/api/v1/entries", params: { query: "testing" }
        json_response = JSON.parse(response.body)

        expect(json_response.length).to eq(1)
        expect(json_response[0]['journal_entry']).to eq(entry2.journal_entry)
      end

      it "filters by start_date" do
        # Should get entries from 1 day ago and 1 hour ago
        get "/api/v1/entries", params: { start_date: 2.days.ago.to_date.to_s }
        json_response = JSON.parse(response.body)

        expect(json_response.length).to eq(2)
        expect(json_response.map { |e| e['journal_entry'] }).to contain_exactly(entry2.journal_entry, entry3.journal_entry)
      end

      it "filters by end_date" do
        # Should get only the entry from 3 days ago
        get "/api/v1/entries", params: { end_date: 2.days.ago.to_date.to_s }
        json_response = JSON.parse(response.body)

        expect(json_response.length).to eq(1)
        expect(json_response[0]['journal_entry']).to eq(entry1.journal_entry)
      end

      it "filters by start_date and end_date" do
        # Should get only the entry from 1 day ago
        get "/api/v1/entries", params: { start_date: 2.days.ago.to_date.to_s, end_date: Time.zone.now.to_date.to_s }
        json_response = JSON.parse(response.body)
        
        expect(json_response.length).to eq(2)
        expect(json_response.map { |e| e['journal_entry'] }).to contain_exactly(entry2.journal_entry, entry3.journal_entry)
      end
    end
  end
end