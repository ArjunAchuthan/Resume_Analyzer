class JobDescription < ApplicationRecord
  belongs_to :user
  has_many :match_reports, dependent: :destroy

  validates :title, presence: true
  validates :content, presence: true
end
