class Resume < ApplicationRecord
  belongs_to :user
  has_one_attached :file

  has_one :resume_analysis, dependent: :destroy
  has_many :match_reports, dependent: :destroy

  validates :title, presence: true
  validates :file, presence: true
  validate :correct_file_mime_type

  private

  def correct_file_mime_type
    if file.attached? && !file.content_type.in?(%w(application/pdf application/vnd.openxmlformats-officedocument.wordprocessingml.document application/msword))
      errors.add(:file, 'must be a PDF or Word document (.docx/.doc)')
    end
  end
end
