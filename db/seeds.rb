require "json"
require "securerandom"

mode = ENV.fetch("SEED_MODE", "full")

config = if mode == "fast"
  { users: 20, posts: 10_000, number_of_ips: 10 }
else
  { users: 100, posts: 200_000, number_of_ips: 50 }
end

rating_target_ratio = 0.75
batch_size = ENV.fetch("SEED_BATCH", 1_000).to_i

session = ActionDispatch::Integration::Session.new(Rails.application)
session.host! "localhost"

def post_json(session, path, params)
  session.post(
    path,
    params: params,
    headers: { "ACCEPT" => "application/json", "CONTENT_TYPE" => "application/json" },
    as: :json
  )
  body = session.response.body.to_s
  return [ session.response.status, {} ] if body.empty?

  content_type = session.response.media_type
  unless content_type == "application/json"
    snippet = body[0, 200]
    puts "Seed request failed for #{path} with status #{session.response.status} and content_type #{content_type}"
    puts "Response snippet: #{snippet}"
    raise "Non-JSON response from #{path}"
  end

  begin
    [ session.response.status, JSON.parse(body) ]
  rescue JSON::ParserError
    raise "Non-JSON response (status #{session.response.status}): #{body[0, 200]}"
  end
end

ips = Array.new(config[:number_of_ips]) { |i| "10.0.0.#{i + 1}" }
logins = Array.new(config[:users]) { |i| "user#{i + 1}" }
user_ids = {}

puts "Seeding users (#{config[:users]})"
logins.each_with_index do |login, idx|
  status, json = post_json(
    session,
    "/posts",
    title: "my title #{idx + 1}",
    body: "my comment #{idx + 1}",
    ip: ips.sample,
    login: login
  )

  if status == 201
    user_ids[login] = json["user"]["id"]
  else
    raise "User seed failed: #{status} #{json}"
  end
end

puts "Seeding posts (#{config[:posts]})"
total_posts = config[:posts]
ratings_target = (total_posts * rating_target_ratio).to_i
ratings_created = 0

1.upto(total_posts) do |i|
  login = logins.sample
  status, json = post_json(
    session,
    "/posts",
    title: "Post #{i}",
    body: "Body #{i}",
    ip: ips.sample,
    login: login
  )

  unless status == 201
    raise "Post seed failed: #{status} #{json}"
  end

  if ratings_created < ratings_target
    post_id = json["post"]["id"]
    rater_id = user_ids.values.sample
    value = rand(1..5)

    rate_status, rate_json = post_json(
      session,
      "/posts/#{post_id}/ratings",
      user_id: rater_id,
      value: value
    )

    unless rate_status == 200
      raise "Rating seed failed: #{rate_status} #{rate_json}"
    end

    ratings_created += 1
  end

  if (i % batch_size).zero?
    puts "Seeded #{i}/#{total_posts} posts"
  end
end

puts "Seed complete"
