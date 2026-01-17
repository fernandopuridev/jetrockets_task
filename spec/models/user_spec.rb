require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with a login" do
    user = build(:user)
    expect(user).to be_valid
  end

  it "requires a login" do
    user = build(:user, login: nil)
    expect(user).not_to be_valid
    expect(user.errors[:login]).to be_present
  end

  it "requires a unique login" do
    create(:user, login: "dup")
    duplicate_user = build(:user, login: "dup")
    expect(duplicate_user).not_to be_valid
    expect(duplicate_user.errors[:login]).to be_present
  end

  it "has many posts" do
    association = described_class.reflect_on_association(:posts)
    expect(association.macro).to eq(:has_many)
  end

  it "has many ratings" do
    association = described_class.reflect_on_association(:ratings)
    expect(association.macro).to eq(:has_many)
  end
end
