class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def authenticate_admin!
    authenticate_or_request_with_http_basic("Blog Admin") do |username, password|
      ActiveSupport::SecurityUtils.secure_compare(username, Rails.application.credentials.admin_username || "admin") &
        ActiveSupport::SecurityUtils.secure_compare(password, Rails.application.credentials.admin_password || "changeme")
    end
  end

  def admin?
    request.env["HTTP_AUTHORIZATION"].present?
  end
  helper_method :admin?
end
