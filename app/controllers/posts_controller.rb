class PostsController < ApplicationController
  def create
    user = User.find_or_create_by!(login: params[:login])
    post = user.posts.create!(
      title: params[:title],
      body: params[:body],
      ip: params[:ip]
    )

    render json: { post: post, user: user }, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.to_hash }, status: :unprocessable_entity
  end

  def top
    limit = (params[:limit].presence || 20).to_i

    sql = <<~SQL
      SELECT posts.id, posts.title, posts.body
      FROM posts
      LEFT JOIN ratings ON ratings.post_id = posts.id
      GROUP BY posts.id, posts.title, posts.body
      ORDER BY AVG(ratings.value) DESC NULLS LAST
      LIMIT #{limit}
    SQL
    posts = Post.find_by_sql(sql)

    render json: posts.map { |post| { id: post.id, title: post.title, body: post.body } }
  end
end
