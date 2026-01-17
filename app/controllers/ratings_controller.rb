class RatingsController < ApplicationController
  def create
    rating = Rating.create!(
      post_id: params[:post_id],
      user_id: params[:user_id],
      value: params[:value]
    )

    average = Rating.where(post_id: rating.post_id).average(:value)

    render json: { post_id: rating.post_id, average_rating: average.to_f }
  rescue ActiveRecord::RecordNotUnique
    render json: { errors: { rating: [ "user already rated this post" ] } }, status: :unprocessable_entity
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.to_hash }, status: :unprocessable_entity
  end
end
