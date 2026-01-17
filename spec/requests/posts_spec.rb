require "rails_helper"

RSpec.describe "Posts", type: :request do
  def json_body
    JSON.parse(response.body)
  end

  describe "POST /posts" do
    it "creates a post and user when login does not exist" do
      payload = { title: "Safari Experience", body: "It was one of the best moments of my life", ip: "10.0.0.1", login: "new_user" }

      post "/posts", params: payload

      expect(response).to have_http_status(:created)
      expect(json_body["post"]["title"]).to eq("Safari Experience")
      expect(json_body["post"]["body"]).to eq("It was one of the best moments of my life")
      expect(json_body["post"]["ip"]).to eq("10.0.0.1")
      expect(json_body["user"]["login"]).to eq("new_user")
    end

    it "reuses existing user when login exists" do
      user = create(:user, login: "existing")

      post "/posts", params: { title: "Beautiful place", body: "It was my best trip", ip: "10.0.0.2", login: "existing" }

      expect(response).to have_http_status(:created)
      expect(json_body["user"]["id"]).to eq(user.id)
    end

    it "returns validation errors" do
      post "/posts", params: { title: "", body: "", ip: "", login: "empty_fields" }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body["errors"]["title"]).to be_present
      expect(json_body["errors"]["body"]).to be_present
      expect(json_body["errors"]["ip"]).to be_present
    end
  end

  describe "GET /posts/top" do
    it "returns posts ordered by average rating" do
      post1 = create(:post, title: "Safari Experience")
      post2 = create(:post, title: "Beautiful place")
      user1 = create(:user)
      user2 = create(:user)

      create(:rating, post: post1, user: user1, value: 5)
      create(:rating, post: post2, user: user1, value: 4)
      create(:rating, post: post2, user: user2, value: 3)

      get "/posts/top", params: { limit: 2 }

      expect(response).to have_http_status(:ok)
      titles = json_body.map { |p| p["title"] }
      expect(titles).to eq([ "Safari Experience", "Beautiful place" ])
    end
  end
end
