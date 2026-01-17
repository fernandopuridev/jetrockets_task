require "rails_helper"

RSpec.describe Rating, type: :model do
  it "is valid with required attributes" do
    rating = build(:rating)
    expect(rating).to be_valid
  end

  it "requires a value" do
    rating = build(:rating, value: nil)
    expect(rating).not_to be_valid
    expect(rating.errors[:value]).to be_present
  end

  it "requires value within 1..5" do
    rating = build(:rating, value: 6)
    expect(rating).not_to be_valid
    expect(rating.errors[:value]).to be_present
  end

  it "requires unique user per post" do
    post = create(:post)
    user = create(:user)
    create(:rating, post: post, user: user)
    duplicate_rating = build(:rating, post: post, user: user)
    expect(duplicate_rating).not_to be_valid
    expect(duplicate_rating.errors[:user_id]).to be_present
  end

  it "belongs to a post" do
    association = described_class.reflect_on_association(:post)
    expect(association.macro).to eq(:belongs_to)
  end

  it "belongs to a user" do
    association = described_class.reflect_on_association(:user)
    expect(association.macro).to eq(:belongs_to)
  end
end
