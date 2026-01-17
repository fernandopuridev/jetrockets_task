require "rails_helper"

RSpec.describe Post, type: :model do
  it "is valid with required attributes" do
    post = build(:post)
    expect(post).to be_valid
  end

  it "requires a title" do
    post = build(:post, title: nil)
    expect(post).not_to be_valid
    expect(post.errors[:title]).to be_present
  end

  it "requires a body" do
    post = build(:post, body: nil)
    expect(post).not_to be_valid
    expect(post.errors[:body]).to be_present
  end

  it "requires an ip" do
    post = build(:post, ip: nil)
    expect(post).not_to be_valid
    expect(post.errors[:ip]).to be_present
  end

  it "belongs to a user" do
    association = described_class.reflect_on_association(:user)
    expect(association.macro).to eq(:belongs_to)
  end
end
