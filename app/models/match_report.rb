class MatchReport < ApplicationRecord
  belongs_to :resume
  belongs_to :job_description

  validates :match_percentage, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
end
