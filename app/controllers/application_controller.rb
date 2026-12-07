class ApplicationController < ActionController::API
  before_action :authenticate_user!

  attr_reader :current_user

  private

  def authenticate_user!
    header = request.headers["Authorization"].to_s
    token = header.delete_prefix("Bearer ").strip
    payload = JwtService.decode(token)

    @current_user = User.find_by(id: payload&.dig(:sub) || payload&.dig("sub"))
    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user
  end
end
