class CreateMatchReports < ActiveRecord::Migration[8.1]
  def change
    create_table :match_reports do |t|
      t.references :resume, null: false, foreign_key: true
      t.references :job_description, null: false, foreign_key: true
      t.integer :match_percentage
      t.jsonb :matching_skills
      t.jsonb :missing_skills
      t.jsonb :recommended_keywords
      t.jsonb :ai_tailoring_suggestions

      t.timestamps
    end
  end
end
