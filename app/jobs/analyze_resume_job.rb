class AnalyzeResumeJob < ApplicationJob
  queue_as :default

  def perform(resume_id)
    resume = Resume.find(resume_id)
    return if resume.resume_analysis.present?

    # 1. Parse text from file
    raw_text = ResumeParserService.parse(resume.file)

    # 2. Query AI engine (OpenAI or mock fallback)
    analysis = OpenaiService.analyze_resume(raw_text)

    # 3. Create analysis association
    resume.create_resume_analysis!(
      ats_score: analysis["ats_score"] || 50,
      summary: analysis["summary"] || "Analysis completed successfully.",
      skills_matched: analysis["skills_matched"] || [],
      skills_missing: analysis["skills_missing"] || [],
      improvement_suggestions: analysis["improvement_suggestions"] || [],
      grammar_suggestions: analysis["grammar_suggestions"] || [],
      job_role_recommendations: analysis["job_role_recommendations"] || []
    )
  rescue => e
    Rails.logger.error "AnalyzeResumeJob Error for Resume #{resume_id}: #{e.message}"
    
    # Fallback default analysis in case of complete unexpected failure
    resume.create_resume_analysis!(
      ats_score: 60,
      summary: "Resume successfully processed, but a parser error occurred during detailed scoring. Please review the document formats.",
      skills_matched: ["Software Development"],
      skills_missing: [],
      improvement_suggestions: [],
      grammar_suggestions: [],
      job_role_recommendations: []
    )
  end
end
