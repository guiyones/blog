class Post < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true

  scope :published, -> { where(published: true).order(published_at: :desc) }
  scope :drafts, -> { where(published: false).order(updated_at: :desc) }

  before_save :set_published_at

  def tags_list
    tags.to_s.split(",").map(&:strip).reject(&:blank?)
  end

  def reading_time
    words = content.to_s.split.size
    minutes = (words / 200.0).ceil
    "#{minutes} min de leitura"
  end

  private

  def set_published_at
    self.published_at = Time.current if published && published_at.blank?
  end
end
