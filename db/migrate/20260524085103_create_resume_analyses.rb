class CreateResumeAnalyses < ActiveRecord::Migration[8.1]
  def change
    create_table :resume_analyses do |t|
      t.references :resume, null: false, foreign_key: true
      t.integer :ats_score
      t.text :summary
      t.jsonb :skills_matched
      t.jsonb :skills_missing
      t.jsonb :improvement_suggestions
      t.jsonb :grammar_suggestions
      t.jsonb :job_role_recommendations

      t.timestamps
    end
  end
end
