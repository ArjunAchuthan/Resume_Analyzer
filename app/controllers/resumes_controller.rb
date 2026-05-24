class ResumesController < ApplicationController
  # requires authentication by default
  before_action :set_resume, only: [:show, :destroy, :analyze]

  def index
    redirect_to dashboard_path
  end

  def show
    respond_to do |format|
      format.html
      format.json { render json: { analyzed: @resume.resume_analysis.present? } }
    end
  end

  def new
    @resume = Resume.new
  end

  def create
    @resume = Current.session.user.resumes.build(resume_params)
    if @resume.save
      # Trigger background job analysis
      AnalyzeResumeJob.perform_later(@resume.id)
      redirect_to resume_path(@resume), notice: "Resume uploaded successfully. AI analysis has started."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @resume.destroy
    redirect_to dashboard_path, notice: "Resume deleted successfully."
  end

  def analyze
    if @resume.resume_analysis.nil?
      AnalyzeResumeJob.perform_later(@resume.id)
      flash[:notice] = "AI Analysis analysis has been re-queued."
    end
    redirect_to resume_path(@resume)
  end

  private

  def set_resume
    @resume = Current.session.user.resumes.find(params[:id])
  end

  def resume_params
    params.require(:resume).permit(:title, :file)
  end
end
