require "rails_helper"

RSpec.describe "Ratings", type: :request do
  def json_body
    JSON.parse(response.body)
  end

  describe "POST /posts/:post_id/ratings" do
    it "creates a rating and returns average" do
      post_record = create(:post)
      user1 = create(:user)
      user2 = create(:user)

      post "/posts/#{post_record.id}/ratings", params: { user_id: user1.id, value: 5 }
      expect(response).to have_http_status(:ok)

      post "/posts/#{post_record.id}/ratings", params: { user_id: user2.id, value: 3 }
      expect(response).to have_http_status(:ok)
      expect(json_body["average_rating"]).to eq(4.0)
    end

    it "rejects duplicate rating from same user" do
      post_record = create(:post)
      user = create(:user)

      post "/posts/#{post_record.id}/ratings", params: { user_id: user.id, value: 4 }
      post "/posts/#{post_record.id}/ratings", params: { user_id: user.id, value: 5 }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body["errors"]).to be_present
    end

    it "returns validation errors for invalid value" do
      post_record = create(:post)
      user = create(:user)

      post "/posts/#{post_record.id}/ratings", params: { user_id: user.id, value: 6 }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body["errors"]).to be_present
    end
  end
end
