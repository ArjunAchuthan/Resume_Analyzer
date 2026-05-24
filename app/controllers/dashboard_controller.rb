class DashboardController < ApplicationController
  # before_action :require_authentication is inherited from ApplicationController

  def index
    @resumes = Current.session.user.resumes.includes(:resume_analysis).order(created_at: :desc)
    @job_descriptions = Current.session.user.job_descriptions.order(created_at: :desc)
    
    # Get match reports for all user resumes
    @match_reports = MatchReport.joins(:resume)
                                .where(resumes: { user_id: Current.session.user.id })
                                .order(created_at: :desc)
    
    @total_resumes = @resumes.count
    @total_matches = @match_reports.count
    
    analyzed_resumes = @resumes.joins(:resume_analysis)
    @average_score = if analyzed_resumes.any?
      (analyzed_resumes.average("resume_analyses.ats_score") || 0).round
    else
      0
    end

    # Activity Timeline
    @activities = []
    @resumes.limit(4).each do |r|
      @activities << { type: 'resume', title: "Uploaded #{r.title}", time: r.created_at, path: resume_path(r) }
    end
    
    @match_reports.limit(4).each do |m|
      @activities << { type: 'match', title: "Compared #{m.resume.title} with #{m.job_description.title}", badge: "#{m.match_percentage}% Match", time: m.created_at, path: match_report_path(m) }
    end

    @activities = @activities.sort_by { |a| a[:time] }.reverse.take(5)
  end
end
