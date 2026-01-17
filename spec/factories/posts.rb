FactoryBot.define do
  factory :post do
    association :user
    sequence(:title) { |n| "Title #{n}" }
    body { "Body" }
    sequence(:ip) { |n| "10.0.0.#{(n % 50) + 1}" }
  end
end
