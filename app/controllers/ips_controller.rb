class IpsController < ApplicationController
  def shared
    sql = <<~SQL
      SELECT posts.ip, ARRAY_AGG(DISTINCT users.login) AS logins
      FROM posts
      INNER JOIN users ON users.id = posts.user_id
      GROUP BY posts.ip
      HAVING COUNT(DISTINCT users.id) > 1
    SQL
    rows = Post.find_by_sql(sql)

    render json: rows.map { |r| { ip: r.ip, authors: r.logins } }
  end
end
