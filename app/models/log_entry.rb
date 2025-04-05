class LogEntry < ApplicationRecord
  # Validations 
  validates :timestamp, :pid, :client_ip, :request_uuid, :http_method, :controller, :sticky_identifier, :action, presence: true
  validates :http_method, inclusion: { in: ["GET", "POST"], message: "%{value} is not a valid HTTP method" }
  validates :duration, numericality: { greater_than_or_equal_to: 0, allow_nil: true }
  validates :referer, length: { maximum: 255 }, allow_nil: true

  # Scopes
  scope :filter_by_country, ->(country) { where(country: country) if country.present? }
  scope :sorted_by_duration, ->(order) { order(duration: order) if order.present? }
  scope :format_summary, -> { group(:format).count }

  # Callbacks
  before_create :validate_http_method

  private

  def validate_http_method
    if !["GET", "POST"].include?(http_method)
      throw(:abort)
    end
  end
end
