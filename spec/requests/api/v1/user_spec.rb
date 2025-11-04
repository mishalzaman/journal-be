require 'rails_helper'

RSpec.describe "Api::V1::Users", type: :request do
  describe "GET /api/v1/users/:id" do
    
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

      it "returns only the entries for that user, sorted by creation time (desc)" do
        json_response = JSON.parse(response.body)

        # Should only have user1's 2 entries, not user2's
        expect(json_response.length).to eq(2)

        # Check for correct sorting (newest first)
        expect(json_response[0]['journal_entry']).to eq(entry2_user1.journal_entry)
        expect(json_response[1]['journal_entry']).to eq(entry1_user1.journal_entry)
      end

      it "returns the lean JSON format (journal_entry and created_at)" do
        json_response = JSON.parse(response.body)
        expect(json_response[0].keys).to contain_exactly("journal_entry", "created_at")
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