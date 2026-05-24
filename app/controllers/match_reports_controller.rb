class MatchReportsController < ApplicationController
  # requires authentication by default
  before_action :set_match_report, only: [:show, :destroy]

  def index
    redirect_to dashboard_path
  end

  def show
    respond_to do |format|
      format.html
      format.json { render json: { analyzed: @match_report.match_percentage.present? } }
    end
  end

  def new
    @resumes = Current.session.user.resumes
    if @resumes.empty?
      redirect_to new_resume_path, alert: "You need to upload at least one resume before performing a job match scan."
    end
  end

  def create
    resume = Current.session.user.resumes.find(params[:resume_id])
    
    # 1. Create the JobDescription record
    title = params[:job_title].presence || "Job Role at #{Time.current.strftime('%b %d, %Y')}"
    job_description = Current.session.user.job_descriptions.create!(
      title: title,
      content: params[:job_description_content]
    )

    # 2. Create the MatchReport record
    @match_report = MatchReport.create!(
      resume: resume,
      job_description: job_description
    )

    # 3. Enqueue comparison task
    GenerateMatchReportJob.perform_later(@match_report.id)

    redirect_to match_report_path(@match_report), notice: "Comparison scanning started. Analyzing alignment..."
  end

  def destroy
    @match_report.destroy
    redirect_to dashboard_path, notice: "Match report deleted."
  end

  private

  def set_match_report
    # Find match report through user's resumes to ensure security scoping
    @match_report = MatchReport.joins(:resume)
                               .where(resumes: { user_id: Current.session.user.id })
                               .find(params[:id])
  end
end
