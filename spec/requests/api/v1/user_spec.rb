require 'rails_helper'

RSpec.describe "Api::V1::Users", type: :request do
  describe "GET /api/v1/users/:uuid" do
    
    context "when the user exists" do
      let!(:user1) { User.create!(uuid: SecureRandom.uuid, guest: true, username: "Guest1") }
      let!(:user2) { User.create!(uuid: SecureRandom.uuid, guest: true, username: "Guest2") }

      # Create entries for both users, in a specific order
      let!(:entry1_user1) { user1.entries.create!(journal_entry: "User 1's first post", created_at: 1.day.ago) }
      let!(:entry_user2)  { user2.entries.create!(journal_entry: "User 2's post", created_at: 1.hour.ago) }
      let!(:entry2_user1) { user1.entries.create!(journal_entry: "User 1's second post", created_at: 1.minute.ago) }

      before do
        # Request user1's profile
        get "/api/v1/users/#{user1.uuid}"
      end

      it "returns a successful response" do
        expect(response).to have_http_status(:ok)
      end

      it "returns the correct user's data" do
        json_response = JSON.parse(response.body)
        user_data = json_response['user']

        expect(user_data['uuid']).to eq(user1.uuid)
        expect(user_data['username']).to eq(user1.username)
      end

      it "returns only the entries for that user, sorted by creation time (desc)" do
        json_response = JSON.parse(response.body)
        entries_data = json_response['entries']

        # Should only have user1's 2 entries, not user2's
        expect(entries_data.length).to eq(2)

        # Check for correct sorting (newest first)
        expect(entries_data[0]['journal_entry']).to eq(entry2_user1.journal_entry)
        expect(entries_data[1]['journal_entry']).to eq(entry1_user1.journal_entry)
      end

      it "returns the correct JSON format for entries" do
        json_response = JSON.parse(response.body)
        first_entry = json_response['entries'][0]

        # Check the keys for the entry
        expect(first_entry.keys).to contain_exactly("id", "journal_entry", "created_at")
        
        # Check the values of the first (newest) entry
        expect(first_entry['id']).to eq(entry2_user1.id)
        expect(first_entry['journal_entry']).to eq(entry2_user1.journal_entry)
      end
    end

    context "when the user does not exist" do
      let(:non_existent_uuid) { SecureRandom.uuid }

      before do
        get "/api/v1/users/#{non_existent_uuid}"
      end

      it "returns a not found status" do
        expect(response).to have_http_status(:not_found)
      end

      it "returns a not found error message" do
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq("User not found")
      end
    end

  end
end