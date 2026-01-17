require "rails_helper"

RSpec.describe "Ips", type: :request do
  def json_body
    JSON.parse(response.body)
  end

  describe "GET /ips/shared" do
    it "returns IPs posted by multiple authors" do
      shared_ip = "10.0.0.10"
      unique_ip = "10.0.0.20"

      user1 = create(:user, login: "a")
      user2 = create(:user, login: "b")

      create(:post, user: user1, ip: shared_ip)
      create(:post, user: user2, ip: shared_ip)
      create(:post, user: user1, ip: unique_ip)

      get "/ips/shared"

      expect(response).to have_http_status(:ok)
      ips = json_body.map { |row| row["ip"] }
      expect(ips).to include(shared_ip)
      expect(ips).not_to include(unique_ip)
    end
  end
end
