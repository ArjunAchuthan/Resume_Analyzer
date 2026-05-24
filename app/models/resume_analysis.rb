class ResumeAnalysis < ApplicationRecord
  belongs_to :resume

  validates :ats_score, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :summary, presence: true
end
